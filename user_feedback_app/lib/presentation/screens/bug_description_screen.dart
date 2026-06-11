import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/feedback/feedback_bloc.dart';
import '../widgets/custom_widgets.dart';
import 'media_collection_screen.dart';

/// Screen 3: Bug Description Screen.
///
/// Allows entry of a detailed description of the bug or issue
/// encountered.
class BugDescriptionScreen extends StatefulWidget {
  const BugDescriptionScreen({super.key});

  @override
  State<BugDescriptionScreen> createState() => _BugDescriptionScreenState();
}

class _BugDescriptionScreenState extends State<BugDescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final draft = _draft;
    _titleController.text = draft.bugTitle;
    _descriptionController.text = draft.bugDescription;
  }

  FeedbackDraft get _draft {
    final state = context.read<FeedbackBloc>().state;
    if (state is FeedbackInProgress) return state.draft;
    return const FeedbackDraft();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _onContinue() {
    if (!_formKey.currentState!.validate()) return;

    context.read<FeedbackBloc>().add(FeedbackBugDetailsChanged(
          bugTitle: _titleController.text.trim(),
          bugDescription: _descriptionController.text.trim(),
        ));

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MediaCollectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bug Description')),
      body: AnimatedScreenWrapper(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StepProgressIndicator(currentStep: 1, totalSteps: 3),
                const SizedBox(height: 24),
                Text(
                  'What went wrong?',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Describe the bug or issue you encountered in detail.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _titleController,
                  label: 'Bug title',
                  icon: Icons.bug_report_outlined,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Title is required' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _descriptionController,
                  label: 'Detailed description',
                  hint:
                      'Steps to reproduce, what you expected, what happened instead...',
                  icon: Icons.description_outlined,
                  maxLines: 6,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Description is required'
                      : null,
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
