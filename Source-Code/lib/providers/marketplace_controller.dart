import 'package:material_ui/material_ui.dart';

import '../models/marketplace_models.dart';
import '../services/marketplace_repository.dart';

class MarketplaceController extends ChangeNotifier {
  MarketplaceController(this._repository);

  final MarketplaceRepository _repository;

  bool get isDemoMode => _repository.isDemoMode;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  List<PartListing> _listings = [];
  List<PickupRequest> _requests = [];
  List<VehicleProfile> _garage = [];

  String _searchQuery = '';
  VehicleType? _selectedVehicleType;
  PartCategory? _selectedCategory;
  bool _onlyFittingActiveVehicle = false;
  String? _activeVehicleId;

  List<PartListing> get allListings => List.unmodifiable(_listings);
  List<PartListing> get myListings => _listings.where((l) => l.isMine).toList();
  List<PickupRequest> get allRequests => List.unmodifiable(_requests);
  List<PickupRequest> get buyerRequests => _requests.where((r) => !r.isIncomingToSeller).toList();
  List<PickupRequest> get sellerRequests => _requests.where((r) => r.isIncomingToSeller).toList();
  List<VehicleProfile> get garage => List.unmodifiable(_garage);

  String get searchQuery => _searchQuery;
  VehicleType? get selectedVehicleType => _selectedVehicleType;
  PartCategory? get selectedCategory => _selectedCategory;
  bool get onlyFittingActiveVehicle => _onlyFittingActiveVehicle;

  VehicleProfile? get activeVehicle {
    if (_garage.isEmpty) return null;
    if (_activeVehicleId == null) return _garage.first;
    return _garage.firstWhere(
      (v) => v.id == _activeVehicleId,
      orElse: () => _garage.first,
    );
  }

  List<PartListing> get filteredListings {
    final q = _searchQuery.trim().toLowerCase();
    return _listings.where((item) {
      if (_selectedVehicleType != null && item.vehicleType != _selectedVehicleType) {
        return false;
      }
      if (_selectedCategory != null && item.category != _selectedCategory) {
        return false;
      }
      if (_onlyFittingActiveVehicle && !item.fitsVehicle(activeVehicle)) {
        return false;
      }
      if (q.isNotEmpty) {
        final haystack = [
          item.title,
          item.description,
          item.approxArea,
          ...item.compatibleModels,
        ].join(' ').toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  int get pendingSellerRequestsCount =>
      sellerRequests.where((r) => r.status == RequestStatus.pending).length;

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();
    final results = await Future.wait([
      _repository.fetchListings(),
      _repository.fetchPickupRequests(),
      _repository.fetchGarage(),
    ]);
    _listings = results[0] as List<PartListing>;
    _requests = results[1] as List<PickupRequest>;
    _garage = results[2] as List<VehicleProfile>;
    if (_garage.isNotEmpty && _activeVehicleId == null) {
      _activeVehicleId = _garage.first.id;
    }
    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setVehicleType(VehicleType? type) {
    _selectedVehicleType = type;
    notifyListeners();
  }

  void setCategory(PartCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void toggleFitmentFilter(bool value) {
    _onlyFittingActiveVehicle = value;
    notifyListeners();
  }

  void selectActiveVehicle(String vehicleId) {
    _activeVehicleId = vehicleId;
    notifyListeners();
  }

  Future<void> createListing({
    required String title,
    required String description,
    required VehicleType vehicleType,
    required PartCategory category,
    required PartCondition condition,
    required int priceInr,
    required List<String> compatibleModels,
    required String approxArea,
  }) async {
    final listing = PartListing(
      id: 'lst-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      vehicleType: vehicleType,
      category: category,
      condition: condition,
      priceInr: priceInr,
      compatibleModels: compatibleModels,
      approxArea: approxArea.trim(),
      approxDistanceKm: 1.2,
      sellerAlias: 'You (Demo Seller)',
      sellerRating: 4.9,
      isMine: true,
      isDemoData: true,
      createdAt: DateTime.now(),
    );
    await _repository.createListing(listing);
    _listings = [listing, ..._listings];
    notifyListeners();
  }

  Future<void> deleteListing(String listingId) async {
    await _repository.deleteListing(listingId);
    _listings = _listings.where((l) => l.id != listingId).toList();
    notifyListeners();
  }

  Future<void> updateListing(PartListing updated) async {
    await _repository.deleteListing(updated.id);
    await _repository.createListing(updated);
    _listings = _listings.map((l) => l.id == updated.id ? updated : l).toList();
    notifyListeners();
  }

  Future<String?> sendPickupRequest({
    required PartListing listing,
    required int offeredPriceInr,
    required String preferredWindow,
    required String note,
  }) async {
    if (listing.availability == ListingAvailability.sold) {
      return 'This part has already been sold.';
    }
    if (listing.availability == ListingAvailability.reserved) {
      return 'This part is already reserved for another pickup.';
    }
    final hasDuplicate = _requests.any(
      (r) =>
          r.listingId == listing.id &&
          !r.isIncomingToSeller &&
          (r.status == RequestStatus.pending || r.status == RequestStatus.accepted),
    );
    if (hasDuplicate) {
      return 'You already have an active pickup request for this part.';
    }

    final codeSuffix = (DateTime.now().millisecondsSinceEpoch % 9000) + 1000;
    final request = PickupRequest(
      id: 'req-${DateTime.now().millisecondsSinceEpoch}',
      listingId: listing.id,
      listingTitle: listing.title,
      approxArea: listing.approxArea,
      offeredPriceInr: offeredPriceInr,
      buyerAlias: 'You (Demo Buyer)',
      sellerAlias: listing.sellerAlias,
      preferredWindow: preferredWindow,
      note: note.trim(),
      status: RequestStatus.pending,
      isIncomingToSeller: false,
      safeMeetupZone: '${listing.approxArea} Public Transit Hub (Demo)',
      relayCode: 'SS-$codeSuffix',
      createdAt: DateTime.now(),
    );
    await _repository.createPickupRequest(request);
    _requests = [request, ..._requests];
    notifyListeners();
    return null;
  }

  Future<void> updateRequestStatus(String requestId, RequestStatus status) async {
    final updated = await _repository.updateRequestStatus(requestId, status);
    _requests = _requests.map((r) => r.id == requestId ? updated : r).toList();

    // Sync listing availability to prevent duplicate reservations.
    final idx = _listings.indexWhere((l) => l.id == updated.listingId);
    if (idx != -1) {
      final listing = _listings[idx];
      final nextAvailability = switch (status) {
        RequestStatus.accepted => ListingAvailability.reserved,
        RequestStatus.completed => ListingAvailability.sold,
        RequestStatus.declined || RequestStatus.cancelled =>
          listing.availability == ListingAvailability.reserved
              ? ListingAvailability.available
              : listing.availability,
        RequestStatus.pending => listing.availability,
      };
      if (nextAvailability != listing.availability) {
        final nextListing = PartListing(
          id: listing.id,
          title: listing.title,
          description: listing.description,
          vehicleType: listing.vehicleType,
          category: listing.category,
          condition: listing.condition,
          priceInr: listing.priceInr,
          quantity: listing.quantity,
          partNumber: listing.partNumber,
          availability: nextAvailability,
          compatibleModels: listing.compatibleModels,
          approxArea: listing.approxArea,
          approxDistanceKm: listing.approxDistanceKm,
          sellerAlias: listing.sellerAlias,
          sellerRating: listing.sellerRating,
          isMine: listing.isMine,
          isDemoData: listing.isDemoData,
          createdAt: listing.createdAt,
        );
        await _repository.deleteListing(nextListing.id);
        await _repository.createListing(nextListing);
        _listings = _listings.map((l) => l.id == nextListing.id ? nextListing : l).toList();
      }
    }

    notifyListeners();
  }

  Future<void> addVehicle({
    required VehicleType type,
    required String make,
    required String model,
    required int year,
    required String variant,
  }) async {
    final vehicle = VehicleProfile(
      id: 'veh-${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      make: make.trim(),
      model: model.trim(),
      year: year,
      variant: variant.trim(),
    );
    await _repository.addVehicle(vehicle);
    _garage = [..._garage, vehicle];
    _activeVehicleId = vehicle.id;
    notifyListeners();
  }

  Future<void> removeVehicle(String vehicleId) async {
    await _repository.removeVehicle(vehicleId);
    _garage = _garage.where((v) => v.id != vehicleId).toList();
    if (_activeVehicleId == vehicleId) {
      _activeVehicleId = _garage.isEmpty ? null : _garage.first.id;
    }
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    await _repository.resetDemoData();
    await loadAll();
  }
}
