import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../widgets/currency_fields.dart';
import '../widgets/delete_button.dart';
import '../widgets/drawer_scaffold.dart';
import '../widgets/labeled_field.dart';
import '../widgets/screen_content.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.appState});
  final AppState appState;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _budgetController;
  late String _homeCurrency;

  @override
  void initState() {
    super.initState();
    final profile = widget.appState.userProfile;
    _nameController = TextEditingController(text: profile.name);
    _budgetController = TextEditingController(
      text: profile.monthlyBudget.toString(),
    );
    _homeCurrency = profile.homeCurrency;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.appState.rates == null) widget.appState.loadRates();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final budget = Validators.positiveNumber(_budgetController.text);
    if (budget == null) return;
    try {
      widget.appState.updateProfile(
        UserProfile(
          name: _nameController.text.trim(),
          homeCurrency: _homeCurrency,
          monthlyBudget: budget,
        ),
      );
      final messenger = ScaffoldMessenger.of(context);
      // Old deletion Undo actions must not restore amounts in the old currency.
      messenger.clearSnackBars();
      messenger.showSnackBar(const SnackBar(content: Text('Settings saved')));
      Navigator.pushReplacementNamed(context, '/');
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _clearExpenses() {
    widget.appState.clearExpenses();
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      const SnackBar(content: Text('All expenses cleared')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DrawerScaffold(
      appState: widget.appState,
      title: 'Budget Settings',
      bodyBuilder: (context) => ScreenForm(
        formKey: _formKey,
        children: [
          const Text('Make it your own.', style: AppTextStyles.title),
          const SizedBox(height: AppSizes.space),
          Text(
            'Your budget, your home currency.',
            style: AppTextStyles.body.copyWith(color: AppColors.secondaryText),
          ),
          const SizedBox(height: AppSizes.padding),
          _buildProfileCard(),
          const SizedBox(height: AppSizes.padding),
          SaveButton(label: 'Save settings', onPressed: _save),
          const SizedBox(height: AppSizes.padding),
          _buildClearCard(),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return SectionCard(
      children: [
        LabeledField(
          label: 'Name',
          child: TextFormField(
            key: const ValueKey('Name'),
            controller: _nameController,
            decoration: const InputDecoration(),
            validator: Validators.name,
          ),
        ),
        const SizedBox(height: AppSizes.sectionGap),
        _buildHomeCurrency(),
        const SizedBox(height: AppSizes.sectionGap),
        AmountField(
          label: 'Monthly budget',
          controller: _budgetController,
          validator: Validators.budget,
        ),
        const SizedBox(height: AppSizes.space),
        const Text(
          'Your budget resets at the start of each month.',
          style: AppTextStyles.label,
        ),
      ],
    );
  }

  Widget _buildHomeCurrency() {
    final state = widget.appState;
    final loading = state.ratesStatus == RatesStatus.loading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CurrencyField(
          label: 'Home currency',
          value: _homeCurrency,
          codes: state.currenciesIncluding([_homeCurrency]),
          helperText: state.canChangeHomeCurrency
              ? null
              : 'Connect to the internet to change the home currency',
          onChanged: state.canChangeHomeCurrency
              ? (code) => setState(() => _homeCurrency = code)
              : null,
        ),
        if (_homeCurrency != state.userProfile.homeCurrency) ...[
          const SizedBox(height: AppSizes.space),
          const Text(
            'Existing expenses will be recalculated with the latest rates.',
            style: AppTextStyles.label,
          ),
        ],
        if (!state.canChangeHomeCurrency)
          TextButton(
            onPressed: loading ? null : state.loadRates,
            child: Text(loading ? 'Loading exchange rates...' : 'Retry'),
          ),
      ],
    );
  }

  Widget _buildClearCard() {
    return SectionCard(
      children: [
        const Text('Start fresh', style: AppTextStyles.value),
        const SizedBox(height: AppSizes.space),
        Text(
          'Permanently remove your expense history. Your budget settings will stay.',
          style: AppTextStyles.body.copyWith(color: AppColors.secondaryText),
        ),
        const SizedBox(height: AppSizes.padding),
        DeleteButton(
          label: 'Clear all expenses',
          question: 'Clear all expenses?',
          warning: 'This cannot be undone.',
          confirmLabel: 'Clear',
          onConfirmed: _clearExpenses,
        ),
      ],
    );
  }
}
