import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/feedback_entry.dart';
import '../../data/services/database_service.dart';
import '../../data/services/export_service.dart';

part 'export_event.dart';
part 'export_state.dart';

/// BLoC responsible for loading stored feedback entries and exporting
/// them to CSV after biometric authentication of the device owner.
class ExportBloc extends Bloc<ExportEvent, ExportState> {
  final DatabaseService _databaseService;
  final ExportService _exportService;

  ExportBloc(this._databaseService, this._exportService)
      : super(const ExportInitial()) {
    on<ExportEntriesRequested>(_onEntriesRequested);
    on<ExportToCsvRequested>(_onExportToCsvRequested);
  }

  List<FeedbackEntry> get _currentEntries {
    final s = state;
    if (s is ExportEntriesLoaded) return s.entries;
    if (s is ExportInProgress) return s.entries;
    if (s is ExportSuccess) return s.entries;
    if (s is ExportFailure) return s.entries;
    return const [];
  }

  Future<void> _onEntriesRequested(
    ExportEntriesRequested event,
    Emitter<ExportState> emit,
  ) async {
    emit(const ExportLoadingEntries());
    try {
      final entries = await _databaseService.getAllFeedback();
      emit(ExportEntriesLoaded(entries));
    } catch (e) {
      emit(ExportFailure(const [], 'Failed to load feedback entries: $e'));
    }
  }

  Future<void> _onExportToCsvRequested(
    ExportToCsvRequested event,
    Emitter<ExportState> emit,
  ) async {
    final entries = _currentEntries;
    emit(ExportInProgress(entries));

    final result = await _exportService.exportToCsv(entries);

    if (result.success && result.filePath != null) {
      emit(ExportSuccess(entries, result.filePath!));
    } else {
      emit(ExportFailure(entries, result.message));
    }
  }
}
