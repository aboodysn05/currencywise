//This function reads a text value from a JSON map

String jsonText(Map<String, dynamic> json, String key) {
  final value = json[key]; //retrieves the value associated with the provided key
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Invalid $key.');
  }
  return value.trim(); //removes whitespace from the beginning and end
}

//This function reads and validates a numeric JSON value, ensuring it is a finite number and meets specified conditions

double jsonNumber(
  Map<String, dynamic> json,
  String key, {
  bool allowZero = false,
}) {
  final value = json[key]; //retrieves the value associated with the provided key
  if (value is! num ||
      !value.isFinite ||
      value < 0 ||
      (!allowZero && value == 0)) {
    throw FormatException('Invalid $key.');
  }
  return value.toDouble(); //converts the value to a double and returns it
}