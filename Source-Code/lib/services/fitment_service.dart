// Explicit vehicle compatibility evaluation service for SpareSwap.
//
// Evaluates compatibility strictly against explicit fitment records
// (make, model, year range, and optional variant). Never claims a part is
// guaranteed to fit from a similar name or incomplete vehicle details.

import '../models/marketplace_models.dart';

enum FitmentSource { reliableCatalog, sellerDeclared }

enum CompatibilityStatus {
  confirmedBySource,
  declaredBySeller,
  unknown,
  incompatible,
}

class ExplicitFitmentRecord {
  const ExplicitFitmentRecord({
    required this.listingId,
    required this.vehicleType,
    required this.make,
    required this.model,
    required this.yearFrom,
    required this.yearTo,
    this.variants = const [],
    required this.source,
  });

  final String listingId;
  final VehicleType vehicleType;
  final String make;
  final String model;
  final int yearFrom;
  final int yearTo;

  /// Empty means no variant restriction recorded; non-empty requires exact variant match.
  final List<String> variants;
  final FitmentSource source;
}

class CompatibilityResult {
  const CompatibilityResult({
    required this.status,
    required this.label,
    required this.explanation,
  });

  final CompatibilityStatus status;
  final String label;
  final String explanation;
}

class FitmentService {
  /// Evaluates [vehicle] against explicit [records] for a listing.
  static CompatibilityResult evaluate({
    required VehicleProfile? vehicle,
    required List<ExplicitFitmentRecord> records,
  }) {
    if (vehicle == null) {
      return const CompatibilityResult(
        status: CompatibilityStatus.unknown,
        label: 'Fitment Unknown',
        explanation: 'Select a vehicle in Garage to check explicit compatibility.',
      );
    }

    if (records.isEmpty) {
      return const CompatibilityResult(
        status: CompatibilityStatus.unknown,
        label: 'Fitment Unknown',
        explanation: 'No explicit fitment records are available for this part.',
      );
    }

    // Incomplete vehicle year means we cannot confirm year-range compatibility.
    if (vehicle.year <= 0) {
      return const CompatibilityResult(
        status: CompatibilityStatus.unknown,
        label: 'Fitment Unknown (Year Unspecified)',
        explanation:
            'Your vehicle year is unspecified. Add the model year in Garage before relying on fitment.',
      );
    }

    final vMake = vehicle.make.trim().toLowerCase();
    final vModel = vehicle.model.trim().toLowerCase();
    final vVariant = vehicle.variant.trim().toLowerCase();

    CompatibilityResult? sellerMatch;

    for (final r in records) {
      if (r.vehicleType != vehicle.type) continue;
      if (r.make.trim().toLowerCase() != vMake) continue;
      if (r.model.trim().toLowerCase() != vModel) continue;
      if (vehicle.year < r.yearFrom || vehicle.year > r.yearTo) continue;

      if (r.variants.isNotEmpty) {
        if (vVariant.isEmpty) {
          return const CompatibilityResult(
            status: CompatibilityStatus.unknown,
            label: 'Fitment Unknown (Variant Unspecified)',
            explanation:
                'This part specifies exact trim/variant fitment. Add your vehicle variant to confirm.',
          );
        }
        final variantMatches =
            r.variants.any((v) => v.trim().toLowerCase() == vVariant);
        if (!variantMatches) continue;
      }

      if (r.source == FitmentSource.reliableCatalog) {
        return CompatibilityResult(
          status: CompatibilityStatus.confirmedBySource,
          label: 'Confirmed Fit (Catalog)',
          explanation:
              'Matched explicit catalog fitment for ${r.make} ${r.model} (${r.yearFrom}–${r.yearTo}).',
        );
      }

      sellerMatch ??= CompatibilityResult(
        status: CompatibilityStatus.declaredBySeller,
        label: 'Seller-Declared Fit',
        explanation:
            'Seller declared fitment for ${r.make} ${r.model} (${r.yearFrom}–${r.yearTo}). Not independently verified.',
      );
    }

    if (sellerMatch != null) return sellerMatch;

    return CompatibilityResult(
      status: CompatibilityStatus.incompatible,
      label: 'Not Listed as Compatible',
      explanation:
          'No fitment record matches ${vehicle.year} ${vehicle.make} ${vehicle.model}.',
    );
  }
}
