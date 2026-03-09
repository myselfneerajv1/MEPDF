/// Compress PDF service: reduces file size by adjusting quality.
///
/// Reference: PRD §compress, DEVELOPMENT_ROADMAP §Phase 3
library;

import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:syncfusion_flutter_pdf/pdf.dart';

import 'package:pdf_pro_editor/core/error/result.dart';
import 'base_tool_service.dart';

enum CompressionLevel { low, medium, high }

class CompressPdfService extends BaseToolService {
  CompressPdfService(super.historyDao);

  @override
  String get operationType => 'compress';

  Future<Result<ToolResult>> compress({
    required String inputPath,
    CompressionLevel level = CompressionLevel.medium,
    String? outputName,
  }) async {
    return executeAndLog(
      () async {
        final stopwatch = Stopwatch()..start();
        final bytes = await File(inputPath).readAsBytes();

        final doc = PdfDocument(inputBytes: bytes);
        final quality = switch (level) {
          CompressionLevel.low => PdfCompressionLevel.normal,
          CompressionLevel.medium => PdfCompressionLevel.best,
          CompressionLevel.high => PdfCompressionLevel.best,
        };
        doc.compressionLevel = quality;

        final dir = await getApplicationDocumentsDirectory();
        final name =
            outputName ?? 'compressed_${DateTime.now().millisecondsSinceEpoch}';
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
      inputInfo:
          '${(File(inputPath).lengthSync() / 1024 / 1024).toStringAsFixed(1)} MB',
    );
  }
}
