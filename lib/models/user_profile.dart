import '../utils/json_values.dart';

class UserProfile {
  const UserProfile({
    required this.name,
    required this.homeCurrency,
    required this.monthlyBudget,
  });

  final String name;
  final String homeCurrency;
  final double monthlyBudget;

  //This map can be saved using shared_preferences or sent to a server.

  Map<String, dynamic> toJson() => {
    'name': name,
    'homeCurrency': homeCurrency,
    'monthlyBudget': monthlyBudget,
  };

  //This factory constructor creates a UserProfile object from a JSON map, validating each field.

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: jsonText(json, 'name'),
      homeCurrency: jsonText(json, 'homeCurrency'),
      monthlyBudget: jsonNumber(json, 'monthlyBudget'),
    );
  }
}
