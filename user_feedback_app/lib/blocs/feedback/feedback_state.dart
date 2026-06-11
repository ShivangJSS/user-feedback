part of 'feedback_bloc.dart';

/// Immutable snapshot of the feedback entry currently being filled out by
/// the user across the User Details, Bug Description and Media Collection
/// screens.
class FeedbackDraft extends Equatable {
  final String deviceOwnerName;
  final String deviceOwnerEmail;
  final String userName;
  final String userEmail;
  final String userContact;
  final String bugTitle;
  final String bugDescription;
  final List<String> mediaPaths;

  const FeedbackDraft({
    this.deviceOwnerName = '',
    this.deviceOwnerEmail = '',
    this.userName = '',
    this.userEmail = '',
    this.userContact = '',
    this.bugTitle = '',
    this.bugDescription = '',
    this.mediaPaths = const [],
  });

  FeedbackDraft copyWith({
    String? deviceOwnerName,
    String? deviceOwnerEmail,
    String? userName,
    String? userEmail,
    String? userContact,
    String? bugTitle,
    String? bugDescription,
    List<String>? mediaPaths,
  }) {
    return FeedbackDraft(
      deviceOwnerName: deviceOwnerName ?? this.deviceOwnerName,
      deviceOwnerEmail: deviceOwnerEmail ?? this.deviceOwnerEmail,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userContact: userContact ?? this.userContact,
      bugTitle: bugTitle ?? this.bugTitle,
      bugDescription: bugDescription ?? this.bugDescription,
      mediaPaths: mediaPaths ?? this.mediaPaths,
    );
  }

  bool get hasUserDetails =>
      userName.isNotEmpty && userEmail.isNotEmpty && userContact.isNotEmpty;

  bool get hasBugDetails => bugTitle.isNotEmpty && bugDescription.isNotEmpty;

  @override
  List<Object?> get props => [
        deviceOwnerName,
        deviceOwnerEmail,
        userName,
        userEmail,
        userContact,
        bugTitle,
        bugDescription,
        mediaPaths,
      ];
}

abstract class FeedbackState extends Equatable {
  const FeedbackState();

  @override
  List<Object?> get props => [];
}

/// The user is actively filling out the multi-step feedback form.
class FeedbackInProgress extends FeedbackState {
  final FeedbackDraft draft;

  const FeedbackInProgress(this.draft);

  @override
  List<Object?> get props => [draft];
}

/// The draft is being persisted to the database.
class FeedbackSubmitting extends FeedbackState {
  final FeedbackDraft draft;

  const FeedbackSubmitting(this.draft);

  @override
  List<Object?> get props => [draft];
}

/// The draft was successfully saved.
class FeedbackSubmissionSuccess extends FeedbackState {
  const FeedbackSubmissionSuccess();
}

/// Saving the draft failed.
class FeedbackSubmissionFailure extends FeedbackState {
  final FeedbackDraft draft;
  final String message;

  const FeedbackSubmissionFailure(this.draft, this.message);

  @override
  List<Object?> get props => [draft, message];
}
