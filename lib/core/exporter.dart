import 'dart:convert';

import 'package:share_plus/share_plus.dart';

/// Hands a generated file to the system (share sheet / download on web).
abstract class FileExporter {
  /// Returns `true` unless the platform reported that sharing is unavailable.
  Future<bool> exportCsv({required String fileName, required String content});
}

class ShareFileExporter implements FileExporter {
  const ShareFileExporter();

  @override
  Future<bool> exportCsv({
    required String fileName,
    required String content,
  }) async {
    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(content),
              mimeType: 'text/csv',
              name: fileName,
            ),
          ],
          fileNameOverrides: [fileName],
          subject: fileName,
        ),
      );
      return result.status != ShareResultStatus.unavailable;
    } catch (_) {
      return false;
    }
  }
}
