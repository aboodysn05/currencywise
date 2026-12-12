import 'package:material_ui/material_ui.dart';

import '../widgets/design_icon.dart';

import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/navigation.dart';
import '../widgets/app_drawer.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.appState});
  final AppState appState;

  Widget _step(String number, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: AppSizes.stepCircle,
          height: AppSizes.stepCircle,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: AppTextStyles.value.copyWith(color: AppColors.primary),
          ),
        ),
        const SizedBox(width: AppSizes.iconGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(description, style: AppTextStyles.label),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            leading: Builder(
              builder: (context) => IconButton(
                tooltip: 'Open navigation menu',
                icon: const DesignIcon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
            title: const Text('About'),
          ),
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
                      Center(
                        child: Container(
                          width: AppSizes.brandIcon,
                          height: AppSizes.brandIcon,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(
                              AppSizes.sectionGap,
                            ),
                          ),
                          child: const ExcludeSemantics(
                            child: DesignIcon(
                              Icons.account_balance_wallet_outlined,
                              size: AppSizes.categoryIconBox,
                              color: AppColors.surface,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.padding),
                      Text(
                        'CurrencyWise',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.title.copyWith(
                          fontSize: AppSizes.brandFont,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.space),
                      Text(
                        'Student life. Every currency.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: AppSizes.cardPadding),
                      Text(
                        'A simpler way for university students in Jordan to track spending abroad and stay on budget at home.',
                        style: AppTextStyles.value.copyWith(
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      const SizedBox(height: AppSizes.cardPadding),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSizes.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'How to use',
                                style: AppTextStyles.value,
                              ),
                              const SizedBox(height: AppSizes.cardPadding),
                              _step(
                                '1',
                                'Set your monthly budget',
                                'Choose your home currency and limit.',
                              ),
                              const SizedBox(height: AppSizes.cardPadding),
                              _step(
                                '2',
                                'Log it in any currency',
                                'Add an expense. We convert it to ${appState.userProfile.homeCurrency}.',
                              ),
                              const SizedBox(height: AppSizes.cardPadding),
                              _step(
                                '3',
                                'Keep your budget in sight',
                                'Check your progress and categories.',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.sectionGap),
                      const Text(
                        "Not financial advice. Rates are indicative and may differ from your bank's rate.",
                        style: AppTextStyles.label,
                      ),
                      const SizedBox(height: AppSizes.padding),
                      Text(
                        'Exchange rates by exchangerate-api.com',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.primary,
                        ),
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
