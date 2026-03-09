/// Split PDF service: extracts page ranges from a PDF.
///
/// Reference: PRD §split, DEVELOPMENT_ROADMAP §Phase 3
library;

import 'dart:io';
import 'dart:ui';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:syncfusion_flutter_pdf/pdf.dart';

import 'package:pdf_pro_editor/core/error/failures.dart';
import 'package:pdf_pro_editor/core/error/result.dart';
import 'base_tool_service.dart';

class SplitPdfService extends BaseToolService {
  SplitPdfService(super.historyDao);

  @override
  String get operationType => 'split';

  /// Split a PDF by extracting specific pages
  Future<Result<List<ToolResult>>> splitByRanges({
    required String inputPath,
    required List<(int start, int end)> pageRanges,
    String? outputPrefix,
  }) async {
    if (pageRanges.isEmpty) {
      return Result.failure(const ValidationFailure(
          'split', 'At least one page range is required'));
    }

    try {
      final bytes = await File(inputPath).readAsBytes();
      final inputDoc = PdfDocument(inputBytes: bytes);
      final totalPages = inputDoc.pages.count;

      final dir = await getApplicationDocumentsDirectory();
      final prefix =
          outputPrefix ?? 'split_${DateTime.now().millisecondsSinceEpoch}';
      final results = <ToolResult>[];
      final stopwatch = Stopwatch()..start();

      for (int rangeIdx = 0; rangeIdx < pageRanges.length; rangeIdx++) {
        final (start, end) = pageRanges[rangeIdx];

        if (start < 1 || end > totalPages || start > end) {
          inputDoc.dispose();
          return Result.failure(ValidationFailure('split',
              'Invalid range: $start-$end (total: $totalPages pages)'));
        }

        final outputDoc = PdfDocument();
        outputDoc.pages.removeAt(0);

        for (int page = start; page <= end; page++) {
          final template = inputDoc.pages[page - 1].createTemplate();
          final newPage = outputDoc.pages.add();
          newPage.graphics.drawPdfTemplate(
            template,
            Offset.zero,
            newPage.getClientSize(),
          );
        }

        final outputPath =
            p.join(dir.path, '${prefix}_part${rangeIdx + 1}.pdf');
        final outputBytes = outputDoc.saveSync();
        await File(outputPath).writeAsBytes(outputBytes);
        outputDoc.dispose();

        final stat = await File(outputPath).stat();
        results.add(ToolResult(
          outputPath: outputPath,
          outputSizeBytes: stat.size,
          durationMs: 0,
        ));
      }

      inputDoc.dispose();
      stopwatch.stop();

      return Result.success(results);
    } catch (e) {
      return Result.failure(ToolFailure('split', e.toString()));
    }
  }

  /// Split into individual pages
  Future<Result<List<ToolResult>>> splitAllPages({
    required String inputPath,
  }) async {
    try {
      final bytes = await File(inputPath).readAsBytes();
      final doc = PdfDocument(inputBytes: bytes);
      final totalPages = doc.pages.count;
      doc.dispose();

      final ranges = List.generate(totalPages, (i) => (i + 1, i + 1));
      return splitByRanges(inputPath: inputPath, pageRanges: ranges);
    } catch (e) {
      return Result.failure(ToolFailure('split', e.toString()));
    }
  }
}
