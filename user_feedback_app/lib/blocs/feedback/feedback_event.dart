part of 'feedback_bloc.dart';

abstract class FeedbackEvent extends Equatable {
  const FeedbackEvent();

  @override
  List<Object?> get props => [];
}

/// Resets the in-progress draft, ready for a new feedback entry.
/// Dispatched when the User Details screen is (re)entered.
class FeedbackDraftStarted extends FeedbackEvent {
  final String deviceOwnerName;
  final String deviceOwnerEmail;

  const FeedbackDraftStarted({
    required this.deviceOwnerName,
    required this.deviceOwnerEmail,
  });

  @override
  List<Object?> get props => [deviceOwnerName, deviceOwnerEmail];
}

/// Saves the data captured on the User Details screen into the draft.
class FeedbackUserDetailsChanged extends FeedbackEvent {
  final String userName;
  final String userEmail;
  final String userContact;

  const FeedbackUserDetailsChanged({
    required this.userName,
    required this.userEmail,
    required this.userContact,
  });

  @override
  List<Object?> get props => [userName, userEmail, userContact];
}

/// Saves the data captured on the Bug Description screen into the draft.
class FeedbackBugDetailsChanged extends FeedbackEvent {
  final String bugTitle;
  final String bugDescription;

  const FeedbackBugDetailsChanged({
    required this.bugTitle,
    required this.bugDescription,
  });

  @override
  List<Object?> get props => [bugTitle, bugDescription];
}

/// Adds a media file path (image/video) to the draft.
class FeedbackMediaAdded extends FeedbackEvent {
  final String path;

  const FeedbackMediaAdded(this.path);

  @override
  List<Object?> get props => [path];
}

/// Removes a media file path from the draft.
class FeedbackMediaRemoved extends FeedbackEvent {
  final String path;

  const FeedbackMediaRemoved(this.path);

  @override
  List<Object?> get props => [path];
}

/// Persists the completed draft to the local database.
class FeedbackSubmitted extends FeedbackEvent {
  const FeedbackSubmitted();
}
