import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/marketplace_models.dart';
import 'package:rainwater_calculator/services/fitment_service.dart';

void main() {
  const catalogRecord = ExplicitFitmentRecord(
    listingId: 'lst-1',
    vehicleType: VehicleType.car,
    make: 'Hyundai',
    model: 'i20',
    yearFrom: 2020,
    yearTo: 2023,
    variants: ['Sportz 1.2L'],
    source: FitmentSource.reliableCatalog,
  );

  const sellerRecord = ExplicitFitmentRecord(
    listingId: 'lst-2',
    vehicleType: VehicleType.bike,
    make: 'Royal Enfield',
    model: 'Classic 350',
    yearFrom: 2021,
    yearTo: 2024,
    source: FitmentSource.sellerDeclared,
  );

  test('Returns confirmedBySource when catalog record matches make, model, year, variant', () {
    const vehicle = VehicleProfile(
      id: 'v1',
      type: VehicleType.car,
      make: 'Hyundai',
      model: 'i20',
      year: 2021,
      variant: 'Sportz 1.2L',
    );
    final result = FitmentService.evaluate(vehicle: vehicle, records: const [catalogRecord]);
    expect(result.status, CompatibilityStatus.confirmedBySource);
  });

  test('Returns declaredBySeller when only seller-declared record matches', () {
    const vehicle = VehicleProfile(
      id: 'v2',
      type: VehicleType.bike,
      make: 'Royal Enfield',
      model: 'Classic 350',
      year: 2022,
      variant: 'Reborn',
    );
    final result = FitmentService.evaluate(vehicle: vehicle, records: const [sellerRecord]);
    expect(result.status, CompatibilityStatus.declaredBySeller);
  });

  test('Returns unknown when vehicle year or required variant is missing', () {
    const noYear = VehicleProfile(
      id: 'v3',
      type: VehicleType.car,
      make: 'Hyundai',
      model: 'i20',
      year: 0,
      variant: 'Sportz 1.2L',
    );
    expect(
      FitmentService.evaluate(vehicle: noYear, records: const [catalogRecord]).status,
      CompatibilityStatus.unknown,
    );

    const noVariant = VehicleProfile(
      id: 'v4',
      type: VehicleType.car,
      make: 'Hyundai',
      model: 'i20',
      year: 2021,
      variant: '',
    );
    expect(
      FitmentService.evaluate(vehicle: noVariant, records: const [catalogRecord]).status,
      CompatibilityStatus.unknown,
    );
  });

  test('Returns incompatible when model does not match explicit record', () {
    const other = VehicleProfile(
      id: 'v5',
      type: VehicleType.car,
      make: 'Maruti',
      model: 'Swift',
      year: 2021,
      variant: 'ZXi',
    );
    expect(
      FitmentService.evaluate(vehicle: other, records: const [catalogRecord]).status,
      CompatibilityStatus.incompatible,
    );
  });
}
