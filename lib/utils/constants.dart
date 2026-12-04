import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF0B6E6E);
  static const primaryContainer = Color(0xFFD5F0EE);
  static const accent = Color(0xFFF5A623);
  static const background = Color(0xFFF6F8F8);
  static const surface = Colors.white;
  static const budgetTrack = Color(0xFF3D9090);
  static const categoryTrack = Color(0xFFEAF0F0);
  static const nearLimitText = Color(0xFFFFE0A8);
  static const onTrackText = Color(0xFFD0F0D0);
  static const overBudgetText = Color(0xFFFFDDE0);
  static const text = Color(0xFF1B1F23);
  static const secondaryText = Color(0xFF5F6B73);
  static const onTrack = Color(0xFF2E7D32);
  static const nearLimit = Color(0xFFF57C00);
  static const overBudget = Color(0xFFC62828);
}

class AppSizes {
  static const smallGap = 4.0;
  static const space = 8.0;
  static const iconGap = 12.0;
  static const compactRadius = 12.0;
  static const categoryIconBox = 40.0;
  static const categoryIcon = 20.0;
  static const appBarHeight = 64.0;
  static const titleFont = 22.0;
  static const amountFont = 32.0;
  static const bodyFont = 14.0;
  static const labelFont = 12.0;
  static const valueFont = 16.0;
  static const flatElevation = 0.0;
  static const fabElevation = 3.0;
  static const fabRadius = 18.0;
  static const padding = 16.0;
  static const sectionGap = 24.0;
  static const radius = 16.0;
  static const touchTarget = 48.0;
  static const avatarRadius = 24.0;
  static const spinner = 20.0;
  static const spinnerStroke = 2.0;
  static const progressHeight = 8.0;
  static const categoryBarHeight = 4.0;
  static const expenseListMaxWidth = 700.0;
  static const detailsMaxWidth = 500.0;
  static const formMaxWidth = 560.0;
  static const wideBreakpoint = 700.0;
  static const maxContentWidth = 1100.0;
}

const progressDuration = Duration(milliseconds: 800);
const ratesTimeout = Duration(seconds: 10);
const currencyCodes = ['JOD', 'USD', 'EUR', 'GBP', 'TRY', 'SAR', 'AED'];

// Shared text styles keep widget code short and the design consistent.
class AppTextStyles {
  static const title = TextStyle(
    fontSize: AppSizes.titleFont,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );
  static const body = TextStyle(
    fontSize: AppSizes.bodyFont,
    height: 24 / 14,
    color: AppColors.text,
  );
  static const label = TextStyle(
    fontSize: AppSizes.labelFont,
    height: 16 / 12,
    color: AppColors.secondaryText,
  );
  static const value = TextStyle(
    fontSize: AppSizes.valueFont,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );
  static const budgetAmount = TextStyle(
    fontSize: AppSizes.amountFont,
    height: 40 / 32,
    fontWeight: FontWeight.w600,
    color: AppColors.surface,
  );
}

const monthNames = [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAY',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OCT',
  'NOV',
  'DEC',
];

const expenseCategories = [
  'Food',
  'Shopping',
  'Transport',
  'Education',
  'Entertainment',
  'Bills',
  'Travel',
  'Other',
];

const categoryIcons = <String, IconData>{
  'Food': Icons.restaurant_outlined,
  'Shopping': Icons.shopping_bag_outlined,
  'Transport': Icons.directions_bus_outlined,
  'Education': Icons.school_outlined,
  'Entertainment': Icons.movie_outlined,
  'Bills': Icons.receipt_long_outlined,
  'Travel': Icons.flight_outlined,
  'Other': Icons.category_outlined,
};

const appVersion = '1.0';
const drawerRoutes = {
  'Dashboard': '/',
  'Expense List': '/expenses',
  'Currency Converter': '/converter',
  'Budget Settings': '/settings',
  'About': '/about',
};

const seedSampleData = true;
