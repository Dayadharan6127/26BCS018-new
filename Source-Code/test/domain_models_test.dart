import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/domain_models.dart';

void main() {
  test('FitmentRecord matches make, model, and year range', () {
    final record = FitmentRecord(
      id: 'fit-1',
      partId: 'part-1',
      vehicleMake: 'Hyundai',
      vehicleModel: 'i20',
      yearFrom: 2020,
      yearTo: 2023,
    );

    expect(record.matches('hyundai', 'I20', 2021), isTrue);
    expect(record.matches('Hyundai', 'i20', 2019), isFalse);
    expect(record.matches('Maruti', 'Swift', 2021), isFalse);
  });

  test('Domain models reject invalid fields', () {
    expect(
      () => AppUser(id: '', displayAlias: 'A', approxArea: 'Z', rating: 4.5, reviewCount: 1),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => SellerReview(
        id: 'rev-1',
        sellerId: 'u-1',
        reviewerAlias: 'R',
        rating: 6,
        comment: 'Nice',
        createdAt: DateTime(2026, 12, 31),
      ),
      throwsA(isA<ValidationException>()),
    );
  });

  test('ListingPhoto round-trips JSON cleanly', () {
    final photo = ListingPhoto(id: 'ph-1', listingId: 'lst-1', uri: 'assets/demo.png', caption: 'Front');
    final decoded = ListingPhoto.fromJson(photo.toJson());
    expect(decoded.id, 'ph-1');
    expect(decoded.listingId, 'lst-1');
    expect(decoded.caption, 'Front');
  });
}
