import 'dart:convert';

/// Represents a single feedback entry collected from a user.
///
/// Maps to a single row in the local SQLite `feedback` table and to a
/// single row of the exported CSV file.
class FeedbackEntry {
  final int? id;

  // Device owner (authenticated via Google Sign-In)
  final String deviceOwnerName;
  final String deviceOwnerEmail;

  // User Details Screen
  final String userName;
  final String userEmail;
  final String userContact;

  // Bug Description Screen
  final String bugTitle;
  final String bugDescription;

  // Media Collection Screen
  final List<String> mediaPaths;

  // User Device info
  final String deviceModel;
  final String deviceOs;
  final String deviceOsVersion;

  final DateTime createdAt;

  const FeedbackEntry({
    this.id,
    required this.deviceOwnerName,
    required this.deviceOwnerEmail,
    required this.userName,
    required this.userEmail,
    required this.userContact,
    required this.bugTitle,
    required this.bugDescription,
    required this.mediaPaths,
    required this.deviceModel,
    required this.deviceOs,
    required this.deviceOsVersion,
    required this.createdAt,
  });

  FeedbackEntry copyWith({
    int? id,
    String? deviceOwnerName,
    String? deviceOwnerEmail,
    String? userName,
    String? userEmail,
    String? userContact,
    String? bugTitle,
    String? bugDescription,
    List<String>? mediaPaths,
    String? deviceModel,
    String? deviceOs,
    String? deviceOsVersion,
    DateTime? createdAt,
  }) {
    return FeedbackEntry(
      id: id ?? this.id,
      deviceOwnerName: deviceOwnerName ?? this.deviceOwnerName,
      deviceOwnerEmail: deviceOwnerEmail ?? this.deviceOwnerEmail,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userContact: userContact ?? this.userContact,
      bugTitle: bugTitle ?? this.bugTitle,
      bugDescription: bugDescription ?? this.bugDescription,
      mediaPaths: mediaPaths ?? this.mediaPaths,
      deviceModel: deviceModel ?? this.deviceModel,
      deviceOs: deviceOs ?? this.deviceOs,
      deviceOsVersion: deviceOsVersion ?? this.deviceOsVersion,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Converts this entry into a map suitable for sqflite insertion.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'device_owner_name': deviceOwnerName,
      'device_owner_email': deviceOwnerEmail,
      'user_name': userName,
      'user_email': userEmail,
      'user_contact': userContact,
      'bug_title': bugTitle,
      'bug_description': bugDescription,
      // Stored as a JSON-encoded list of file paths.
      'media_paths': jsonEncode(mediaPaths),
      'device_model': deviceModel,
      'device_os': deviceOs,
      'device_os_version': deviceOsVersion,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Builds a [FeedbackEntry] from a sqflite row map.
  factory FeedbackEntry.fromMap(Map<String, Object?> map) {
    return FeedbackEntry(
      id: map['id'] as int?,
      deviceOwnerName: map['device_owner_name'] as String? ?? '',
      deviceOwnerEmail: map['device_owner_email'] as String? ?? '',
      userName: map['user_name'] as String? ?? '',
      userEmail: map['user_email'] as String? ?? '',
      userContact: map['user_contact'] as String? ?? '',
      bugTitle: map['bug_title'] as String? ?? '',
      bugDescription: map['bug_description'] as String? ?? '',
      mediaPaths: map['media_paths'] != null
          ? List<String>.from(jsonDecode(map['media_paths'] as String) as List)
          : <String>[],
      deviceModel: map['device_model'] as String? ?? '',
      deviceOs: map['device_os'] as String? ?? '',
      deviceOsVersion: map['device_os_version'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Converts this entry into a single CSV row matching the required
  /// export format:
  /// Device Owner | User Details | Bug/Issue | User Device | Description and Media Links
  List<String> toCsvRow() {
    final deviceOwner = '$deviceOwnerName ($deviceOwnerEmail)';
    final userDetails = '$userName | $userEmail | $userContact';
    final bugIssue = bugTitle;
    final userDevice = '$deviceModel - $deviceOs $deviceOsVersion';
    final descriptionAndMedia =
        '$bugDescription || Media: ${mediaPaths.join(", ")}';

    return [deviceOwner, userDetails, bugIssue, userDevice, descriptionAndMedia];
  }

  static List<String> csvHeaders() => const [
        'Device Owner',
        'User Details',
        'Bug/Issue',
        'User Device',
        'Description and Media Links',
      ];
}
