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

  //All fields are final, so an Expense object cannot be changed after creation.
  final String id;
  final String title;
  final double amount;
  final String currency;
  final String category;
  final DateTime date;
  final double rateUsed;
  final double convertedAmount;

  //This map can be saved using shared_preferences or sent to a server.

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

  //This factory constructor creates an Expense object from a JSON map, validating each field.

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
