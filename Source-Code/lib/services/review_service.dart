// Review and rating service for SpareSwap linked to completed pickup requests.
//
// Enforces one review per completed pickup, computes seller average rating and
// review count, supports reporting reviews, and labels seeded sample reviews
// clearly so they are never mistaken for genuine user feedback.

class PickupReview {
  const PickupReview({
    required this.id,
    required this.pickupRequestId,
    required this.sellerAlias,
    required this.reviewerAlias,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.isSampleData = false,
    this.isReported = false,
  });

  final String id;
  final String pickupRequestId;
  final String sellerAlias;
  final String reviewerAlias;
  final int rating;
  final String comment;
  final DateTime createdAt;
  final bool isSampleData;
  final bool isReported;

  PickupReview copyWith({bool? isReported}) => PickupReview(
        id: id,
        pickupRequestId: pickupRequestId,
        sellerAlias: sellerAlias,
        reviewerAlias: reviewerAlias,
        rating: rating,
        comment: comment,
        createdAt: createdAt,
        isSampleData: isSampleData,
        isReported: isReported ?? this.isReported,
      );
}

class SellerRatingSummary {
  const SellerRatingSummary({
    required this.averageRating,
    required this.reviewCount,
    required this.containsSampleData,
  });

  final double averageRating;
  final int reviewCount;
  final bool containsSampleData;
}

class ReviewService {
  ReviewService({List<PickupReview>? initialReviews})
      : _reviews = List.of(initialReviews ?? _seedSampleReviews());

  final List<PickupReview> _reviews;

  List<PickupReview> reviewsForSeller(String sellerAlias) =>
      _reviews.where((r) => r.sellerAlias == sellerAlias).toList();

  bool hasReviewedPickup(String pickupRequestId) =>
      _reviews.any((r) => r.pickupRequestId == pickupRequestId);

  /// Returns an error string if invalid or duplicate, or `null` on success.
  String? submitReview({
    required String pickupRequestId,
    required bool isPickupCompleted,
    required String sellerAlias,
    required String reviewerAlias,
    required int rating,
    required String comment,
  }) {
    if (!isPickupCompleted) {
      return 'Reviews can only be submitted after a pickup is completed.';
    }
    if (hasReviewedPickup(pickupRequestId)) {
      return 'You have already submitted a review for this completed pickup.';
    }
    if (rating < 1 || rating > 5) {
      return 'Rating must be between 1 and 5 stars.';
    }
    final trimmed = comment.trim();
    if (trimmed.isEmpty) {
      return 'Please add a short review comment.';
    }

    _reviews.insert(
      0,
      PickupReview(
        id: 'rev-${DateTime.now().millisecondsSinceEpoch}',
        pickupRequestId: pickupRequestId,
        sellerAlias: sellerAlias,
        reviewerAlias: reviewerAlias,
        rating: rating,
        comment: trimmed,
        createdAt: DateTime.now(),
        isSampleData: false,
      ),
    );
    return null;
  }

  /// Flags a review for moderation. Returns `true` if found and reported.
  bool reportReview(String reviewId) {
    final idx = _reviews.indexWhere((r) => r.id == reviewId);
    if (idx == -1) return false;
    _reviews[idx] = _reviews[idx].copyWith(isReported: true);
    return true;
  }

  SellerRatingSummary summaryForSeller(String sellerAlias) {
    final items = reviewsForSeller(sellerAlias);
    if (items.isEmpty) {
      return const SellerRatingSummary(
        averageRating: 0,
        reviewCount: 0,
        containsSampleData: false,
      );
    }
    final total = items.fold<int>(0, (sum, r) => sum + r.rating);
    return SellerRatingSummary(
      averageRating: total / items.length,
      reviewCount: items.length,
      containsSampleData: items.any((r) => r.isSampleData),
    );
  }

  static List<PickupReview> _seedSampleReviews() => [
        PickupReview(
          id: 'rev-sample-1',
          pickupRequestId: 'req-sample-1',
          sellerAlias: 'Aarav K. (Demo)',
          reviewerAlias: 'Vikram R. (Sample)',
          rating: 5,
          comment: 'Sample demo review: rotors matched description and meetup was on time.',
          createdAt: DateTime(2026, 12, 20),
          isSampleData: true,
        ),
        PickupReview(
          id: 'rev-sample-2',
          pickupRequestId: 'req-sample-2',
          sellerAlias: 'Meera S. (Demo)',
          reviewerAlias: 'Ananya T. (Sample)',
          rating: 5,
          comment: 'Sample demo review: headlamp tabs intact, easy public station pickup.',
          createdAt: DateTime(2026, 12, 22),
          isSampleData: true,
        ),
      ];
}
