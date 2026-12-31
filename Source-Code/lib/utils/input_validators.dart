// Reusable validation and error-recovery helpers for SpareSwap forms and flows.

class InputValidators {
  static final RegExp _partNumberAllowed = RegExp(r'^[A-Za-z0-9\s\-_/]+$');

  /// Validates a seller price input string (INR). Returns an error message or `null`.
  static String? validatePriceInr(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter a price in INR.';
    final value = int.tryParse(trimmed);
    if (value == null || value <= 0) {
      return 'Enter a valid whole-number price greater than ₹0.';
    }
    if (value > 1000000) {
      return 'Price seems unusually high. Please double-check the amount.';
    }
    return null;
  }

  /// Validates an optional manufacturer part number. Returns an error message or `null`.
  static String? validatePartNumber(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null; // Optional field
    if (trimmed.length < 3 || trimmed.length > 32) {
      return 'Part number should be between 3 and 32 characters.';
    }
    if (!_partNumberAllowed.hasMatch(trimmed)) {
      return 'Use only letters, numbers, spaces, hyphens (-), underscores (_), or slashes (/).';
    }
    return null;
  }

  /// Converts storage/network exceptions into clear, recoverable user messages.
  static String friendlyErrorMessage(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('socket') || text.contains('network') || text.contains('timeout')) {
      return 'Network unavailable. Your input is preserved — check your connection and try again.';
    }
    if (text.contains('storage') || text.contains('sharedpreferences') || text.contains('sqlite')) {
      return 'Could not save locally right now. Your form input is still here — please retry.';
    }
    return 'Operation could not be completed. Your input is preserved — please review and retry.';
  }
}
