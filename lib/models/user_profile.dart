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

  Map<String, dynamic> toJson() => {
    'name': name,
    'homeCurrency': homeCurrency,
    'monthlyBudget': monthlyBudget,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: jsonText(json, 'name'),
      homeCurrency: jsonText(json, 'homeCurrency'),
      monthlyBudget: jsonNumber(json, 'monthlyBudget'),
    );
  }
}
