/// Merge PDF service: combines multiple PDFs into one.
///
/// Uses Syncfusion Flutter PDF for document manipulation.
/// Reference: PRD §merge, DEVELOPMENT_ROADMAP §Phase 3
library;

import 'dart:io';
import 'dart:ui';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:syncfusion_flutter_pdf/pdf.dart';

import 'package:pdf_pro_editor/core/error/failures.dart';
import 'package:pdf_pro_editor/core/error/result.dart';
import 'base_tool_service.dart';

class MergePdfService extends BaseToolService {
  MergePdfService(super.historyDao);

  @override
  String get operationType => 'merge';

  /// Merge multiple PDF files into one
  Future<Result<ToolResult>> merge({
    required List<String> inputPaths,
    String? outputName,
  }) async {
    if (inputPaths.length < 2) {
      return Result.failure(
          const ValidationFailure('merge', 'At least 2 files required'));
    }

    return executeAndLog(
      () async {
        final stopwatch = Stopwatch()..start();
        final outputDoc = PdfDocument();
        outputDoc.pages.removeAt(0);

        for (final path in inputPaths) {
          final bytes = await File(path).readAsBytes();
          final inputDoc = PdfDocument(inputBytes: bytes);

          for (int i = 0; i < inputDoc.pages.count; i++) {
            final template = inputDoc.pages[i].createTemplate();
            final page = outputDoc.pages.add();
            page.graphics.drawPdfTemplate(
              template,
              Offset.zero,
              page.getClientSize(),
            );
          }
          inputDoc.dispose();
        }

        final dir = await getApplicationDocumentsDirectory();
        final name =
            outputName ?? 'merged_${DateTime.now().millisecondsSinceEpoch}';
        final outputPath = p.join(dir.path, '$name.pdf');

        final outputBytes = outputDoc.saveSync();
        await File(outputPath).writeAsBytes(outputBytes);
        outputDoc.dispose();

        stopwatch.stop();
        final stat = await File(outputPath).stat();

        return ToolResult(
          outputPath: outputPath,
          outputSizeBytes: stat.size,
          durationMs: stopwatch.elapsedMilliseconds,
        );
      },
      inputInfo: '${inputPaths.length} files',
    );
  }
}
