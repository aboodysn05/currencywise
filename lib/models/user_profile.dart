class UserProfile {
  const UserProfile({
    required this.name,
    required this.homeCurrency,
    required this.monthlyBudget,
  });

  final String name;
  final String homeCurrency;
  final double monthlyBudget;
}
