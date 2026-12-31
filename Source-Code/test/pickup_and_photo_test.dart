import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/marketplace_models.dart';
import 'package:rainwater_calculator/providers/marketplace_controller.dart';
import 'package:rainwater_calculator/services/local_demo_repository.dart';
import 'package:rainwater_calculator/services/photo_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Blocks duplicate pickup requests and unavailable listings', () async {
    final repo = LocalDemoRepository();
    final controller = MarketplaceController(repo);
    await controller.loadAll();

    final available = controller.allListings.firstWhere((l) => l.id == 'lst-3');
    final firstErr = await controller.sendPickupRequest(
      listing: available,
      offeredPriceInr: available.priceInr,
      preferredWindow: 'Saturday, 10:00 AM',
      note: 'First request',
    );
    expect(firstErr, isNull);

    // Duplicate active request is blocked
    final dupErr = await controller.sendPickupRequest(
      listing: available,
      offeredPriceInr: available.priceInr,
      preferredWindow: 'Sunday, 10:00 AM',
      note: 'Duplicate request',
    );
    expect(dupErr, isNotNull);

    // Sold listing is blocked
    final soldListing = PartListing(
      id: 'lst-sold',
      title: 'Sold Brake Kit',
      description: 'Already sold',
      vehicleType: VehicleType.car,
      category: PartCategory.brakes,
      condition: PartCondition.good,
      priceInr: 1500,
      availability: ListingAvailability.sold,
      compatibleModels: const ['Hyundai i20'],
      approxArea: 'Demo Zone',
      approxDistanceKm: 1.0,
      sellerAlias: 'Demo Seller',
      sellerRating: 4.5,
      isMine: false,
      isDemoData: true,
      createdAt: DateTime(2026, 12, 31),
    );
    final soldErr = await controller.sendPickupRequest(
      listing: soldListing,
      offeredPriceInr: 1500,
      preferredWindow: 'Today',
      note: '',
    );
    expect(soldErr, contains('sold'));
  });

  test('LocalDemoRepository persists new listings across instances', () async {
    final repo1 = LocalDemoRepository();
    final listing = PartListing(
      id: 'lst-persist-1',
      title: 'Persisted Mirror',
      description: 'Check persistence',
      vehicleType: VehicleType.car,
      category: PartCategory.body,
      condition: PartCondition.likeNew,
      priceInr: 2200,
      compatibleModels: const ['Hyundai i20'],
      approxArea: 'Demo Zone',
      approxDistanceKm: 1.5,
      sellerAlias: 'Demo Seller',
      sellerRating: 4.9,
      isMine: true,
      isDemoData: true,
      createdAt: DateTime(2026, 12, 31),
    );
    await repo1.createListing(listing);

    final repo2 = LocalDemoRepository();
    final loaded = await repo2.fetchListings();
    expect(loaded.any((l) => l.id == 'lst-persist-1'), isTrue);
  });

  test('PhotoService handles denied permissions gracefully and deletes photos', () async {
    final service = LocalDemoPhotoService();
    final denied = await service.pickAndPreparePhoto(
      source: PhotoSource.camera,
      listingId: 'lst-1',
      simulatePermissionDenied: true,
    );
    expect(denied.isSuccess, isFalse);
    expect(denied.errorCode, PhotoErrorCode.permissionDenied);

    final ok = await service.pickAndPreparePhoto(
      source: PhotoSource.gallery,
      listingId: 'lst-1',
    );
    expect(ok.isSuccess, isTrue);
    expect(ok.photo!.locationMetadataStripped, isTrue);
    expect(await service.deletePhoto(ok.photo!.storagePath), isTrue);
  });
}
