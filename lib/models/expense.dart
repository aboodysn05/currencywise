import '../utils/json_values.dart';

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.currency,
    required this.category,
    required this.date,
    required this.rateUsed,
    required this.convertedAmount,
  });

  final String id;
  final String title;
  final double amount;
  final String currency;
  final String category;
  final DateTime date;
  final double rateUsed;
  final double convertedAmount;

  Expense withConversion({required double rate, required double converted}) {
    return Expense(
      id: id,
      title: title,
      amount: amount,
      currency: currency,
      category: category,
      date: date,
      rateUsed: rate,
      convertedAmount: converted,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'currency': currency,
    'category': category,
    'date': date.toIso8601String(),
    'rateUsed': rateUsed,
    'convertedAmount': convertedAmount,
  };

  factory Expense.fromJson(Map<String, dynamic> json) {
    final date = DateTime.tryParse(jsonText(json, 'date'));
    if (date == null) throw const FormatException('Invalid expense date.');
    return Expense(
      id: jsonText(json, 'id'),
      title: jsonText(json, 'title'),
      amount: jsonNumber(json, 'amount'),
      currency: jsonText(json, 'currency'),
      category: jsonText(json, 'category'),
      date: date,
      rateUsed: jsonNumber(json, 'rateUsed'),
      convertedAmount: jsonNumber(json, 'convertedAmount', allowZero: true),
    );
  }
}
