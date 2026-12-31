import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/marketplace_models.dart';
import 'package:rainwater_calculator/services/safety_moderation_service.dart';

void main() {
  test('Reporting a listing moves it to underReview moderation state', () {
    final service = SafetyModerationService();
    expect(service.statusForListing('lst-1'), ModerationStatus.active);

    service.reportListing('lst-1', 'Suspected counterfeit');
    expect(service.statusForListing('lst-1'), ModerationStatus.underReview);
    expect(service.reports.length, 1);
  });

  test('Blocking users and listings works', () {
    final service = SafetyModerationService();
    service.blockUser('seller-9');
    service.blockListing('lst-9');

    expect(service.isUserBlocked('seller-9'), isTrue);
    expect(service.isListingBlocked('lst-9'), isTrue);
  });

  test('Flags safety-critical part categories accurately', () {
    expect(SafetyModerationService.isSafetyCritical(PartCategory.brakes), isTrue);
    expect(SafetyModerationService.isSafetyCritical(PartCategory.suspension), isTrue);
    expect(SafetyModerationService.isSafetyCritical(PartCategory.wheels), isTrue);
    expect(SafetyModerationService.isSafetyCritical(PartCategory.accessories), isFalse);
  });
}
