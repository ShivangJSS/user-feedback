import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/export/export_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/custom_widgets.dart';

/// Export screen, reachable from the User Details screen's app bar.
///
/// Lists all locally stored feedback entries and allows the device owner
/// to export them as a CSV file after biometric (or device passcode)
/// authentication.
class ExportScreen extends StatelessWidget {
  const ExportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Export Feedback')),
      body: AnimatedScreenWrapper(
        child: BlocConsumer<ExportBloc, ExportState>(
          listener: (context, state) {
            if (state is ExportSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('CSV exported to:\n${state.filePath}'),
                ),
              );
            } else if (state is ExportFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            if (state is ExportInitial || state is ExportLoadingEntries) {
              return const Center(child: CircularProgressIndicator());
            }

            final entries = switch (state) {
              ExportEntriesLoaded(:final entries) => entries,
              ExportInProgress(:final entries) => entries,
              ExportSuccess(:final entries) => entries,
              ExportFailure(:final entries) => entries,
              _ => const [],
            };

            final isExporting = state is ExportInProgress;

            return Column(
              children: [
                Expanded(
                  child: entries.isEmpty
                      ? Center(
                          child: Text(
                            'No feedback entries collected yet.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(20),
                          itemCount: entries.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final entry = entries[index];
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.bugTitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      entry.bugDescription,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.person_outline,
                                            size: 14,
                                            color: AppTheme.textSecondary),
                                        const SizedBox(width: 4),
                                        Text(
                                          entry.userName,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                        ),
                                        const SizedBox(width: 16),
                                        const Icon(Icons.attachment,
                                            size: 14,
                                            color: AppTheme.textSecondary),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${entry.mediaPaths.length} file(s)',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: PrimaryButton(
                    label: 'Authenticate & export CSV',
                    icon: Icons.fingerprint,
                    isLoading: isExporting,
                    onPressed: entries.isEmpty
                        ? null
                        : () => context
                            .read<ExportBloc>()
                            .add(const ExportToCsvRequested()),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
