import '../models/marketplace_models.dart';

/// Abstract backend interface for SpareSwap.
///
/// Swap [LocalDemoRepository] for a live REST/Firebase/Supabase implementation
/// to enable real-time multi-user listings, messaging, and pickup coordination.
abstract class MarketplaceRepository {
  bool get isDemoMode;

  Future<List<PartListing>> fetchListings();
  Future<List<PickupRequest>> fetchPickupRequests();
  Future<List<VehicleProfile>> fetchGarage();

  Future<PartListing> createListing(PartListing listing);
  Future<void> deleteListing(String listingId);

  Future<PickupRequest> createPickupRequest(PickupRequest request);
  Future<PickupRequest> updateRequestStatus(String requestId, RequestStatus status);

  Future<VehicleProfile> addVehicle(VehicleProfile vehicle);
  Future<void> removeVehicle(String vehicleId);

  Future<void> resetDemoData();
}
