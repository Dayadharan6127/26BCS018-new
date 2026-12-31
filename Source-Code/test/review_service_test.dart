import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/services/review_service.dart';

void main() {
  test('Allows only one review per completed pickup and computes average', () {
    final service = ReviewService(initialReviews: []);

    // Reject uncompleted pickup
    expect(
      service.submitReview(
        pickupRequestId: 'req-1',
        isPickupCompleted: false,
        sellerAlias: 'Seller A',
        reviewerAlias: 'Buyer B',
        rating: 5,
        comment: 'Great!',
      ),
      isNotNull,
    );

    // First valid review succeeds
    expect(
      service.submitReview(
        pickupRequestId: 'req-1',
        isPickupCompleted: true,
        sellerAlias: 'Seller A',
        reviewerAlias: 'Buyer B',
        rating: 5,
        comment: 'Part matched listing.',
      ),
      isNull,
    );

    // Duplicate review for same completed pickup is blocked
    expect(
      service.submitReview(
        pickupRequestId: 'req-1',
        isPickupCompleted: true,
        sellerAlias: 'Seller A',
        reviewerAlias: 'Buyer B',
        rating: 4,
        comment: 'Duplicate attempt.',
      ),
      isNotNull,
    );

    service.submitReview(
      pickupRequestId: 'req-2',
      isPickupCompleted: true,
      sellerAlias: 'Seller A',
      reviewerAlias: 'Buyer C',
      rating: 3,
      comment: 'Decent condition.',
    );

    final summary = service.summaryForSeller('Seller A');
    expect(summary.reviewCount, 2);
    expect(summary.averageRating, 4.0);
  });

  test('Flags a reported review', () {
    final service = ReviewService();
    expect(service.reportReview('rev-sample-1'), isTrue);
    expect(service.reviewsForSeller('Aarav K. (Demo)').first.isReported, isTrue);
  });
}
