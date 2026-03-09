/// File scanner service: discovers PDF files on device storage.
///
/// Uses permission_handler for storage access, then scans directories.
///
/// Reference: TAD §data-layer, PERF §isolates
library;

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:pdf_pro_editor/core/utils/app_logger.dart';
import 'package:pdf_pro_editor/data/database/app_database.dart';
import 'package:pdf_pro_editor/data/database/daos/file_dao.dart';

class FileScannerService {
  final FileDao _fileDao;

  FileScannerService(this._fileDao);

  /// Scan the device for PDF files and save to database
  Future<int> scanDevice() async {
    AppLogger.info('Starting device scan for PDF files...');

    final status = await _requestPermission();
    if (!status) {
      AppLogger.warning('Storage permission denied');
      return 0;
    }

    final pdfFiles = <File>[];
    final searchDirs = [
      '/storage/emulated/0/Download',
      '/storage/emulated/0/Documents',
      '/storage/emulated/0/DCIM',
      '/storage/emulated/0/WhatsApp/Media/WhatsApp Documents',
      '/storage/emulated/0/Telegram',
      '/storage/emulated/0/',
    ];

    for (final dirPath in searchDirs) {
      final dir = Directory(dirPath);
      if (await dir.exists()) {
        await _scanDirectory(dir, pdfFiles);
      }
    }

    // De-duplicate by path
    final uniquePaths = <String>{};
    final uniqueFiles = <File>[];
    for (final file in pdfFiles) {
      if (uniquePaths.add(file.path)) {
        uniqueFiles.add(file);
      }
    }

    AppLogger.info('Found ${uniqueFiles.length} PDF files');

    int saved = 0;
    for (final file in uniqueFiles) {
      try {
        final stat = await file.stat();
        final name = file.path.split('/').last;

        await _fileDao.upsertFile(
          FileEntriesCompanion(
            path: Value(file.path),
            name: Value(name.replaceAll('.pdf', '').replaceAll('.PDF', '')),
            extension: const Value('pdf'),
            sizeBytes: Value(stat.size),
            modifiedAt: Value(stat.modified),
          ),
        );
        saved++;
      } catch (e) {
        AppLogger.error('Failed to save file: ${file.path}', e);
      }
    }

    AppLogger.info('Saved $saved files to database');
    return saved;
  }

  Future<void> _scanDirectory(
    Directory dir,
    List<File> results, {
    int depth = 0,
  }) async {
    if (depth > 5) return;

    try {
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is File) {
          final lower = entity.path.toLowerCase();
          if (lower.endsWith('.pdf')) {
            results.add(entity);
          }
        } else if (entity is Directory) {
          final name = entity.path.split('/').last;
          if (!name.startsWith('.') && name != 'Android' && name != 'cache') {
            await _scanDirectory(entity, results, depth: depth + 1);
          }
        }
      }
    } catch (_) {
      // Permission denied for this directory – skip
    }
  }

  Future<bool> _requestPermission() async {
    if (await Permission.manageExternalStorage.isGranted) return true;

    var status = await Permission.storage.request();
    if (status.isGranted) return true;

    status = await Permission.manageExternalStorage.request();
    return status.isGranted;
  }
}
