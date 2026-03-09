/// Encrypt PDF service: add/remove password protection.
///
/// Reference: PRD §encrypt, SPD §2.1, DEVELOPMENT_ROADMAP §Phase 3
library;

import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:syncfusion_flutter_pdf/pdf.dart';

import 'package:pdf_pro_editor/core/error/result.dart';
import 'base_tool_service.dart';

class EncryptPdfService extends BaseToolService {
  EncryptPdfService(super.historyDao);

  @override
  String get operationType => 'encrypt';

  Future<Result<ToolResult>> encrypt({
    required String inputPath,
    required String userPassword,
    String? ownerPassword,
    bool allowPrinting = false,
    bool allowCopying = false,
    String? outputName,
  }) async {
    return executeAndLog(
      () async {
        final stopwatch = Stopwatch()..start();
        final bytes = await File(inputPath).readAsBytes();
        final doc = PdfDocument(inputBytes: bytes);

        final security = doc.security;
        security.userPassword = userPassword;
        security.ownerPassword = ownerPassword ?? userPassword;
        security.algorithm = PdfEncryptionAlgorithm.aesx256Bit;

        security.permissions.clear();
        if (allowPrinting) security.permissions.add(PdfPermissionsFlags.print);
        if (allowCopying)
          security.permissions.add(PdfPermissionsFlags.copyContent);

        final dir = await getApplicationDocumentsDirectory();
        final name =
            outputName ?? 'encrypted_${DateTime.now().millisecondsSinceEpoch}';
        final outputPath = p.join(dir.path, '$name.pdf');

        final outputBytes = doc.saveSync();
        await File(outputPath).writeAsBytes(outputBytes);
        doc.dispose();

        stopwatch.stop();
        final stat = await File(outputPath).stat();

        return ToolResult(
          outputPath: outputPath,
          outputSizeBytes: stat.size,
          durationMs: stopwatch.elapsedMilliseconds,
        );
      },
      inputInfo: 'AES-256, print=${allowPrinting ? "yes" : "no"}',
    );
  }

  Future<Result<ToolResult>> decrypt({
    required String inputPath,
    required String password,
    String? outputName,
  }) async {
    return executeAndLog(
      () async {
        final stopwatch = Stopwatch()..start();
        final bytes = await File(inputPath).readAsBytes();
        final doc = PdfDocument(inputBytes: bytes, password: password);

        doc.security.userPassword = '';
        doc.security.ownerPassword = '';

        final dir = await getApplicationDocumentsDirectory();
        final name =
            outputName ?? 'decrypted_${DateTime.now().millisecondsSinceEpoch}';
        final outputPath = p.join(dir.path, '$name.pdf');

        final outputBytes = doc.saveSync();
        await File(outputPath).writeAsBytes(outputBytes);
        doc.dispose();

        stopwatch.stop();
        final stat = await File(outputPath).stat();

        return ToolResult(
          outputPath: outputPath,
          outputSizeBytes: stat.size,
          durationMs: stopwatch.elapsedMilliseconds,
        );
      },
      inputInfo: 'decrypt',
    );
  }
}
