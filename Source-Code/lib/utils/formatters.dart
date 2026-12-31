import '../models/marketplace_models.dart';

String formatInr(int amount) {
  final str = amount.toString();
  if (str.length <= 3) return '₹$str';
  final lastThree = str.substring(str.length - 3);
  var rest = str.substring(0, str.length - 3);
  final buffer = StringBuffer();
  while (rest.length > 2) {
    buffer.write('${rest.substring(0, rest.length - 2)},');
    rest = rest.substring(rest.length - 2);
  }
  return '₹$rest${buffer.isEmpty ? '' : ',${buffer.toString().substring(0, buffer.length - 1)}'},$lastThree';
}

String conditionLabel(PartCondition condition) => switch (condition) {
      PartCondition.likeNew => 'Like New',
      PartCondition.good => 'Good',
      PartCondition.fair => 'Fair',
      PartCondition.refurbished => 'Refurbished',
    };

String categoryLabel(PartCategory category) => switch (category) {
      PartCategory.engine => 'Engine',
      PartCategory.brakes => 'Brakes',
      PartCategory.electrical => 'Electrical',
      PartCategory.body => 'Body',
      PartCategory.suspension => 'Suspension',
      PartCategory.wheels => 'Wheels',
      PartCategory.accessories => 'Accessories',
    };

String statusLabel(RequestStatus status) => switch (status) {
      RequestStatus.pending => 'Pending',
      RequestStatus.accepted => 'Accepted',
      RequestStatus.declined => 'Declined',
      RequestStatus.cancelled => 'Cancelled',
      RequestStatus.completed => 'Completed',
    };

/// Normalises a manufacturer part number for case-insensitive matching while
/// keeping the original string intact for display and reference.
String normalizePartNumber(String value) =>
    value.toLowerCase().replaceAll(RegExp(r'[\s\-_/]'), '');
