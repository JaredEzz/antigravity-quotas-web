import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import '../models.dart';
import 'package:intl/intl.dart';

// IMPORTANT: Replace with your actual Client ID
// For GitHub Pages, you'll need a Web Client ID from Google Cloud Console
// Authorized JS Origins: https://<your-username>.github.io
const String _kClientId = 'YOUR_CLIENT_ID.apps.googleusercontent.com';

class ApiService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: _kClientId,
    scopes: [
      'email',
      'https://www.googleapis.com/auth/cloud-platform',
      'https://www.googleapis.com/auth/userinfo.profile',
    ],
  );

  GoogleSignInAccount? _currentUser;
  String? _accessToken;
  bool _mockMode = false;

  bool get isMockMode => _mockMode;
  void setMockMode(bool value) => _mockMode = value;

  GoogleSignInAccount? get currentUser => _currentUser;

  Stream<GoogleSignInAccount?> get onCurrentUserChanged =>
      _googleSignIn.onCurrentUserChanged;

  Future<void> init() async {
    _googleSignIn.onCurrentUserChanged.listen((GoogleSignInAccount? account) {
      _currentUser = account;
    });
    try {
      await _googleSignIn.signInSilently();
    } catch (e) {
      debugPrint('Sign in silently failed: $e');
    }
  }

  Future<void> signIn() async {
    try {
      if (_mockMode) {
        // Simulate login
        await Future.delayed(const Duration(seconds: 1));
        return;
      }
      await _googleSignIn.signIn();
    } catch (error) {
      debugPrint('Sign in failed: $error');
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (_mockMode) return;
    await _googleSignIn.disconnect();
  }

  Future<String?> getAccessToken() async {
    if (_currentUser == null) return null;
    final auth = await _currentUser!.authentication;
    _accessToken = auth.accessToken;
    return _accessToken;
  }

  // --- API Calls ---

  static const String _baseUrl = 'https://cloudcode-pa.googleapis.com';

  Future<QuotaSnapshot> fetchQuota() async {
    if (_mockMode) {
      return _getMockData();
    }

    final token = await getAccessToken();
    if (token == null) {
      throw Exception('Not authenticated');
    }

    // 1. Get Project/Tier Info (LoadCodeAssist)
    final userInfo = await _fetchUserInfo(token);

    // 2. Get Models (FetchAvailableModels)
    final models = await _fetchModels(token);

    // 3. Group Models
    final groups = _groupModels(models);

    return QuotaSnapshot(
      timestamp: DateTime.now(),
      userInfo: userInfo,
      models: models,
      groups: groups,
      isConnected: true,
    );
  }

  Future<UserInfo> _fetchUserInfo(String token) async {
    final url = Uri.parse('$_baseUrl/v1internal:loadCodeAssist');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'metadata': {
          'ideType': 'ANTIGRAVITY',
          'platform': 'PLATFORM_UNSPECIFIED',
          'pluginType': 'GEMINI',
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load user info: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    // Parse logic similar to reactor.ts
    // This is a simplified parsing based on the TS interface
    final plan = data['currentTier'] ?? data['paidTier'];

    // Note: The actual response structure is complex.
    // We populate with safe defaults if fields are missing.
    return UserInfo(
      name: _currentUser?.displayName ?? 'User',
      email: _currentUser?.email ?? 'email@example.com',
      planName: plan?['id'] ?? 'Free',
      tier: plan?['id'] ?? 'Basic',
      tierDescription: 'Standard Access',
      canBuyMoreCredits: false,
      monthlyPromptCredits: 0,
      availablePromptCredits: 0,
      monthlyFlowCredits: 0,
      availableFlowCredits: 0,
    );
  }

  Future<List<ModelQuotaInfo>> _fetchModels(String token) async {
    final url = Uri.parse('$_baseUrl/v1internal:fetchAvailableModels');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch models: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    final modelsMap = data['models'] as Map<String, dynamic>? ?? {};
    final List<ModelQuotaInfo> models = [];

    final now = DateTime.now();

    modelsMap.forEach((key, value) {
      final quotaInfo = value['quotaInfo'];
      if (quotaInfo == null) return;

      final double remainingFraction = (quotaInfo['remainingFraction'] ?? 0).toDouble();
      final double remainingPercentage = remainingFraction * 100;

      DateTime resetTime;
      bool resetTimeValid = true;
      if (quotaInfo['resetTime'] != null) {
        try {
          resetTime = DateTime.parse(quotaInfo['resetTime']);
        } catch (_) {
          resetTime = now.add(const Duration(hours: 24));
          resetTimeValid = false;
        }
      } else {
        resetTime = now.add(const Duration(hours: 24));
        resetTimeValid = false;
      }

      final timeUntilReset = resetTime.difference(now).inMilliseconds;

      models.add(ModelQuotaInfo(
        label: value['displayName'] ?? key,
        modelId: value['model'] ?? key,
        remainingFraction: remainingFraction,
        remainingPercentage: remainingPercentage,
        isExhausted: remainingFraction <= 0,
        resetTime: resetTime,
        resetTimeDisplay: DateFormat('MM/dd HH:mm').format(resetTime),
        timeUntilReset: timeUntilReset,
        timeUntilResetFormatted: _formatDuration(timeUntilReset),
        resetTimeValid: resetTimeValid,
        supportsImages: value['supportsImages'] ?? false,
        isRecommended: value['recommended'] ?? false,
        tagTitle: value['tagTitle'],
      ));
    });

    models.sort((a, b) => a.label.compareTo(b.label));
    return models;
  }

  String _formatDuration(int ms) {
    if (ms <= 0) return 'Ready';
    final duration = Duration(milliseconds: ms);
    if (duration.inMinutes < 60) {
      return '${duration.inMinutes}m';
    } else if (duration.inHours < 24) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    } else {
      return '${duration.inDays}d ${duration.inHours % 24}h';
    }
  }

  List<QuotaGroup> _groupModels(List<ModelQuotaInfo> models) {
    // Simple grouping logic mirroring reactor.ts fallback
    // We can enhance this with exact logic later

    // For now, let's group by Series (Gemini, Claude, etc.)
    final Map<String, List<ModelQuotaInfo>> groupsMap = {};

    for (var model in models) {
      String groupName = 'Other';
      if (model.label.contains('Gemini')) groupName = 'Gemini';
      else if (model.label.contains('Claude')) groupName = 'Claude';
      else if (model.label.contains('GPT')) groupName = 'GPT';

      groupsMap.putIfAbsent(groupName, () => []).add(model);
    }

    final List<QuotaGroup> groups = [];
    groupsMap.forEach((name, groupModels) {
      // Find min percentage
      double minPct = 100;
      for (var m in groupModels) {
        if ((m.remainingPercentage ?? 0) < minPct) minPct = m.remainingPercentage ?? 0;
      }

      groups.add(QuotaGroup(
        groupId: name,
        groupName: name,
        models: groupModels,
        remainingPercentage: minPct,
        resetTime: groupModels.first.resetTime,
        resetTimeDisplay: groupModels.first.resetTimeDisplay,
        timeUntilResetFormatted: groupModels.first.timeUntilResetFormatted,
      ));
    });

    return groups;
  }

  // --- Mock Data ---
  Future<QuotaSnapshot> _getMockData() async {
    await Future.delayed(const Duration(seconds: 1));
    final now = DateTime.now();
    final reset = now.add(const Duration(hours: 4, minutes: 20));

    final m1 = ModelQuotaInfo(
      label: 'Claude 3.5 Sonnet',
      modelId: 'claude-3-5-sonnet',
      remainingPercentage: 85,
      remainingFraction: 0.85,
      resetTime: reset,
      resetTimeDisplay: '18:00',
      timeUntilReset: 15000000,
      timeUntilResetFormatted: '4h 20m',
      isRecommended: true,
      tagTitle: 'Thinking',
    );

    final m2 = ModelQuotaInfo(
      label: 'Gemini 1.5 Pro',
      modelId: 'gemini-1-5-pro',
      remainingPercentage: 20,
      remainingFraction: 0.2,
      resetTime: reset,
      resetTimeDisplay: '18:00',
      timeUntilReset: 15000000,
      timeUntilResetFormatted: '4h 20m',
      isExhausted: false,
    );
     final m3 = ModelQuotaInfo(
      label: 'Gemini 1.5 Flash',
      modelId: 'gemini-1-5-flash',
      remainingPercentage: 100,
      remainingFraction: 1.0,
      resetTime: reset,
      resetTimeDisplay: '18:00',
      timeUntilReset: 15000000,
      timeUntilResetFormatted: '4h 20m',
      isExhausted: false,
    );

    return QuotaSnapshot(
      timestamp: now,
      isConnected: true,
      userInfo: UserInfo(
        name: 'Mock User',
        email: 'mock@example.com',
        planName: 'Pro',
        tier: 'Pro Tier',
        tierDescription: 'Professional Plan',
        canBuyMoreCredits: true,
        monthlyPromptCredits: 500,
        availablePromptCredits: 350,
        monthlyFlowCredits: 1000,
        availableFlowCredits: 800,
      ),
      models: [m1, m2, m3],
      groups: [
        QuotaGroup(
          groupId: 'g1',
          groupName: 'Premium Models',
          models: [m1, m2],
          remainingPercentage: 20,
          resetTime: reset,
          resetTimeDisplay: '18:00',
          timeUntilResetFormatted: '4h 20m',
        ),
         QuotaGroup(
          groupId: 'g2',
          groupName: 'Flash Models',
          models: [m3],
          remainingPercentage: 100,
          resetTime: reset,
          resetTimeDisplay: '18:00',
          timeUntilResetFormatted: '4h 20m',
        )
      ]
    );
  }
}
