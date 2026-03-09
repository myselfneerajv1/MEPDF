/// Watermark PDF service: adds text watermarks to pages.
///
/// Reference: PRD §watermark, DEVELOPMENT_ROADMAP §Phase 3
library;

import 'dart:io';
import 'dart:ui';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:syncfusion_flutter_pdf/pdf.dart';

import 'package:pdf_pro_editor/core/error/result.dart';
import 'base_tool_service.dart';

class WatermarkPdfService extends BaseToolService {
  WatermarkPdfService(super.historyDao);

  @override
  String get operationType => 'watermark';

  Future<Result<ToolResult>> addTextWatermark({
    required String inputPath,
    required String text,
    double fontSize = 72,
    double opacity = 0.3,
    double rotation = -45,
    String? outputName,
  }) async {
    return executeAndLog(
      () async {
        final stopwatch = Stopwatch()..start();
        final bytes = await File(inputPath).readAsBytes();
        final doc = PdfDocument(inputBytes: bytes);

        for (int i = 0; i < doc.pages.count; i++) {
          final page = doc.pages[i];
          final size = page.getClientSize();
          final graphics = page.graphics;

          graphics.save();
          graphics.setTransparency(opacity);
          graphics.translateTransform(size.width / 2, size.height / 2);
          graphics.rotateTransform(rotation);

          final font = PdfStandardFont(PdfFontFamily.helvetica, fontSize);
          final textSize = font.measureString(text);

          graphics.drawString(
            text,
            font,
            brush: PdfBrushes.gray,
            bounds: Rect.fromCenter(
              center: Offset.zero,
              width: textSize.width,
              height: textSize.height,
            ),
          );

          graphics.restore();
        }

        final dir = await getApplicationDocumentsDirectory();
        final name = outputName ??
            'watermarked_${DateTime.now().millisecondsSinceEpoch}';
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
      inputInfo: 'text: "$text"',
    );
  }
}
