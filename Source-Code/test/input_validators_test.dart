import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/utils/input_validators.dart';

void main() {
  test('validatePriceInr rejects invalid prices and accepts valid INR amounts', () {
    expect(InputValidators.validatePriceInr(''), isNotNull);
    expect(InputValidators.validatePriceInr('0'), isNotNull);
    expect(InputValidators.validatePriceInr('-500'), isNotNull);
    expect(InputValidators.validatePriceInr('abc'), isNotNull);
    expect(InputValidators.validatePriceInr('2500'), isNull);
  });

  test('validatePartNumber allows optional valid part numbers and rejects bad chars', () {
    expect(InputValidators.validatePartNumber(''), isNull);
    expect(InputValidators.validatePartNumber('HY-51712/C8000'), isNull);
    expect(InputValidators.validatePartNumber('a'), isNotNull);
    expect(InputValidators.validatePartNumber('PART@#!'), isNotNull);
  });

  test('friendlyErrorMessage hides raw exceptions and mentions preserved input', () {
    final msg = InputValidators.friendlyErrorMessage(Exception('SocketException failed'));
    expect(msg.toLowerCase(), contains('preserved'));
    expect(msg.toLowerCase(), contains('network'));
  });
}
