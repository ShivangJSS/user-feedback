import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/export/export_bloc.dart';
import '../../blocs/feedback/feedback_bloc.dart';
import '../widgets/custom_widgets.dart';
import 'bug_description_screen.dart';
import 'export_screen.dart';

/// Screen 2: User Details Screen.
///
/// Collects details of the user submitting feedback (name, email,
/// contact). This screen is also the screen the app returns to after a
/// successful submission, ready to accept another entry.
class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Start a fresh draft, tagging it with the signed-in device owner.
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<FeedbackBloc>().add(FeedbackDraftStarted(
            deviceOwnerName: authState.displayName,
            deviceOwnerEmail: authState.email,
          ));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _onContinue() {
    if (!_formKey.currentState!.validate()) return;

    context.read<FeedbackBloc>().add(FeedbackUserDetailsChanged(
          userName: _nameController.text.trim(),
          userEmail: _emailController.text.trim(),
          userContact: _contactController.text.trim(),
        ));

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BugDescriptionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Details'),
        actions: [
          IconButton(
            tooltip: 'Export feedback',
            icon: const Icon(Icons.ios_share),
            onPressed: () {
              context
                  .read<ExportBloc>()
                  .add(const ExportEntriesRequested());
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ExportScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(const AuthSignOutRequested());
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: AnimatedScreenWrapper(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StepProgressIndicator(currentStep: 0, totalSteps: 3),
                const SizedBox(height: 24),
                Text(
                  'Tell us about yourself',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'These details help us follow up on your feedback.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _nameController,
                  label: 'Full name',
                  icon: Icons.person_outline,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _emailController,
                  label: 'Email address',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email is required';
                    if (!v.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _contactController,
                  label: 'Contact number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Contact is required' : null,
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: 'Continue',
                  icon: Icons.arrow_forward,
                  onPressed: _onContinue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
