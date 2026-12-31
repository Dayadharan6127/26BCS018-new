// Domain models for SpareSwap covering users, vehicles, parts, fitment records,
// listings, photos, pickup requests, and reviews.
//
// All models use stable unique string IDs, include lightweight validation helpers,
// and serialize cleanly to JSON so a future remote backend can adopt the same schema.

class ValidationException implements Exception {
  const ValidationException(this.message);
  final String message;

  @override
  String toString() => 'ValidationException: $message';
}

String _requireNonEmpty(String value, String fieldName) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw ValidationException('$fieldName must not be empty.');
  }
  return trimmed;
}

class AppUser {
  AppUser({
    required String id,
    required String displayAlias,
    required String approxArea,
    required this.rating,
    required this.reviewCount,
    this.isDemoUser = true,
  })  : id = _requireNonEmpty(id, 'AppUser.id'),
        displayAlias = _requireNonEmpty(displayAlias, 'AppUser.displayAlias'),
        approxArea = _requireNonEmpty(approxArea, 'AppUser.approxArea') {
    if (rating < 0 || rating > 5) {
      throw const ValidationException('AppUser.rating must be between 0 and 5.');
    }
    if (reviewCount < 0) {
      throw const ValidationException('AppUser.reviewCount must be non-negative.');
    }
  }

  /// Stable unique ID.
  final String id;

  /// Masked public alias (never exposes raw phone or email).
  final String displayAlias;

  /// Approximate zone only (never exposes exact street address).
  final String approxArea;

  final double rating;
  final int reviewCount;
  final bool isDemoUser;

  Map<String, dynamic> toJson() => {
        'id': id,
        'displayAlias': displayAlias,
        'approxArea': approxArea,
        'rating': rating,
        'reviewCount': reviewCount,
        'isDemoUser': isDemoUser,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        displayAlias: json['displayAlias'] as String,
        approxArea: json['approxArea'] as String,
        rating: (json['rating'] as num).toDouble(),
        reviewCount: json['reviewCount'] as int,
        isDemoUser: (json['isDemoUser'] as bool?) ?? true,
      );
}

class Part {
  Part({
    required String id,
    required String name,
    required String category,
    required String vehicleType,
    this.oemPartNumber = '',
  })  : id = _requireNonEmpty(id, 'Part.id'),
        name = _requireNonEmpty(name, 'Part.name'),
        category = _requireNonEmpty(category, 'Part.category'),
        vehicleType = _requireNonEmpty(vehicleType, 'Part.vehicleType');

  final String id;
  final String name;
  final String category;
  final String vehicleType;
  final String oemPartNumber;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'vehicleType': vehicleType,
        'oemPartNumber': oemPartNumber,
      };

  factory Part.fromJson(Map<String, dynamic> json) => Part(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        vehicleType: json['vehicleType'] as String,
        oemPartNumber: (json['oemPartNumber'] as String?) ?? '',
      );
}

class FitmentRecord {
  FitmentRecord({
    required String id,
    required String partId,
    required String vehicleMake,
    required String vehicleModel,
    required this.yearFrom,
    required this.yearTo,
    this.notes = '',
  })  : id = _requireNonEmpty(id, 'FitmentRecord.id'),
        partId = _requireNonEmpty(partId, 'FitmentRecord.partId'),
        vehicleMake = _requireNonEmpty(vehicleMake, 'FitmentRecord.vehicleMake'),
        vehicleModel = _requireNonEmpty(vehicleModel, 'FitmentRecord.vehicleModel') {
    if (yearFrom > yearTo) {
      throw const ValidationException('FitmentRecord.yearFrom cannot exceed yearTo.');
    }
  }

  final String id;
  final String partId;
  final String vehicleMake;
  final String vehicleModel;
  final int yearFrom;
  final int yearTo;
  final String notes;

  bool matches(String make, String model, int year) {
    return vehicleMake.toLowerCase() == make.trim().toLowerCase() &&
        vehicleModel.toLowerCase() == model.trim().toLowerCase() &&
        year >= yearFrom &&
        year <= yearTo;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'partId': partId,
        'vehicleMake': vehicleMake,
        'vehicleModel': vehicleModel,
        'yearFrom': yearFrom,
        'yearTo': yearTo,
        'notes': notes,
      };

  factory FitmentRecord.fromJson(Map<String, dynamic> json) => FitmentRecord(
        id: json['id'] as String,
        partId: json['partId'] as String,
        vehicleMake: json['vehicleMake'] as String,
        vehicleModel: json['vehicleModel'] as String,
        yearFrom: json['yearFrom'] as int,
        yearTo: json['yearTo'] as int,
        notes: (json['notes'] as String?) ?? '',
      );
}

class ListingPhoto {
  ListingPhoto({
    required String id,
    required String listingId,
    required String uri,
    this.caption = '',
    this.sortOrder = 0,
  })  : id = _requireNonEmpty(id, 'ListingPhoto.id'),
        listingId = _requireNonEmpty(listingId, 'ListingPhoto.listingId'),
        uri = _requireNonEmpty(uri, 'ListingPhoto.uri') {
    if (sortOrder < 0) {
      throw const ValidationException('ListingPhoto.sortOrder must be non-negative.');
    }
  }

  final String id;
  final String listingId;

  /// Local asset/file path in offline mode, or HTTPS URL once backed by cloud storage.
  final String uri;
  final String caption;
  final int sortOrder;

  Map<String, dynamic> toJson() => {
        'id': id,
        'listingId': listingId,
        'uri': uri,
        'caption': caption,
        'sortOrder': sortOrder,
      };

  factory ListingPhoto.fromJson(Map<String, dynamic> json) => ListingPhoto(
        id: json['id'] as String,
        listingId: json['listingId'] as String,
        uri: json['uri'] as String,
        caption: (json['caption'] as String?) ?? '',
        sortOrder: (json['sortOrder'] as int?) ?? 0,
      );
}

class SellerReview {
  SellerReview({
    required String id,
    required String sellerId,
    required String reviewerAlias,
    required this.rating,
    required String comment,
    required this.createdAt,
    this.isDemoData = true,
  })  : id = _requireNonEmpty(id, 'SellerReview.id'),
        sellerId = _requireNonEmpty(sellerId, 'SellerReview.sellerId'),
        reviewerAlias = _requireNonEmpty(reviewerAlias, 'SellerReview.reviewerAlias'),
        comment = _requireNonEmpty(comment, 'SellerReview.comment') {
    if (rating < 1 || rating > 5) {
      throw const ValidationException('SellerReview.rating must be between 1 and 5.');
    }
  }

  final String id;
  final String sellerId;
  final String reviewerAlias;
  final int rating;
  final String comment;
  final DateTime createdAt;
  final bool isDemoData;

  Map<String, dynamic> toJson() => {
        'id': id,
        'sellerId': sellerId,
        'reviewerAlias': reviewerAlias,
        'rating': rating,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
        'isDemoData': isDemoData,
      };

  factory SellerReview.fromJson(Map<String, dynamic> json) => SellerReview(
        id: json['id'] as String,
        sellerId: json['sellerId'] as String,
        reviewerAlias: json['reviewerAlias'] as String,
        rating: json['rating'] as int,
        comment: json['comment'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        isDemoData: (json['isDemoData'] as bool?) ?? true,
      );
}
