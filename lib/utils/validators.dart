class Validators {
  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 2 || text.length > 30) return 'Please enter your name.';
    return null;
  }

  // Accept ordinary decimals, excluding exponents and special values.
  static final _decimal = RegExp(r'^(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)$');

  static double? positiveNumber(String? value) {
    final text = value?.trim() ?? '';
    if (!_decimal.hasMatch(text)) return null;
    final number = double.tryParse(text);
    if (number == null || !number.isFinite || number <= 0) return null;
    return number;
  }

  static double? expenseAmount(String? value) {
    final number = positiveNumber(value);
    if (number == null || number > 1000000) return null;
    return number;
  }

  static String? budget(String? value) {
    if (positiveNumber(value) == null) return 'Budget must be greater than 0.';
    return null;
  }

  static String? converterAmount(String? value) {
    if (positiveNumber(value) == null) return 'Enter an amount greater than 0.';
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
    if (expenseAmount(value) == null) {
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
