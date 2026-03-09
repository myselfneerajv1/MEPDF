/// Image to PDF service: converts images to a PDF document.
///
/// Reference: PRD §convert, DEVELOPMENT_ROADMAP §Phase 3
library;

import 'dart:io';
import 'dart:ui';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:syncfusion_flutter_pdf/pdf.dart';

import 'package:pdf_pro_editor/core/error/failures.dart';
import 'package:pdf_pro_editor/core/error/result.dart';
import 'base_tool_service.dart';

class ImageToPdfService extends BaseToolService {
  ImageToPdfService(super.historyDao);

  @override
  String get operationType => 'image_to_pdf';

  Future<Result<ToolResult>> convert({
    required List<String> imagePaths,
    String? outputName,
    bool fitToPage = true,
  }) async {
    if (imagePaths.isEmpty) {
      return Result.failure(const ValidationFailure(
          'image_to_pdf', 'At least one image is required'));
    }

    return executeAndLog(
      () async {
        final stopwatch = Stopwatch()..start();
        final doc = PdfDocument();
        doc.pages.removeAt(0);

        for (final imagePath in imagePaths) {
          final imageBytes = await File(imagePath).readAsBytes();
          final image = PdfBitmap(imageBytes);
          final page = doc.pages.add();
          final size = page.getClientSize();

          page.graphics.drawImage(
            image,
            Rect.fromLTWH(0, 0, size.width, size.height),
          );
        }

        final dir = await getApplicationDocumentsDirectory();
        final name =
            outputName ?? 'images_${DateTime.now().millisecondsSinceEpoch}';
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
      inputInfo: '${imagePaths.length} images',
    );
  }
}
