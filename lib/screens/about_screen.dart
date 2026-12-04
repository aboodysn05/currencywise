import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/navigation.dart';
import '../widgets/app_drawer.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('About')),
          drawer: AppDrawer(
            profile: appState.userProfile,
            currentItem: 'About',
            onAddExpense: () => openAddExpense(context, appState),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.sectionGap),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.detailsMaxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: CircleAvatar(
                          radius: AppSizes.avatarRadius,
                          backgroundColor: AppColors.primary,
                          child: Icon(
                            Icons.account_balance_wallet_outlined,
                            color: AppColors.surface,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.padding),
                      const Text(
                        'CurrencyWise',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.title,
                      ),
                      const SizedBox(height: AppSizes.padding),
                      const Text(
                        'Track expenses in different currencies, convert them to your home currency, and compare your spending with a monthly budget.',
                        style: AppTextStyles.body,
                      ),
                      const SizedBox(height: AppSizes.sectionGap),
                      const Text('How to use', style: AppTextStyles.value),
                      const SizedBox(height: AppSizes.space),
                      const Text(
                        '1. Set your budget in Budget Settings.',
                        style: AppTextStyles.body,
                      ),
                      const SizedBox(height: AppSizes.space),
                      const Text(
                        '2. Add expenses in any currency.',
                        style: AppTextStyles.body,
                      ),
                      const SizedBox(height: AppSizes.space),
                      const Text(
                        '3. Check the Dashboard to see if you are on track.',
                        style: AppTextStyles.body,
                      ),
                      const SizedBox(height: AppSizes.sectionGap),
                      const Text(
                        "Not financial advice. Rates are indicative and may differ from your bank's rate.",
                        style: AppTextStyles.label,
                      ),
                      const SizedBox(height: AppSizes.padding),
                      const Text(
                        'Exchange rates by exchangerate-api.com',
                        style: AppTextStyles.label,
                      ),
                      const SizedBox(height: AppSizes.space),
                      const Text(
                        'Version $appVersion',
                        style: AppTextStyles.label,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
