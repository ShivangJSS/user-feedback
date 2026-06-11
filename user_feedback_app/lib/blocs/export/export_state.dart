part of 'export_bloc.dart';

abstract class ExportState extends Equatable {
  const ExportState();

  @override
  List<Object?> get props => [];
}

class ExportInitial extends ExportState {
  const ExportInitial();
}

class ExportLoadingEntries extends ExportState {
  const ExportLoadingEntries();
}

/// Stored entries have been loaded and are ready to be displayed/exported.
class ExportEntriesLoaded extends ExportState {
  final List<FeedbackEntry> entries;

  const ExportEntriesLoaded(this.entries);

  @override
  List<Object?> get props => [entries];
}

/// Biometric authentication / CSV writing is in progress.
class ExportInProgress extends ExportState {
  final List<FeedbackEntry> entries;

  const ExportInProgress(this.entries);

  @override
  List<Object?> get props => [entries];
}

/// CSV export completed successfully.
class ExportSuccess extends ExportState {
  final List<FeedbackEntry> entries;
  final String filePath;

  const ExportSuccess(this.entries, this.filePath);

  @override
  List<Object?> get props => [entries, filePath];
}

/// CSV export failed (including failed/cancelled biometric auth).
class ExportFailure extends ExportState {
  final List<FeedbackEntry> entries;
  final String message;

  const ExportFailure(this.entries, this.message);

  @override
  List<Object?> get props => [entries, message];
}
