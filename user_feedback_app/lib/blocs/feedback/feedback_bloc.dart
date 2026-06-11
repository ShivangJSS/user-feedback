import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/feedback_entry.dart';
import '../../data/services/database_service.dart';
import '../../data/services/device_info_service.dart';

part 'feedback_event.dart';
part 'feedback_state.dart';

/// BLoC managing the multi-step feedback collection flow:
/// User Details -> Bug Description -> Media Collection -> Submit.
///
/// All three screens read from and write to this single bloc so that data
/// entered on earlier steps survives navigation between screens.
class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  final DatabaseService _databaseService;
  final DeviceInfoService _deviceInfoService;

  FeedbackBloc(this._databaseService, this._deviceInfoService)
      : super(const FeedbackInProgress(FeedbackDraft())) {
    on<FeedbackDraftStarted>(_onDraftStarted);
    on<FeedbackUserDetailsChanged>(_onUserDetailsChanged);
    on<FeedbackBugDetailsChanged>(_onBugDetailsChanged);
    on<FeedbackMediaAdded>(_onMediaAdded);
    on<FeedbackMediaRemoved>(_onMediaRemoved);
    on<FeedbackSubmitted>(_onSubmitted);
  }

  FeedbackDraft get _currentDraft {
    final s = state;
    if (s is FeedbackInProgress) return s.draft;
    if (s is FeedbackSubmitting) return s.draft;
    if (s is FeedbackSubmissionFailure) return s.draft;
    return const FeedbackDraft();
  }

  void _onDraftStarted(
    FeedbackDraftStarted event,
    Emitter<FeedbackState> emit,
  ) {
    emit(FeedbackInProgress(FeedbackDraft(
      deviceOwnerName: event.deviceOwnerName,
      deviceOwnerEmail: event.deviceOwnerEmail,
    )));
  }

  void _onUserDetailsChanged(
    FeedbackUserDetailsChanged event,
    Emitter<FeedbackState> emit,
  ) {
    final updated = _currentDraft.copyWith(
      userName: event.userName,
      userEmail: event.userEmail,
      userContact: event.userContact,
    );
    emit(FeedbackInProgress(updated));
  }

  void _onBugDetailsChanged(
    FeedbackBugDetailsChanged event,
    Emitter<FeedbackState> emit,
  ) {
    final updated = _currentDraft.copyWith(
      bugTitle: event.bugTitle,
      bugDescription: event.bugDescription,
    );
    emit(FeedbackInProgress(updated));
  }

  void _onMediaAdded(
    FeedbackMediaAdded event,
    Emitter<FeedbackState> emit,
  ) {
    final current = _currentDraft;
    final updatedMedia = List<String>.from(current.mediaPaths)
      ..add(event.path);
    emit(FeedbackInProgress(current.copyWith(mediaPaths: updatedMedia)));
  }

  void _onMediaRemoved(
    FeedbackMediaRemoved event,
    Emitter<FeedbackState> emit,
  ) {
    final current = _currentDraft;
    final updatedMedia = List<String>.from(current.mediaPaths)
      ..remove(event.path);
    emit(FeedbackInProgress(current.copyWith(mediaPaths: updatedMedia)));
  }

  Future<void> _onSubmitted(
    FeedbackSubmitted event,
    Emitter<FeedbackState> emit,
  ) async {
    final draft = _currentDraft;
    emit(FeedbackSubmitting(draft));

    try {
      final deviceDetails = await _deviceInfoService.getDeviceDetails();

      final entry = FeedbackEntry(
        deviceOwnerName: draft.deviceOwnerName,
        deviceOwnerEmail: draft.deviceOwnerEmail,
        userName: draft.userName,
        userEmail: draft.userEmail,
        userContact: draft.userContact,
        bugTitle: draft.bugTitle,
        bugDescription: draft.bugDescription,
        mediaPaths: draft.mediaPaths,
        deviceModel: deviceDetails.model,
        deviceOs: deviceDetails.os,
        deviceOsVersion: deviceDetails.osVersion,
        createdAt: DateTime.now(),
      );

      await _databaseService.insertFeedback(entry);
      emit(const FeedbackSubmissionSuccess());
    } catch (e) {
      emit(FeedbackSubmissionFailure(draft, 'Failed to save feedback: $e'));
    }
  }
}
