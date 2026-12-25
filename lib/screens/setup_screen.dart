import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _formKey = GlobalKey<FormState>(); //A form key identifies the Form and lets the code call validate() on it.
  final _name = TextEditingController(); //Stores the entered name.
  final _budget = TextEditingController(); //Stores the entered monthly budget.
  bool _saving = false; //Tracks whether saving is currently in progress.

  //It disposes both text controllers to prevent resource leaks. super.dispose() performs cleanup for the parent state class.

  @override
  void dispose() {
    _name.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final budget = Validators.positiveNumber(_budget.text);
    if (budget == null) return;
    setState(() => _saving = true);
    final profile = UserProfile(
      name: _name.text.trim(),
      homeCurrency: 'JOD',
      monthlyBudget: budget,
    );
    final saved = await widget.appState.completeSetup(profile);
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile saved')));
    Navigator.pushReplacementNamed(context, '/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.sectionGap),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.formMaxWidth,
              ),
              child: _buildForm(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Welcome to CurrencyWise', style: AppTextStyles.title),
          const SizedBox(height: AppSizes.space),
          const Text(
            'You can change your name, budget and home currency later in Budget Settings.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSizes.sectionGap),
          TextFormField(
            controller: _name,
            enabled: !_saving, //disables the field while saving.
            decoration: const InputDecoration(labelText: 'Name'),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: Validators.name,
          ),
          const SizedBox(height: AppSizes.padding),
          TextFormField(
            controller: _budget,
            enabled: !_saving,
            decoration: const InputDecoration(
              labelText: 'Monthly budget (JOD)',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validators.budget,
            onFieldSubmitted: (_) => _save(),
          ),
          const SizedBox(height: AppSizes.sectionGap),
          FilledButton(
            onPressed: _saving ? null : _save, //onPressed is null while saving, which disables the button, otherwise it calls the _save method.
            child: Text(_saving ? 'Saving…' : 'Get Started'), //The button text changes based on whether saving is in progress.
          ),
        ],
      ),
    );
  }
}
