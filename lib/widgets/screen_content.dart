import 'package:material_ui/material_ui.dart';

import '../utils/constants.dart';

class ScreenContent extends StatelessWidget {
  const ScreenContent({
    super.key,
    required this.child,
    this.maxWidth = AppSizes.detailsMaxWidth,
    this.padding = const EdgeInsets.all(AppSizes.sectionGap),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: padding,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: child,
          ),
        ),
      ),
    );
  }
}

class ScreenForm extends StatelessWidget {
  const ScreenForm({
    super.key,
    this.formKey,
    this.maxWidth = AppSizes.detailsMaxWidth,
    required this.children,
  });

  final GlobalKey<FormState>? formKey;
  final double maxWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ScreenContent(
      maxWidth: maxWidth,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.sectionGap,
        AppSizes.padding,
        AppSizes.sectionGap,
        AppSizes.sectionGap,
      ),
      child: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.children,
    this.padding = AppSizes.cardPadding,
    this.alignment = CrossAxisAlignment.stretch,
  });

  final List<Widget> children;
  final double padding;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(crossAxisAlignment: alignment, children: children),
      ),
    );
  }
}

class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(AppSizes.touchTarget),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
