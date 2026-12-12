String formatMoney(double amount, String currency) {
  return '${amount.toStringAsFixed(2)} $currency';
}

String formatRate(String from, double rate, String to) {
  return '1 $from = ${rate.toStringAsFixed(3)} $to';
}
