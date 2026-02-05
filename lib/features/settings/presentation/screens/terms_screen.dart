import 'package:flutter/material.dart';
import '../../../../core/constants/strings.dart';

/// Terms and Conditions screen
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.termsTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Text(
          AppStrings.termsContent,
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
        ),
      ),
    );
  }
}
