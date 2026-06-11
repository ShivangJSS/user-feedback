import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

/// Handles storage of media files (images/videos) collected during
/// feedback submission.
///
/// Files are copied into the app's external "Pictures"/"Movies" style
/// directory via [getExternalStorageDirectory], which on Android is a
/// scoped, app-specific location that does not require broad storage
/// permissions on modern Android versions.
class StorageService {
  final ImagePicker _picker;

  StorageService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  /// Requests the runtime permissions needed to access the camera and
  /// photo library. Returns `true` if granted.
  Future<bool> requestMediaPermissions() async {
    final statuses = await [
      Permission.camera,
      Permission.photos,
      Permission.videos,
    ].request();

    return statuses.values.every(
      (status) => status.isGranted || status.isLimited,
    );
  }

  /// Lets the user pick an image from the gallery and copies it into the
  /// app's scoped media directory. Returns the saved file path, or `null`
  /// if the user cancelled.
  Future<String?> pickImageFromGallery() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return null;
    return _saveToScopedStorage(picked.path, 'image');
  }

  /// Captures a photo with the camera and copies it into the app's scoped
  /// media directory. Returns the saved file path, or `null` if cancelled.
  Future<String?> captureImageFromCamera() async {
    final picked = await _picker.pickImage(source: ImageSource.camera);
    if (picked == null) return null;
    return _saveToScopedStorage(picked.path, 'image');
  }

  /// Captures a short video with the camera and copies it into the app's
  /// scoped media directory. Returns the saved file path, or `null` if
  /// cancelled.
  Future<String?> captureVideoFromCamera() async {
    final picked = await _picker.pickVideo(source: ImageSource.camera);
    if (picked == null) return null;
    return _saveToScopedStorage(picked.path, 'video');
  }

  /// Returns the directory used to store collected media, creating it if
  /// necessary.
  Future<Directory> _mediaDirectory() async {
    final base = await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    final mediaDir = Directory('${base.path}/UserFeedbackMedia');
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }
    return mediaDir;
  }

  Future<String> _saveToScopedStorage(String sourcePath, String prefix) async {
    final mediaDir = await _mediaDirectory();
    final extension = sourcePath.split('.').last;
    final fileName =
        '${prefix}_${DateTime.now().millisecondsSinceEpoch}.$extension';
    final destination = File('${mediaDir.path}/$fileName');

    await File(sourcePath).copy(destination.path);
    return destination.path;
  }

  /// Returns the directory used for exported CSV files (the device's
  /// Downloads folder where available, falling back to the app's
  /// documents directory).
  Future<Directory> downloadsDirectory() async {
    if (Platform.isAndroid) {
      final downloads = Directory('/storage/emulated/0/Download');
      if (await downloads.exists()) return downloads;
    }
    final fallback = await getApplicationDocumentsDirectory();
    final downloadsFallback = Directory('${fallback.path}/Download');
    if (!await downloadsFallback.exists()) {
      await downloadsFallback.create(recursive: true);
    }
    return downloadsFallback;
  }
}
