import 'dart:async';
import 'package:flutter/material.dart';
import '../models.dart';
import '../services/api_service.dart';

class DashboardProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  QuotaSnapshot? _snapshot;
  bool _isLoading = false;
  String? _error;
  bool _mockMode = false;

  QuotaSnapshot? get snapshot => _snapshot;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isConnected => _snapshot?.isConnected ?? false;
  bool get mockMode => _mockMode;

  Timer? _refreshTimer;

  DashboardProvider() {
    _init();
  }

  Future<void> _init() async {
    await _apiService.init();
    _apiService.onCurrentUserChanged.listen((account) {
      if (account != null) {
        refresh();
      } else {
        _snapshot = null;
        notifyListeners();
      }
    });
  }

  void toggleMockMode() {
    _mockMode = !_mockMode;
    _apiService.setMockMode(_mockMode);
    refresh();
  }

  Future<void> signIn() async {
    _setLoading(true);
    try {
      await _apiService.signIn();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _apiService.signOut();
    _snapshot = null;
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_isLoading) return;
    _setLoading(true);
    _error = null;

    try {
      _snapshot = await _apiService.fetchQuota();
    } catch (e) {
      _error = e.toString();
      _snapshot = QuotaSnapshot.offline(errorMessage: e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      refresh();
    });
  }

  void stopAutoRefresh() {
    _refreshTimer?.cancel();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}
