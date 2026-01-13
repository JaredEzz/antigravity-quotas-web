
class QuotaSnapshot {
  final DateTime timestamp;
  final UserInfo? userInfo;
  final List<ModelQuotaInfo> models;
  final List<QuotaGroup>? groups;
  final bool isConnected;
  final String? errorMessage;
  final String? localAccountEmail;

  QuotaSnapshot({
    required this.timestamp,
    this.userInfo,
    required this.models,
    this.groups,
    this.isConnected = false,
    this.errorMessage,
    this.localAccountEmail,
  });

  factory QuotaSnapshot.offline({String? errorMessage}) {
    return QuotaSnapshot(
      timestamp: DateTime.now(),
      models: [],
      isConnected: false,
      errorMessage: errorMessage,
    );
  }
}

class UserInfo {
  final String name;
  final String email;
  final String planName;
  final String tier;
  final String tierDescription;
  final String? upgradeUri;
  final String? upgradeText;
  final bool canBuyMoreCredits;
  final double monthlyPromptCredits;
  final double availablePromptCredits;
  final double monthlyFlowCredits;
  final double availableFlowCredits;

  UserInfo({
    required this.name,
    required this.email,
    required this.planName,
    required this.tier,
    required this.tierDescription,
    this.upgradeUri,
    this.upgradeText,
    required this.canBuyMoreCredits,
    required this.monthlyPromptCredits,
    required this.availablePromptCredits,
    required this.monthlyFlowCredits,
    required this.availableFlowCredits,
  });
}

class ModelQuotaInfo {
  final String label;
  final String modelId;
  final double? remainingFraction;
  final double? remainingPercentage;
  final bool isExhausted;
  final DateTime resetTime;
  final String resetTimeDisplay;
  final int timeUntilReset; // milliseconds
  final String timeUntilResetFormatted;
  final bool resetTimeValid;
  final bool supportsImages;
  final bool isRecommended;
  final String? tagTitle;

  ModelQuotaInfo({
    required this.label,
    required this.modelId,
    this.remainingFraction,
    this.remainingPercentage,
    this.isExhausted = false,
    required this.resetTime,
    required this.resetTimeDisplay,
    required this.timeUntilReset,
    required this.timeUntilResetFormatted,
    this.resetTimeValid = true,
    this.supportsImages = false,
    this.isRecommended = false,
    this.tagTitle,
  });
}

class QuotaGroup {
  final String groupId;
  final String groupName;
  final List<ModelQuotaInfo> models;
  final double remainingPercentage;
  final DateTime resetTime;
  final String resetTimeDisplay;
  final String timeUntilResetFormatted;
  final bool isExhausted;

  QuotaGroup({
    required this.groupId,
    required this.groupName,
    required this.models,
    required this.remainingPercentage,
    required this.resetTime,
    required this.resetTimeDisplay,
    required this.timeUntilResetFormatted,
    this.isExhausted = false,
  });
}
