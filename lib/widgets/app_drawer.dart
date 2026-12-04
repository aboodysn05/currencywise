import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../utils/constants.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.profile,
    required this.onAddExpense,
    this.currentItem = 'Dashboard',
  });

  final UserProfile profile;
  final VoidCallback onAddExpense;
  final String currentItem;

  String get initials {
    final words = profile.name.trim().split(RegExp(r'\s+'));
    String result = '';
    for (final word in words) {
      if (word.isNotEmpty && result.length < 2) result += word[0];
    }
    return result.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    const items = {
      'Dashboard': Icons.dashboard_outlined,
      'Add Expense': Icons.add_circle_outline,
      'Expense List': Icons.receipt_long_outlined,
      'Currency Converter': Icons.currency_exchange,
      'Budget Settings': Icons.savings_outlined,
      'About': Icons.info_outline,
    };
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.padding),
          children: [
            CircleAvatar(
              radius: AppSizes.avatarRadius,
              backgroundColor: AppColors.primaryContainer,
              foregroundColor: AppColors.primary,
              child: Text(initials),
            ),
            const SizedBox(height: AppSizes.space),
            Text(profile.name, style: Theme.of(context).textTheme.titleLarge),
            Text('Home currency: ${profile.homeCurrency}'),
            const SizedBox(height: AppSizes.sectionGap),
            for (final item in items.entries)
              ListTile(
                minTileHeight: AppSizes.touchTarget,
                selected: currentItem == item.key,
                selectedTileColor: AppColors.primaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radius),
                ),
                leading: Icon(item.value),
                title: Text(item.key),
                onTap: () {
                  Navigator.pop(context);
                  if (item.key == 'Add Expense') {
                    onAddExpense();
                  } else if (item.key == 'Expense List') {
                    if (currentItem != 'Expense List') {
                      Navigator.pushReplacementNamed(context, '/expenses');
                    }
                  } else if (item.key == 'Dashboard') {
                    if (currentItem != 'Dashboard') {
                      Navigator.pushReplacementNamed(context, '/');
                    }
                  } else {
                    showComingSoon(context);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}
