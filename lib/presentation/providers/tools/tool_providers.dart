/// Riverpod providers for all PDF tool services.
///
/// Reference: STATE_MANAGEMENT.md §5
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pdf_pro_editor/presentation/providers/core/database_providers.dart';
import 'package:pdf_pro_editor/data/services/tools/merge_pdf_service.dart';
import 'package:pdf_pro_editor/data/services/tools/split_pdf_service.dart';
import 'package:pdf_pro_editor/data/services/tools/compress_pdf_service.dart';
import 'package:pdf_pro_editor/data/services/tools/image_to_pdf_service.dart';
import 'package:pdf_pro_editor/data/services/tools/encrypt_pdf_service.dart';
import 'package:pdf_pro_editor/data/services/tools/watermark_pdf_service.dart';

final mergePdfProvider = Provider<MergePdfService>((ref) {
  return MergePdfService(ref.watch(operationHistoryDaoProvider));
});

final splitPdfProvider = Provider<SplitPdfService>((ref) {
  return SplitPdfService(ref.watch(operationHistoryDaoProvider));
});

final compressPdfProvider = Provider<CompressPdfService>((ref) {
  return CompressPdfService(ref.watch(operationHistoryDaoProvider));
});

final imageToPdfProvider = Provider<ImageToPdfService>((ref) {
  return ImageToPdfService(ref.watch(operationHistoryDaoProvider));
});

final encryptPdfProvider = Provider<EncryptPdfService>((ref) {
  return EncryptPdfService(ref.watch(operationHistoryDaoProvider));
});

final watermarkPdfProvider = Provider<WatermarkPdfService>((ref) {
  return WatermarkPdfService(ref.watch(operationHistoryDaoProvider));
});
