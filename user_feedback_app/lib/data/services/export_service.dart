import 'dart:io';

import 'package:csv/csv.dart';
import 'package:local_auth/local_auth.dart';

import '../models/feedback_entry.dart';
import 'storage_service.dart';

/// Result of an export attempt.
class ExportResult {
  final bool success;
  final String message;
  final String? filePath;

  const ExportResult({
    required this.success,
    required this.message,
    this.filePath,
  });
}

/// Handles biometric authentication and CSV export of feedback entries.
class ExportService {
  final StorageService _storageService;
  final LocalAuthentication _localAuth;

  ExportService(this._storageService, {LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  /// Authenticates the device owner using biometrics (fingerprint/face)
  /// with a fallback to the device passcode/password.
  ///
  /// Returns `true` if authentication succeeds.
  Future<bool> authenticateOwner() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();

      if (!canCheck && !isSupported) {
        // No biometric/device-credential capability available; treat as
        // not authenticated so export is blocked rather than silently
        // allowed.
        return false;
      }

      return await _localAuth.authenticate(
        localizedReason:
            'Authenticate to export feedback data as a CSV file',
        options: const AuthenticationOptions(
          biometricOnly: false, // allows PIN/password fallback
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  /// Authenticates the owner and, if successful, exports [entries] to a
  /// CSV file in the device's scoped Downloads location.
  Future<ExportResult> exportToCsv(List<FeedbackEntry> entries) async {
    final authenticated = await authenticateOwner();
    if (!authenticated) {
      return const ExportResult(
        success: false,
        message: 'Authentication failed. Export cancelled.',
      );
    }

    if (entries.isEmpty) {
      return const ExportResult(
        success: false,
        message: 'No feedback entries to export.',
      );
    }

    try {
      final rows = <List<String>>[
        FeedbackEntry.csvHeaders(),
        ...entries.map((e) => e.toCsvRow()),
      ];

      final csvData = const ListToCsvConverter().convert(rows);

      final downloadsDir = await _storageService.downloadsDirectory();
      final fileName =
          'user_feedback_export_${DateTime.now().millisecondsSinceEpoch}.csv';
      final file = File('${downloadsDir.path}/$fileName');
      await file.writeAsString(csvData);

      return ExportResult(
        success: true,
        message: 'Exported ${entries.length} entries to ${file.path}',
        filePath: file.path,
      );
    } catch (e) {
      return ExportResult(
        success: false,
        message: 'Failed to export CSV: $e',
      );
    }
  }
}
