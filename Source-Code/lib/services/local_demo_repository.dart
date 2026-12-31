import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/marketplace_models.dart';
import 'marketplace_repository.dart';

/// Offline-first implementation using SharedPreferences and clearly labelled
/// fictional demo data. Exact phone numbers, emails, and street addresses are
/// never stored or exposed.
class LocalDemoRepository implements MarketplaceRepository {
  static const _listingsKey = 'spareswap_demo_listings_v1';
  static const _requestsKey = 'spareswap_demo_requests_v1';
  static const _garageKey = 'spareswap_demo_garage_v1';

  @override
  bool get isDemoMode => true;

  @override
  Future<List<PartListing>> fetchListings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_listingsKey);
    if (raw == null) {
      final seeded = _seedListings();
      await _saveListings(prefs, seeded);
      return seeded;
    }
    final list = (jsonDecode(raw) as List)
        .map((e) => PartListing.fromJson(e as Map<String, dynamic>))
        .toList();
    return list;
  }

  @override
  Future<List<PickupRequest>> fetchPickupRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_requestsKey);
    if (raw == null) {
      final seeded = _seedRequests();
      await _saveRequests(prefs, seeded);
      return seeded;
    }
    return (jsonDecode(raw) as List)
        .map((e) => PickupRequest.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<VehicleProfile>> fetchGarage() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_garageKey);
    if (raw == null) {
      final seeded = _seedGarage();
      await _saveGarage(prefs, seeded);
      return seeded;
    }
    return (jsonDecode(raw) as List)
        .map((e) => VehicleProfile.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<PartListing> createListing(PartListing listing) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await fetchListings();
    final updated = [listing, ...current];
    await _saveListings(prefs, updated);
    return listing;
  }

  @override
  Future<void> deleteListing(String listingId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await fetchListings();
    final updated = current.where((l) => l.id != listingId).toList();
    await _saveListings(prefs, updated);
  }

  @override
  Future<PickupRequest> createPickupRequest(PickupRequest request) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await fetchPickupRequests();
    final updated = [request, ...current];
    await _saveRequests(prefs, updated);
    return request;
  }

  @override
  Future<PickupRequest> updateRequestStatus(String requestId, RequestStatus status) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await fetchPickupRequests();
    late PickupRequest target;
    final updated = current.map((r) {
      if (r.id == requestId) {
        target = r.copyWith(status: status);
        return target;
      }
      return r;
    }).toList();
    await _saveRequests(prefs, updated);
    return target;
  }

  @override
  Future<VehicleProfile> addVehicle(VehicleProfile vehicle) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await fetchGarage();
    final updated = [...current, vehicle];
    await _saveGarage(prefs, updated);
    return vehicle;
  }

  @override
  Future<void> removeVehicle(String vehicleId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await fetchGarage();
    final updated = current.where((v) => v.id != vehicleId).toList();
    await _saveGarage(prefs, updated);
  }

  @override
  Future<void> resetDemoData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_listingsKey);
    await prefs.remove(_requestsKey);
    await prefs.remove(_garageKey);
    await _saveListings(prefs, _seedListings());
    await _saveRequests(prefs, _seedRequests());
    await _saveGarage(prefs, _seedGarage());
  }

  Future<void> _saveListings(SharedPreferences prefs, List<PartListing> items) =>
      prefs.setString(_listingsKey, jsonEncode(items.map((e) => e.toJson()).toList()));

  Future<void> _saveRequests(SharedPreferences prefs, List<PickupRequest> items) =>
      prefs.setString(_requestsKey, jsonEncode(items.map((e) => e.toJson()).toList()));

  Future<void> _saveGarage(SharedPreferences prefs, List<VehicleProfile> items) =>
      prefs.setString(_garageKey, jsonEncode(items.map((e) => e.toJson()).toList()));

  List<VehicleProfile> _seedGarage() => const [
        VehicleProfile(
          id: 'veh-1',
          type: VehicleType.car,
          make: 'Hyundai',
          model: 'i20',
          year: 2021,
          variant: 'Sportz 1.2L',
        ),
        VehicleProfile(
          id: 'veh-2',
          type: VehicleType.bike,
          make: 'Royal Enfield',
          model: 'Classic 350',
          year: 2022,
          variant: 'Reborn',
        ),
      ];

  List<PartListing> _seedListings() {
    final now = DateTime.now();
    return [
      PartListing(
        id: 'lst-1',
        title: 'OEM Front Brake Disc Rotor Set',
        description:
            'Lightly used ventilated front brake rotors removed during a performance upgrade. No warping, ~85% thickness remaining. Demo listing for testing fitment and pickup.',
        vehicleType: VehicleType.car,
        category: PartCategory.brakes,
        condition: PartCondition.likeNew,
        priceInr: 3200,
        compatibleModels: const ['Hyundai i20', 'Hyundai Venue', 'Kia Sonet'],
        approxArea: 'Indiranagar Zone',
        approxDistanceKm: 2.8,
        sellerAlias: 'Aarav K. (Demo)',
        sellerRating: 4.8,
        isMine: false,
        isDemoData: true,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      PartListing(
        id: 'lst-2',
        title: 'LED Headlight Assembly (Right)',
        description:
            'Clean projector headlamp unit with intact mounting tabs and working DRL strip. Minor dust inside housing seal. Demo listing.',
        vehicleType: VehicleType.car,
        category: PartCategory.electrical,
        condition: PartCondition.good,
        priceInr: 4800,
        compatibleModels: const ['Maruti Swift', 'Maruti Baleno'],
        approxArea: 'Koramangala Zone',
        approxDistanceKm: 4.5,
        sellerAlias: 'Meera S. (Demo)',
        sellerRating: 4.9,
        isMine: false,
        isDemoData: true,
        createdAt: now.subtract(const Duration(hours: 14)),
      ),
      PartListing(
        id: 'lst-3',
        title: 'Touring Windshield Visor (Smoked)',
        description:
            'Height-adjustable smoked touring visor with steel mounting brackets. Reduces highway wind buffeting. Fictional demo item.',
        vehicleType: VehicleType.bike,
        category: PartCategory.accessories,
        condition: PartCondition.likeNew,
        priceInr: 1450,
        compatibleModels: const ['Royal Enfield Classic 350', 'Royal Enfield Meteor 350'],
        approxArea: 'Jayanagar Zone',
        approxDistanceKm: 3.1,
        sellerAlias: 'Rohan D. (Demo)',
        sellerRating: 4.7,
        isMine: false,
        isDemoData: true,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      PartListing(
        id: 'lst-4',
        title: 'Chain & Sprocket Kit (42T)',
        description:
            'Sealed O-ring drive chain with front and rear sprockets. Used for roughly 2,000 km before switching gearing ratio.',
        vehicleType: VehicleType.bike,
        category: PartCategory.engine,
        condition: PartCondition.good,
        priceInr: 1900,
        compatibleModels: const ['Yamaha R15 V4', 'Yamaha MT-15'],
        approxArea: 'Whitefield Zone',
        approxDistanceKm: 8.2,
        sellerAlias: 'Karthik M. (Demo)',
        sellerRating: 4.6,
        isMine: false,
        isDemoData: true,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      PartListing(
        id: 'lst-5',
        title: 'Left Side Wing Mirror (Power Fold)',
        description:
            'My own spare wing mirror with indicator lens intact, painted Polar White. Demo seller listing you can manage in the Sell tab.',
        vehicleType: VehicleType.car,
        category: PartCategory.body,
        condition: PartCondition.refurbished,
        priceInr: 2100,
        compatibleModels: const ['Hyundai i20', 'Hyundai i10 Nios'],
        approxArea: 'HSR Layout Zone',
        approxDistanceKm: 1.5,
        sellerAlias: 'You (Demo Seller)',
        sellerRating: 4.9,
        isMine: true,
        isDemoData: true,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      PartListing(
        id: 'lst-6',
        title: 'Rear Gas-Charged Shock Absorber Pair',
        description:
            'Balanced pair of rear twin-tube shocks with bushings included. No oil leaks detected during inspection.',
        vehicleType: VehicleType.bike,
        category: PartCategory.suspension,
        condition: PartCondition.fair,
        priceInr: 2300,
        compatibleModels: const ['Royal Enfield Classic 350', 'Royal Enfield Bullet 350'],
        approxArea: 'Malleshwaram Zone',
        approxDistanceKm: 6.4,
        sellerAlias: 'Nikhil P. (Demo)',
        sellerRating: 4.5,
        isMine: false,
        isDemoData: true,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
    ];
  }

  List<PickupRequest> _seedRequests() {
    final now = DateTime.now();
    return [
      PickupRequest(
        id: 'req-1',
        listingId: 'lst-5',
        listingTitle: 'Left Side Wing Mirror (Power Fold)',
        approxArea: 'HSR Layout Zone',
        offeredPriceInr: 1950,
        buyerAlias: 'Priya N. (Demo)',
        sellerAlias: 'You (Demo Seller)',
        preferredWindow: 'Tomorrow, 5:00 PM – 6:30 PM',
        note: 'Can meet near the public metro parking lot to inspect the connector pin.',
        status: RequestStatus.pending,
        isIncomingToSeller: true,
        safeMeetupZone: 'HSR Metro Station Public Parking (Demo)',
        relayCode: 'SS-4829',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      PickupRequest(
        id: 'req-2',
        listingId: 'lst-1',
        listingTitle: 'OEM Front Brake Disc Rotor Set',
        approxArea: 'Indiranagar Zone',
        offeredPriceInr: 3200,
        buyerAlias: 'You (Demo Buyer)',
        sellerAlias: 'Aarav K. (Demo)',
        preferredWindow: 'Saturday, 10:00 AM – 11:30 AM',
        note: 'Checking fitment for my 2021 Hyundai i20 Sportz.',
        status: RequestStatus.accepted,
        isIncomingToSeller: false,
        safeMeetupZone: 'Indiranagar 100ft Rd Public Fuel Station (Demo)',
        relayCode: 'SS-7310',
        createdAt: now.subtract(const Duration(hours: 20)),
      ),
    ];
  }
}
