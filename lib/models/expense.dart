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
}
