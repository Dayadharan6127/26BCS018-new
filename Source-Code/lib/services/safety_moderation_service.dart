// Safety, trust, and moderation service for SpareSwap.
//
// Supports reporting/blocking users and listings, moderation review states,
// anti-stolen/counterfeit policy text, and safety-critical part disclaimers.
// SpareSwap never certifies a used part's safety or roadworthiness.

import '../models/marketplace_models.dart';

enum ModerationStatus { active, underReview, removed }

enum ReportTargetType { listing, user }

class ModerationReport {
  const ModerationReport({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.reason,
    required this.createdAt,
  });

  final String id;
  final ReportTargetType targetType;
  final String targetId;
  final String reason;
  final DateTime createdAt;
}

class SafetyModerationService {
  static const String stolenAndCounterfeitPolicy =
      'Zero tolerance for stolen or counterfeit parts. Listings suspected of being '
      'stolen, cloned, or counterfeit may be reported and placed under review immediately.';

  static const String safetyCriticalDisclaimer =
      'Safety-critical part: have this part inspected and installed by a qualified '
      'mechanic before road use. SpareSwap does not certify safety or roadworthiness.';

  final List<ModerationReport> _reports = [];
  final Set<String> _blockedUsers = {};
  final Set<String> _blockedListings = {};
  final Map<String, ModerationStatus> _listingStatuses = {};

  List<ModerationReport> get reports => List.unmodifiable(_reports);

  static bool isSafetyCritical(PartCategory category) =>
      category == PartCategory.brakes ||
      category == PartCategory.suspension ||
      category == PartCategory.wheels;

  ModerationStatus statusForListing(String listingId) =>
      _listingStatuses[listingId] ?? ModerationStatus.active;

  bool isUserBlocked(String userId) => _blockedUsers.contains(userId);
  bool isListingBlocked(String listingId) => _blockedListings.contains(listingId);

  void reportListing(String listingId, String reason) {
    _reports.insert(
      0,
      ModerationReport(
        id: 'rep-${DateTime.now().millisecondsSinceEpoch}',
        targetType: ReportTargetType.listing,
        targetId: listingId,
        reason: reason.trim(),
        createdAt: DateTime.now(),
      ),
    );
    _listingStatuses[listingId] = ModerationStatus.underReview;
  }

  void reportUser(String userId, String reason) {
    _reports.insert(
      0,
      ModerationReport(
        id: 'rep-${DateTime.now().millisecondsSinceEpoch}',
        targetType: ReportTargetType.user,
        targetId: userId,
        reason: reason.trim(),
        createdAt: DateTime.now(),
      ),
    );
  }

  void blockUser(String userId) => _blockedUsers.add(userId);
  void blockListing(String listingId) => _blockedListings.add(listingId);
}
