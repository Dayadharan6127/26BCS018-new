import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/marketplace_models.dart';
import 'package:rainwater_calculator/utils/listing_indexer.dart';

void main() {
  final sample = List.generate(
    5,
    (i) => PartListing(
      id: 'lst-$i',
      title: i == 0 ? 'OEM Front Brake Disc' : 'Spare Part $i',
      description: 'Demo item',
      vehicleType: VehicleType.car,
      category: PartCategory.brakes,
      condition: PartCondition.good,
      priceInr: 1000 + i * 500,
      partNumber: i == 0 ? 'HY-51712-C8000' : 'SP-00$i',
      compatibleModels: const ['Hyundai i20'],
      approxArea: 'Indiranagar Zone',
      approxDistanceKm: 2.0,
      sellerAlias: 'Demo Seller',
      sellerRating: 4.8,
      isMine: false,
      isDemoData: true,
      createdAt: DateTime(2026, 12, 31),
    ),
  );

  test('ListingSearchIndex finds normalised part numbers and paginate slices cleanly', () {
    final index = ListingSearchIndex(sample);
    final hits = index.search('hy51712c8000');
    expect(hits.length, 1);
    expect(hits.first.id, 'lst-0');

    final page1 = ListingSearchIndex.paginate(sample, page: 0, pageSize: 2);
    expect(page1.items.length, 2);
    expect(page1.hasMore, isTrue);

    final page3 = ListingSearchIndex.paginate(sample, page: 2, pageSize: 2);
    expect(page3.items.length, 1);
    expect(page3.hasMore, isFalse);
  });

  test('freshnessLabel distinguishes offline cached data', () {
    final label = ListingSearchIndex.freshnessLabel(
      cachedAt: DateTime.now(),
      isOffline: true,
    );
    expect(label.toLowerCase(), contains('cached offline'));
  });
}
