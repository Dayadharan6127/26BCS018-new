enum VehicleType { car, bike }

enum PartCategory { engine, brakes, electrical, body, suspension, wheels, accessories }

enum PartCondition { likeNew, good, fair, refurbished }

enum ListingAvailability { available, reserved, sold }

class VehicleProfile {
  const VehicleProfile({
    required this.id,
    required this.type,
    required this.make,
    required this.model,
    required this.year,
    required this.variant,
  });

  final String id;
  final VehicleType type;
  final String make;
  final String model;
  final int year;
  final String variant;

  String get displayName => '$year $make $model${variant.isEmpty ? '' : ' $variant'}';

  String get fitmentKey => '$make $model'.toLowerCase();

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'make': make,
        'model': model,
        'year': year,
        'variant': variant,
      };

  factory VehicleProfile.fromJson(Map<String, dynamic> json) => VehicleProfile(
        id: json['id'] as String,
        type: VehicleType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => VehicleType.car,
        ),
        make: json['make'] as String,
        model: json['model'] as String,
        year: json['year'] as int,
        variant: (json['variant'] as String?) ?? '',
      );
}

class PartListing {
  const PartListing({
    required this.id,
    required this.title,
    required this.description,
    required this.vehicleType,
    required this.category,
    required this.condition,
    required this.priceInr,
    required this.compatibleModels,
    required this.approxArea,
    required this.approxDistanceKm,
    required this.sellerAlias,
    required this.sellerRating,
    required this.isMine,
    required this.isDemoData,
    required this.createdAt,
    this.quantity = 1,
    this.partNumber = '',
    this.availability = ListingAvailability.available,
  });

  final String id;
  final String title;
  final String description;
  final VehicleType vehicleType;
  final PartCategory category;
  final PartCondition condition;
  final int priceInr;
  final int quantity;
  final String partNumber;
  final ListingAvailability availability;
  final List<String> compatibleModels;

  /// Protected location: only approximate area/zone, never exact street address.
  final String approxArea;
  final double approxDistanceKm;

  /// Protected contact: masked alias only, never phone/email in public listing.
  final String sellerAlias;
  final double sellerRating;
  final bool isMine;
  final bool isDemoData;
  final DateTime createdAt;

  bool fitsVehicle(VehicleProfile? vehicle) {
    if (vehicle == null) return false;
    if (vehicle.type != vehicleType) return false;
    final key = vehicle.fitmentKey;
    return compatibleModels.any((m) {
      final lower = m.toLowerCase();
      return lower.contains(key) || key.contains(lower);
    });
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'vehicleType': vehicleType.name,
        'category': category.name,
        'condition': condition.name,
        'priceInr': priceInr,
        'quantity': quantity,
        'partNumber': partNumber,
        'availability': availability.name,
        'compatibleModels': compatibleModels,
        'approxArea': approxArea,
        'approxDistanceKm': approxDistanceKm,
        'sellerAlias': sellerAlias,
        'sellerRating': sellerRating,
        'isMine': isMine,
        'isDemoData': isDemoData,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PartListing.fromJson(Map<String, dynamic> json) => PartListing(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        vehicleType: VehicleType.values.firstWhere(
          (e) => e.name == json['vehicleType'],
          orElse: () => VehicleType.car,
        ),
        category: PartCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => PartCategory.accessories,
        ),
        condition: PartCondition.values.firstWhere(
          (e) => e.name == json['condition'],
          orElse: () => PartCondition.good,
        ),
        priceInr: json['priceInr'] as int,
        quantity: (json['quantity'] as int?) ?? 1,
        partNumber: (json['partNumber'] as String?) ?? '',
        availability: ListingAvailability.values.firstWhere(
          (e) => e.name == json['availability'],
          orElse: () => ListingAvailability.available,
        ),
        compatibleModels: List<String>.from(json['compatibleModels'] as List),
        approxArea: json['approxArea'] as String,
        approxDistanceKm: (json['approxDistanceKm'] as num).toDouble(),
        sellerAlias: json['sellerAlias'] as String,
        sellerRating: (json['sellerRating'] as num).toDouble(),
        isMine: (json['isMine'] as bool?) ?? false,
        isDemoData: (json['isDemoData'] as bool?) ?? true,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

enum RequestStatus { pending, accepted, declined, cancelled, completed }

class PickupRequest {
  const PickupRequest({
    required this.id,
    required this.listingId,
    required this.listingTitle,
    required this.approxArea,
    required this.offeredPriceInr,
    required this.buyerAlias,
    required this.sellerAlias,
    required this.preferredWindow,
    required this.note,
    required this.status,
    required this.isIncomingToSeller,
    required this.safeMeetupZone,
    required this.relayCode,
    required this.createdAt,
  });

  final String id;
  final String listingId;
  final String listingTitle;
  final String approxArea;
  final int offeredPriceInr;
  final String buyerAlias;
  final String sellerAlias;
  final String preferredWindow;
  final String note;
  final RequestStatus status;
  final bool isIncomingToSeller;

  /// Only revealed after the request is accepted; still avoids raw home address/phone.
  final String safeMeetupZone;
  final String relayCode;
  final DateTime createdAt;

  PickupRequest copyWith({RequestStatus? status}) => PickupRequest(
        id: id,
        listingId: listingId,
        listingTitle: listingTitle,
        approxArea: approxArea,
        offeredPriceInr: offeredPriceInr,
        buyerAlias: buyerAlias,
        sellerAlias: sellerAlias,
        preferredWindow: preferredWindow,
        note: note,
        status: status ?? this.status,
        isIncomingToSeller: isIncomingToSeller,
        safeMeetupZone: safeMeetupZone,
        relayCode: relayCode,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'listingId': listingId,
        'listingTitle': listingTitle,
        'approxArea': approxArea,
        'offeredPriceInr': offeredPriceInr,
        'buyerAlias': buyerAlias,
        'sellerAlias': sellerAlias,
        'preferredWindow': preferredWindow,
        'note': note,
        'status': status.name,
        'isIncomingToSeller': isIncomingToSeller,
        'safeMeetupZone': safeMeetupZone,
        'relayCode': relayCode,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PickupRequest.fromJson(Map<String, dynamic> json) => PickupRequest(
        id: json['id'] as String,
        listingId: json['listingId'] as String,
        listingTitle: json['listingTitle'] as String,
        approxArea: json['approxArea'] as String,
        offeredPriceInr: json['offeredPriceInr'] as int,
        buyerAlias: json['buyerAlias'] as String,
        sellerAlias: json['sellerAlias'] as String,
        preferredWindow: json['preferredWindow'] as String,
        note: (json['note'] as String?) ?? '',
        status: RequestStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => RequestStatus.pending,
        ),
        isIncomingToSeller: (json['isIncomingToSeller'] as bool?) ?? false,
        safeMeetupZone: json['safeMeetupZone'] as String,
        relayCode: json['relayCode'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
