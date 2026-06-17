import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Manages per-child profile photos stored as local files.
/// Photos live on-device only — never sent to the backend.
///
/// Call [init] once at app startup. After that, [getPhotoPath] is synchronous
/// and safe to call in build methods.
class ProfilePhotoService {
  static String? _docsDir;
  static final Map<String, String?> _cache = {};
  static final _picker = ImagePicker();

  static Future<void> init() async {
    _docsDir = (await getApplicationDocumentsDirectory()).path;
  }

  static String _filePath(String childId) =>
      '$_docsDir/child_photo_$childId.jpg';

  /// Returns the local file path for [childId]'s photo, or null if none set.
  /// Requires [init] to have been called first.
  static String? getPhotoPath(String childId) {
    if (_docsDir == null) return null;
    if (_cache.containsKey(childId)) return _cache[childId];
    final path = _filePath(childId);
    final exists = File(path).existsSync();
    return _cache[childId] = exists ? path : null;
  }

  /// Opens the gallery picker, copies the selection to the documents directory,
  /// updates the cache, and returns the saved file path. Returns null on cancel.
  static Future<String?> pickAndSavePhoto(String childId) async {
    _docsDir ??= (await getApplicationDocumentsDirectory()).path;
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 512,
      maxHeight: 512,
    );
    if (picked == null) return null;
    final dest = _filePath(childId);
    await File(picked.path).copy(dest);
    return _cache[childId] = dest;
  }

  /// Removes the photo from disk and cache.
  static Future<void> deletePhoto(String childId) async {
    if (_docsDir == null) return;
    final file = File(_filePath(childId));
    if (await file.exists()) await file.delete();
    _cache.remove(childId);
  }

  static void invalidateCache(String childId) => _cache.remove(childId);
}
