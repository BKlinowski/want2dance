import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImportedVideo {
  const ImportedVideo({
    required this.relativePath,
    required this.originalName,
    required this.sizeBytes,
  });

  final String relativePath;
  final String originalName;
  final int sizeBytes;
}

class VideoStorageService {
  VideoStorageService({Future<Directory> Function()? baseDirectoryProvider})
    : _baseDirectoryProvider =
          baseDirectoryProvider ?? getApplicationSupportDirectory;

  static const String videosFolderName = 'videos';
  static final Random _random = Random.secure();
  static final RegExp _safeExtensionPattern = RegExp(r'^\.[a-z0-9]{1,10}$');

  final Future<Directory> Function() _baseDirectoryProvider;

  Future<ImportedVideo> importVideo(
    String sourcePath, {
    String? originalName,
  }) async {
    final trimmedSource = sourcePath.trim();
    if (trimmedSource.isEmpty) {
      throw ArgumentError.value(sourcePath, 'sourcePath', 'Must not be empty.');
    }

    final sourceFile = File(trimmedSource);
    if (!await sourceFile.exists()) {
      throw FileSystemException(
        'Source video file does not exist.',
        trimmedSource,
      );
    }

    final resolvedOriginalName = _resolveOriginalName(
      sourcePath: trimmedSource,
      originalName: originalName,
    );
    final extension = _extractSafeExtension(resolvedOriginalName);
    final uniqueFileName = '${_generateUniqueId()}$extension';
    final relativePath = p.posix.join(videosFolderName, uniqueFileName);

    final videosDir = await _ensureVideosDirectory();
    final destinationFile = File(p.join(videosDir.path, uniqueFileName));

    final copiedFile = await sourceFile.copy(destinationFile.path);
    final sizeBytes = await copiedFile.length();

    return ImportedVideo(
      relativePath: relativePath,
      originalName: resolvedOriginalName,
      sizeBytes: sizeBytes,
    );
  }

  Future<File> resolveFile(String relativePath) async {
    final normalized = _normalizeAndValidateRelativePath(relativePath);
    final baseDir = await _baseDirectoryProvider();
    final resolvedPath = p.normalize(
      p.joinAll([baseDir.path, ...p.posix.split(normalized)]),
    );
    final normalizedBase = p.normalize(baseDir.path);

    if (!p.isWithin(normalizedBase, resolvedPath)) {
      throw ArgumentError.value(
        relativePath,
        'relativePath',
        'Resolved path must stay inside the app storage directory.',
      );
    }

    return File(resolvedPath);
  }

  Future<void> deleteVideoFile(String relativePath) async {
    final file = await resolveFile(relativePath);
    if (!await file.exists()) {
      return;
    }

    try {
      await file.delete();
    } on PathNotFoundException {
      // File was already removed concurrently.
    }
  }

  Future<void> deleteVideoFiles(Iterable<String> relativePaths) async {
    for (final relativePath in relativePaths) {
      await deleteVideoFile(relativePath);
    }
  }

  Future<int> cleanupOrphanFiles(Set<String> validRelativePaths) async {
    final baseDir = await _baseDirectoryProvider();
    final videosDir = Directory(p.join(baseDir.path, videosFolderName));
    if (!await videosDir.exists()) {
      return 0;
    }

    final normalizedValid = validRelativePaths
        .map((path) => path.replaceAll('\\', '/').trim())
        .toSet();

    var removedCount = 0;
    await for (final entity in videosDir.list(followLinks: false)) {
      if (entity is! File) {
        continue;
      }

      final fileName = p.basename(entity.path);
      final relativePath = p.posix.join(videosFolderName, fileName);
      if (normalizedValid.contains(relativePath)) {
        continue;
      }

      try {
        await entity.delete();
        removedCount++;
      } on PathNotFoundException {
        // Ignore files removed concurrently during cleanup.
      }
    }

    return removedCount;
  }

  Future<Directory> _ensureVideosDirectory() async {
    final baseDir = await _baseDirectoryProvider();
    final videosDir = Directory(p.join(baseDir.path, videosFolderName));
    if (!await videosDir.exists()) {
      await videosDir.create(recursive: true);
    }
    return videosDir;
  }

  static String _resolveOriginalName({
    required String sourcePath,
    String? originalName,
  }) {
    final trimmedOriginal = originalName?.trim();
    if (trimmedOriginal != null && trimmedOriginal.isNotEmpty) {
      return p.basename(trimmedOriginal);
    }
    return p.basename(sourcePath);
  }

  static String _extractSafeExtension(String fileName) {
    final rawExt = p.extension(fileName).toLowerCase();
    if (_safeExtensionPattern.hasMatch(rawExt)) {
      return rawExt;
    }
    return '.mp4';
  }

  static String _generateUniqueId() {
    final micros = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final suffix = List.generate(
      8,
      (_) => _random.nextInt(16).toRadixString(16),
    ).join();
    return '${micros}_$suffix';
  }

  static String _normalizeAndValidateRelativePath(String relativePath) {
    final normalized = relativePath.replaceAll('\\', '/').trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(
        relativePath,
        'relativePath',
        'Must not be empty.',
      );
    }
    if (p.posix.isAbsolute(normalized) || p.isAbsolute(relativePath)) {
      throw ArgumentError.value(
        relativePath,
        'relativePath',
        'Must be a relative path.',
      );
    }

    final segments = p.posix.split(normalized);
    if (segments.any((segment) => segment == '..' || segment.isEmpty)) {
      throw ArgumentError.value(
        relativePath,
        'relativePath',
        'Must not contain parent traversal or empty segments.',
      );
    }

    return p.posix.normalize(normalized);
  }
}
