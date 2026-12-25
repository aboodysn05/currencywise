//This function takes a JSON map and a key, then returns that field as a String
String jsonText(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Invalid $key.');
  }
  return value.trim(); //Returns the string with surrounding whitespace removed.
}

//This function reads a number from the JSON map and returns it as a double
double jsonNumber(
  Map<String, dynamic> json,
  String key, {
  bool allowZero = false,
}) {
  final value = json[key];
  if (value is! num ||
      !value.isFinite ||
      value < 0 ||
      (!allowZero && value == 0)) {
    throw FormatException('Invalid $key.');
  }
  return value.toDouble();
}
