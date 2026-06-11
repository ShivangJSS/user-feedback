part of 'export_bloc.dart';

abstract class ExportEvent extends Equatable {
  const ExportEvent();

  @override
  List<Object?> get props => [];
}

/// Loads all stored feedback entries (e.g. when the export screen opens).
class ExportEntriesRequested extends ExportEvent {
  const ExportEntriesRequested();
}

/// Triggers biometric authentication followed by CSV export, if
/// authentication succeeds.
class ExportToCsvRequested extends ExportEvent {
  const ExportToCsvRequested();
}
