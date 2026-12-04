class Validators {
  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 2 || text.length > 30) return 'Please enter your name.';
    return null;
  }

  static bool _isPositiveNumber(String? value) {
    final text = value?.trim() ?? '';
    final number = double.tryParse(text);
    return RegExp(r'^(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)$').hasMatch(text) &&
        number != null &&
        number.isFinite &&
        number > 0;
  }

  static String? budget(String? value) {
    if (!_isPositiveNumber(value)) return 'Budget must be greater than 0.';
    return null;
  }

  static String? converterAmount(String? value) {
    if (!_isPositiveNumber(value)) return 'Enter an amount greater than 0.';
    return null;
  }

  static String? title(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 2 || text.length > 40) {
      return 'Please enter a title (2-40 characters).';
    }
    return null;
  }

  static String? amount(String? value) {
    final text = value?.trim() ?? '';
    final number = double.tryParse(text);
    // Accept ordinary decimal amounts, not exponents or special values.
    final decimal = RegExp(r'^(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)$');
    if (!decimal.hasMatch(text) ||
        number == null ||
        !number.isFinite ||
        number <= 0 ||
        number > 1000000) {
      return 'Enter a valid amount greater than 0.';
    }
    return null;
  }

  static String? currency(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please select a currency.';
    }
    return null;
  }

  static String? category(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please choose a category.';
    }
    return null;
  }

  static String? date(DateTime? value) {
    if (value == null) return 'Date cannot be in the future.';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(value.year, value.month, value.day);
    if (day.isAfter(today)) return 'Date cannot be in the future.';
    return null;
  }
}
