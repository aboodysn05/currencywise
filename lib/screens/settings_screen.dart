import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/navigation.dart';
import '../utils/validators.dart';
import '../widgets/app_drawer.dart';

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
    try {
      widget.appState.updateProfile(
        UserProfile(
          name: _nameController.text.trim(),
          homeCurrency: _homeCurrency,
          monthlyBudget: double.parse(_budgetController.text.trim()),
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

  Future<void> _clearExpenses() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all expenses?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.overBudget),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    widget.appState.clearExpenses();
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      const SnackBar(content: Text('All expenses cleared')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, child) {
        final state = widget.appState;
        final codes = state.currencies;
        if (!codes.contains(_homeCurrency)) codes.add(_homeCurrency);
        return Scaffold(
          appBar: AppBar(title: const Text('Budget Settings')),
          drawer: AppDrawer(
            profile: state.userProfile,
            currentItem: 'Budget Settings',
            onAddExpense: () => openAddExpense(context, state),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.sectionGap),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.detailsMaxWidth,
                  ),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'Name'),
                          validator: Validators.name,
                        ),
                        const SizedBox(height: AppSizes.sectionGap),
                        DropdownButtonFormField<String>(
                          initialValue: _homeCurrency,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Home currency',
                            helperMaxLines: 3,
                            helperText: state.canChangeHomeCurrency ? null : 'Connect to the internet to change the home currency',
                          ),
                          items: [
                            for (final code in codes)
                              DropdownMenuItem(value: code, child: Text(code)),
                          ],
                          validator: Validators.currency,
                          onChanged: !state.canChangeHomeCurrency
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() => _homeCurrency = value);
                                  }
                                },
                        ),
                        if (_homeCurrency !=
                            state.userProfile.homeCurrency) ...[
                          const SizedBox(height: AppSizes.space),
                          const Text(
                            'Existing expenses will be recalculated with the latest rates.',
                            style: AppTextStyles.label,
                          ),
                        ],
                        if (!state.canChangeHomeCurrency)
                          TextButton(
                            onPressed: state.ratesStatus == RatesStatus.loading
                                ? null
                                : state.loadRates,
                            child: Text(
                              state.ratesStatus == RatesStatus.loading
                                  ? 'Loading exchange rates...'
                                  : 'Retry',
                            ),
                          ),
                        const SizedBox(height: AppSizes.sectionGap),
                        TextFormField(
                          controller: _budgetController,
                          decoration: const InputDecoration(
                            labelText: 'Monthly budget',
                            errorMaxLines: 2,
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: Validators.budget,
                        ),
                        const SizedBox(height: AppSizes.sectionGap),
                        FilledButton(
                          onPressed: _save,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(
                              AppSizes.touchTarget,
                            ),
                          ),
                          child: const Text('Save'),
                        ),
                        const SizedBox(height: AppSizes.sectionGap),
                        OutlinedButton(
                          onPressed: _clearExpenses,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.overBudget,
                            side: const BorderSide(color: AppColors.overBudget),
                            minimumSize: const Size.fromHeight(
                              AppSizes.touchTarget,
                            ),
                          ),
                          child: const Text('Clear all expenses'),
                        ),
                      ],
                    ),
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
