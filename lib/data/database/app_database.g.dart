// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $FileEntriesTable extends FileEntries
    with TableInfo<$FileEntriesTable, FileEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FileEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
      'path', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _extensionMeta =
      const VerificationMeta('extension');
  @override
  late final GeneratedColumn<String> extension = GeneratedColumn<String>(
      'extension', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pdf'));
  static const VerificationMeta _sizeBytesMeta =
      const VerificationMeta('sizeBytes');
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
      'size_bytes', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _pageCountMeta =
      const VerificationMeta('pageCount');
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
      'page_count', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _isEncryptedMeta =
      const VerificationMeta('isEncrypted');
  @override
  late final GeneratedColumn<bool> isEncrypted = GeneratedColumn<bool>(
      'is_encrypted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_encrypted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isFavoriteMeta =
      const VerificationMeta('isFavorite');
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
      'is_favorite', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_favorite" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _thumbnailPathMeta =
      const VerificationMeta('thumbnailPath');
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
      'thumbnail_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _modifiedAtMeta =
      const VerificationMeta('modifiedAt');
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
      'modified_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _lastOpenedAtMeta =
      const VerificationMeta('lastOpenedAt');
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
      'last_opened_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _viewCountMeta =
      const VerificationMeta('viewCount');
  @override
  late final GeneratedColumn<int> viewCount = GeneratedColumn<int>(
      'view_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        path,
        name,
        extension,
        sizeBytes,
        pageCount,
        isEncrypted,
        isFavorite,
        thumbnailPath,
        createdAt,
        modifiedAt,
        lastOpenedAt,
        viewCount
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'file_entries';
  @override
  VerificationContext validateIntegrity(Insertable<FileEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('path')) {
      context.handle(
          _pathMeta, path.isAcceptableOrUnknown(data['path']!, _pathMeta));
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('extension')) {
      context.handle(_extensionMeta,
          extension.isAcceptableOrUnknown(data['extension']!, _extensionMeta));
    }
    if (data.containsKey('size_bytes')) {
      context.handle(_sizeBytesMeta,
          sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta));
    }
    if (data.containsKey('page_count')) {
      context.handle(_pageCountMeta,
          pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta));
    }
    if (data.containsKey('is_encrypted')) {
      context.handle(
          _isEncryptedMeta,
          isEncrypted.isAcceptableOrUnknown(
              data['is_encrypted']!, _isEncryptedMeta));
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
          _isFavoriteMeta,
          isFavorite.isAcceptableOrUnknown(
              data['is_favorite']!, _isFavoriteMeta));
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
          _thumbnailPathMeta,
          thumbnailPath.isAcceptableOrUnknown(
              data['thumbnail_path']!, _thumbnailPathMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('modified_at')) {
      context.handle(
          _modifiedAtMeta,
          modifiedAt.isAcceptableOrUnknown(
              data['modified_at']!, _modifiedAtMeta));
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(
          _lastOpenedAtMeta,
          lastOpenedAt.isAcceptableOrUnknown(
              data['last_opened_at']!, _lastOpenedAtMeta));
    }
    if (data.containsKey('view_count')) {
      context.handle(_viewCountMeta,
          viewCount.isAcceptableOrUnknown(data['view_count']!, _viewCountMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FileEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FileEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      path: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}path'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      extension: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}extension'])!,
      sizeBytes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}size_bytes'])!,
      pageCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_count']),
      isEncrypted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_encrypted'])!,
      isFavorite: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_favorite'])!,
      thumbnailPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}thumbnail_path']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      modifiedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}modified_at'])!,
      lastOpenedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_opened_at']),
      viewCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}view_count'])!,
    );
  }

  @override
  $FileEntriesTable createAlias(String alias) {
    return $FileEntriesTable(attachedDatabase, alias);
  }
}

class FileEntry extends DataClass implements Insertable<FileEntry> {
  final int id;
  final String path;
  final String name;
  final String extension;
  final int sizeBytes;
  final int? pageCount;
  final bool isEncrypted;
  final bool isFavorite;
  final String? thumbnailPath;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final DateTime? lastOpenedAt;
  final int viewCount;
  const FileEntry(
      {required this.id,
      required this.path,
      required this.name,
      required this.extension,
      required this.sizeBytes,
      this.pageCount,
      required this.isEncrypted,
      required this.isFavorite,
      this.thumbnailPath,
      required this.createdAt,
      required this.modifiedAt,
      this.lastOpenedAt,
      required this.viewCount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['path'] = Variable<String>(path);
    map['name'] = Variable<String>(name);
    map['extension'] = Variable<String>(extension);
    map['size_bytes'] = Variable<int>(sizeBytes);
    if (!nullToAbsent || pageCount != null) {
      map['page_count'] = Variable<int>(pageCount);
    }
    map['is_encrypted'] = Variable<bool>(isEncrypted);
    map['is_favorite'] = Variable<bool>(isFavorite);
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    if (!nullToAbsent || lastOpenedAt != null) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    }
    map['view_count'] = Variable<int>(viewCount);
    return map;
  }

  FileEntriesCompanion toCompanion(bool nullToAbsent) {
    return FileEntriesCompanion(
      id: Value(id),
      path: Value(path),
      name: Value(name),
      extension: Value(extension),
      sizeBytes: Value(sizeBytes),
      pageCount: pageCount == null && nullToAbsent
          ? const Value.absent()
          : Value(pageCount),
      isEncrypted: Value(isEncrypted),
      isFavorite: Value(isFavorite),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
      lastOpenedAt: lastOpenedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOpenedAt),
      viewCount: Value(viewCount),
    );
  }

  factory FileEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FileEntry(
      id: serializer.fromJson<int>(json['id']),
      path: serializer.fromJson<String>(json['path']),
      name: serializer.fromJson<String>(json['name']),
      extension: serializer.fromJson<String>(json['extension']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      pageCount: serializer.fromJson<int?>(json['pageCount']),
      isEncrypted: serializer.fromJson<bool>(json['isEncrypted']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
      lastOpenedAt: serializer.fromJson<DateTime?>(json['lastOpenedAt']),
      viewCount: serializer.fromJson<int>(json['viewCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'path': serializer.toJson<String>(path),
      'name': serializer.toJson<String>(name),
      'extension': serializer.toJson<String>(extension),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'pageCount': serializer.toJson<int?>(pageCount),
      'isEncrypted': serializer.toJson<bool>(isEncrypted),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
      'lastOpenedAt': serializer.toJson<DateTime?>(lastOpenedAt),
      'viewCount': serializer.toJson<int>(viewCount),
    };
  }

  FileEntry copyWith(
          {int? id,
          String? path,
          String? name,
          String? extension,
          int? sizeBytes,
          Value<int?> pageCount = const Value.absent(),
          bool? isEncrypted,
          bool? isFavorite,
          Value<String?> thumbnailPath = const Value.absent(),
          DateTime? createdAt,
          DateTime? modifiedAt,
          Value<DateTime?> lastOpenedAt = const Value.absent(),
          int? viewCount}) =>
      FileEntry(
        id: id ?? this.id,
        path: path ?? this.path,
        name: name ?? this.name,
        extension: extension ?? this.extension,
        sizeBytes: sizeBytes ?? this.sizeBytes,
        pageCount: pageCount.present ? pageCount.value : this.pageCount,
        isEncrypted: isEncrypted ?? this.isEncrypted,
        isFavorite: isFavorite ?? this.isFavorite,
        thumbnailPath:
            thumbnailPath.present ? thumbnailPath.value : this.thumbnailPath,
        createdAt: createdAt ?? this.createdAt,
        modifiedAt: modifiedAt ?? this.modifiedAt,
        lastOpenedAt:
            lastOpenedAt.present ? lastOpenedAt.value : this.lastOpenedAt,
        viewCount: viewCount ?? this.viewCount,
      );
  FileEntry copyWithCompanion(FileEntriesCompanion data) {
    return FileEntry(
      id: data.id.present ? data.id.value : this.id,
      path: data.path.present ? data.path.value : this.path,
      name: data.name.present ? data.name.value : this.name,
      extension: data.extension.present ? data.extension.value : this.extension,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      isEncrypted:
          data.isEncrypted.present ? data.isEncrypted.value : this.isEncrypted,
      isFavorite:
          data.isFavorite.present ? data.isFavorite.value : this.isFavorite,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt:
          data.modifiedAt.present ? data.modifiedAt.value : this.modifiedAt,
      lastOpenedAt: data.lastOpenedAt.present
          ? data.lastOpenedAt.value
          : this.lastOpenedAt,
      viewCount: data.viewCount.present ? data.viewCount.value : this.viewCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FileEntry(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('name: $name, ')
          ..write('extension: $extension, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('pageCount: $pageCount, ')
          ..write('isEncrypted: $isEncrypted, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('viewCount: $viewCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      path,
      name,
      extension,
      sizeBytes,
      pageCount,
      isEncrypted,
      isFavorite,
      thumbnailPath,
      createdAt,
      modifiedAt,
      lastOpenedAt,
      viewCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FileEntry &&
          other.id == this.id &&
          other.path == this.path &&
          other.name == this.name &&
          other.extension == this.extension &&
          other.sizeBytes == this.sizeBytes &&
          other.pageCount == this.pageCount &&
          other.isEncrypted == this.isEncrypted &&
          other.isFavorite == this.isFavorite &&
          other.thumbnailPath == this.thumbnailPath &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt &&
          other.lastOpenedAt == this.lastOpenedAt &&
          other.viewCount == this.viewCount);
}

class FileEntriesCompanion extends UpdateCompanion<FileEntry> {
  final Value<int> id;
  final Value<String> path;
  final Value<String> name;
  final Value<String> extension;
  final Value<int> sizeBytes;
  final Value<int?> pageCount;
  final Value<bool> isEncrypted;
  final Value<bool> isFavorite;
  final Value<String?> thumbnailPath;
  final Value<DateTime> createdAt;
  final Value<DateTime> modifiedAt;
  final Value<DateTime?> lastOpenedAt;
  final Value<int> viewCount;
  const FileEntriesCompanion({
    this.id = const Value.absent(),
    this.path = const Value.absent(),
    this.name = const Value.absent(),
    this.extension = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.isEncrypted = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.viewCount = const Value.absent(),
  });
  FileEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String path,
    required String name,
    this.extension = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.isEncrypted = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.viewCount = const Value.absent(),
  })  : path = Value(path),
        name = Value(name);
  static Insertable<FileEntry> custom({
    Expression<int>? id,
    Expression<String>? path,
    Expression<String>? name,
    Expression<String>? extension,
    Expression<int>? sizeBytes,
    Expression<int>? pageCount,
    Expression<bool>? isEncrypted,
    Expression<bool>? isFavorite,
    Expression<String>? thumbnailPath,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
    Expression<DateTime>? lastOpenedAt,
    Expression<int>? viewCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (path != null) 'path': path,
      if (name != null) 'name': name,
      if (extension != null) 'extension': extension,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (pageCount != null) 'page_count': pageCount,
      if (isEncrypted != null) 'is_encrypted': isEncrypted,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
      if (viewCount != null) 'view_count': viewCount,
    });
  }

  FileEntriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? path,
      Value<String>? name,
      Value<String>? extension,
      Value<int>? sizeBytes,
      Value<int?>? pageCount,
      Value<bool>? isEncrypted,
      Value<bool>? isFavorite,
      Value<String?>? thumbnailPath,
      Value<DateTime>? createdAt,
      Value<DateTime>? modifiedAt,
      Value<DateTime?>? lastOpenedAt,
      Value<int>? viewCount}) {
    return FileEntriesCompanion(
      id: id ?? this.id,
      path: path ?? this.path,
      name: name ?? this.name,
      extension: extension ?? this.extension,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      pageCount: pageCount ?? this.pageCount,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      isFavorite: isFavorite ?? this.isFavorite,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      viewCount: viewCount ?? this.viewCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (extension.present) {
      map['extension'] = Variable<String>(extension.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (isEncrypted.present) {
      map['is_encrypted'] = Variable<bool>(isEncrypted.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    if (viewCount.present) {
      map['view_count'] = Variable<int>(viewCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FileEntriesCompanion(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('name: $name, ')
          ..write('extension: $extension, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('pageCount: $pageCount, ')
          ..write('isEncrypted: $isEncrypted, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('viewCount: $viewCount')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Bookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _fileIdMeta = const VerificationMeta('fileId');
  @override
  late final GeneratedColumn<int> fileId = GeneratedColumn<int>(
      'file_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES file_entries (id)'));
  static const VerificationMeta _pageNumberMeta =
      const VerificationMeta('pageNumber');
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
      'page_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
      'label', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, fileId, pageNumber, label, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(Insertable<Bookmark> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('file_id')) {
      context.handle(_fileIdMeta,
          fileId.isAcceptableOrUnknown(data['file_id']!, _fileIdMeta));
    } else if (isInserting) {
      context.missing(_fileIdMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
          _pageNumberMeta,
          pageNumber.isAcceptableOrUnknown(
              data['page_number']!, _pageNumberMeta));
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
          _labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {fileId, pageNumber},
      ];
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      fileId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}file_id'])!,
      pageNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_number'])!,
      label: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final int id;
  final int fileId;
  final int pageNumber;
  final String? label;
  final DateTime createdAt;
  const Bookmark(
      {required this.id,
      required this.fileId,
      required this.pageNumber,
      this.label,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['file_id'] = Variable<int>(fileId);
    map['page_number'] = Variable<int>(pageNumber);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      fileId: Value(fileId),
      pageNumber: Value(pageNumber),
      label:
          label == null && nullToAbsent ? const Value.absent() : Value(label),
      createdAt: Value(createdAt),
    );
  }

  factory Bookmark.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      id: serializer.fromJson<int>(json['id']),
      fileId: serializer.fromJson<int>(json['fileId']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      label: serializer.fromJson<String?>(json['label']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fileId': serializer.toJson<int>(fileId),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'label': serializer.toJson<String?>(label),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Bookmark copyWith(
          {int? id,
          int? fileId,
          int? pageNumber,
          Value<String?> label = const Value.absent(),
          DateTime? createdAt}) =>
      Bookmark(
        id: id ?? this.id,
        fileId: fileId ?? this.fileId,
        pageNumber: pageNumber ?? this.pageNumber,
        label: label.present ? label.value : this.label,
        createdAt: createdAt ?? this.createdAt,
      );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      id: data.id.present ? data.id.value : this.id,
      fileId: data.fileId.present ? data.fileId.value : this.fileId,
      pageNumber:
          data.pageNumber.present ? data.pageNumber.value : this.pageNumber,
      label: data.label.present ? data.label.value : this.label,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('id: $id, ')
          ..write('fileId: $fileId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('label: $label, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fileId, pageNumber, label, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.id == this.id &&
          other.fileId == this.fileId &&
          other.pageNumber == this.pageNumber &&
          other.label == this.label &&
          other.createdAt == this.createdAt);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<int> fileId;
  final Value<int> pageNumber;
  final Value<String?> label;
  final Value<DateTime> createdAt;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.fileId = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.label = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required int fileId,
    required int pageNumber,
    this.label = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : fileId = Value(fileId),
        pageNumber = Value(pageNumber);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<int>? fileId,
    Expression<int>? pageNumber,
    Expression<String>? label,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fileId != null) 'file_id': fileId,
      if (pageNumber != null) 'page_number': pageNumber,
      if (label != null) 'label': label,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BookmarksCompanion copyWith(
      {Value<int>? id,
      Value<int>? fileId,
      Value<int>? pageNumber,
      Value<String?>? label,
      Value<DateTime>? createdAt}) {
    return BookmarksCompanion(
      id: id ?? this.id,
      fileId: fileId ?? this.fileId,
      pageNumber: pageNumber ?? this.pageNumber,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fileId.present) {
      map['file_id'] = Variable<int>(fileId.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('fileId: $fileId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('label: $label, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AnnotationsTable extends Annotations
    with TableInfo<$AnnotationsTable, Annotation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnnotationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _fileIdMeta = const VerificationMeta('fileId');
  @override
  late final GeneratedColumn<int> fileId = GeneratedColumn<int>(
      'file_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES file_entries (id)'));
  static const VerificationMeta _pageNumberMeta =
      const VerificationMeta('pageNumber');
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
      'page_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
      'data', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
      'color', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _opacityMeta =
      const VerificationMeta('opacity');
  @override
  late final GeneratedColumn<double> opacity = GeneratedColumn<double>(
      'opacity', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(1.0));
  static const VerificationMeta _strokeWidthMeta =
      const VerificationMeta('strokeWidth');
  @override
  late final GeneratedColumn<double> strokeWidth = GeneratedColumn<double>(
      'stroke_width', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(2.0));
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _modifiedAtMeta =
      const VerificationMeta('modifiedAt');
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
      'modified_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        fileId,
        pageNumber,
        type,
        data,
        color,
        opacity,
        strokeWidth,
        sortOrder,
        createdAt,
        modifiedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'annotations';
  @override
  VerificationContext validateIntegrity(Insertable<Annotation> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('file_id')) {
      context.handle(_fileIdMeta,
          fileId.isAcceptableOrUnknown(data['file_id']!, _fileIdMeta));
    } else if (isInserting) {
      context.missing(_fileIdMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
          _pageNumberMeta,
          pageNumber.isAcceptableOrUnknown(
              data['page_number']!, _pageNumberMeta));
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
          _dataMeta, this.data.isAcceptableOrUnknown(data['data']!, _dataMeta));
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
          _colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('opacity')) {
      context.handle(_opacityMeta,
          opacity.isAcceptableOrUnknown(data['opacity']!, _opacityMeta));
    }
    if (data.containsKey('stroke_width')) {
      context.handle(
          _strokeWidthMeta,
          strokeWidth.isAcceptableOrUnknown(
              data['stroke_width']!, _strokeWidthMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('modified_at')) {
      context.handle(
          _modifiedAtMeta,
          modifiedAt.isAcceptableOrUnknown(
              data['modified_at']!, _modifiedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Annotation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Annotation(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      fileId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}file_id'])!,
      pageNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_number'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      data: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}data'])!,
      color: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}color']),
      opacity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}opacity'])!,
      strokeWidth: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}stroke_width'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      modifiedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}modified_at'])!,
    );
  }

  @override
  $AnnotationsTable createAlias(String alias) {
    return $AnnotationsTable(attachedDatabase, alias);
  }
}

class Annotation extends DataClass implements Insertable<Annotation> {
  final int id;
  final int fileId;
  final int pageNumber;
  final String type;
  final String data;
  final int? color;
  final double opacity;
  final double strokeWidth;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime modifiedAt;
  const Annotation(
      {required this.id,
      required this.fileId,
      required this.pageNumber,
      required this.type,
      required this.data,
      this.color,
      required this.opacity,
      required this.strokeWidth,
      required this.sortOrder,
      required this.createdAt,
      required this.modifiedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['file_id'] = Variable<int>(fileId);
    map['page_number'] = Variable<int>(pageNumber);
    map['type'] = Variable<String>(type);
    map['data'] = Variable<String>(data);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<int>(color);
    }
    map['opacity'] = Variable<double>(opacity);
    map['stroke_width'] = Variable<double>(strokeWidth);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    return map;
  }

  AnnotationsCompanion toCompanion(bool nullToAbsent) {
    return AnnotationsCompanion(
      id: Value(id),
      fileId: Value(fileId),
      pageNumber: Value(pageNumber),
      type: Value(type),
      data: Value(data),
      color:
          color == null && nullToAbsent ? const Value.absent() : Value(color),
      opacity: Value(opacity),
      strokeWidth: Value(strokeWidth),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
    );
  }

  factory Annotation.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Annotation(
      id: serializer.fromJson<int>(json['id']),
      fileId: serializer.fromJson<int>(json['fileId']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      type: serializer.fromJson<String>(json['type']),
      data: serializer.fromJson<String>(json['data']),
      color: serializer.fromJson<int?>(json['color']),
      opacity: serializer.fromJson<double>(json['opacity']),
      strokeWidth: serializer.fromJson<double>(json['strokeWidth']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fileId': serializer.toJson<int>(fileId),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'type': serializer.toJson<String>(type),
      'data': serializer.toJson<String>(data),
      'color': serializer.toJson<int?>(color),
      'opacity': serializer.toJson<double>(opacity),
      'strokeWidth': serializer.toJson<double>(strokeWidth),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
    };
  }

  Annotation copyWith(
          {int? id,
          int? fileId,
          int? pageNumber,
          String? type,
          String? data,
          Value<int?> color = const Value.absent(),
          double? opacity,
          double? strokeWidth,
          int? sortOrder,
          DateTime? createdAt,
          DateTime? modifiedAt}) =>
      Annotation(
        id: id ?? this.id,
        fileId: fileId ?? this.fileId,
        pageNumber: pageNumber ?? this.pageNumber,
        type: type ?? this.type,
        data: data ?? this.data,
        color: color.present ? color.value : this.color,
        opacity: opacity ?? this.opacity,
        strokeWidth: strokeWidth ?? this.strokeWidth,
        sortOrder: sortOrder ?? this.sortOrder,
        createdAt: createdAt ?? this.createdAt,
        modifiedAt: modifiedAt ?? this.modifiedAt,
      );
  Annotation copyWithCompanion(AnnotationsCompanion data) {
    return Annotation(
      id: data.id.present ? data.id.value : this.id,
      fileId: data.fileId.present ? data.fileId.value : this.fileId,
      pageNumber:
          data.pageNumber.present ? data.pageNumber.value : this.pageNumber,
      type: data.type.present ? data.type.value : this.type,
      data: data.data.present ? data.data.value : this.data,
      color: data.color.present ? data.color.value : this.color,
      opacity: data.opacity.present ? data.opacity.value : this.opacity,
      strokeWidth:
          data.strokeWidth.present ? data.strokeWidth.value : this.strokeWidth,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt:
          data.modifiedAt.present ? data.modifiedAt.value : this.modifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Annotation(')
          ..write('id: $id, ')
          ..write('fileId: $fileId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('type: $type, ')
          ..write('data: $data, ')
          ..write('color: $color, ')
          ..write('opacity: $opacity, ')
          ..write('strokeWidth: $strokeWidth, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fileId, pageNumber, type, data, color,
      opacity, strokeWidth, sortOrder, createdAt, modifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Annotation &&
          other.id == this.id &&
          other.fileId == this.fileId &&
          other.pageNumber == this.pageNumber &&
          other.type == this.type &&
          other.data == this.data &&
          other.color == this.color &&
          other.opacity == this.opacity &&
          other.strokeWidth == this.strokeWidth &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt);
}

class AnnotationsCompanion extends UpdateCompanion<Annotation> {
  final Value<int> id;
  final Value<int> fileId;
  final Value<int> pageNumber;
  final Value<String> type;
  final Value<String> data;
  final Value<int?> color;
  final Value<double> opacity;
  final Value<double> strokeWidth;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> modifiedAt;
  const AnnotationsCompanion({
    this.id = const Value.absent(),
    this.fileId = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.type = const Value.absent(),
    this.data = const Value.absent(),
    this.color = const Value.absent(),
    this.opacity = const Value.absent(),
    this.strokeWidth = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
  });
  AnnotationsCompanion.insert({
    this.id = const Value.absent(),
    required int fileId,
    required int pageNumber,
    required String type,
    required String data,
    this.color = const Value.absent(),
    this.opacity = const Value.absent(),
    this.strokeWidth = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
  })  : fileId = Value(fileId),
        pageNumber = Value(pageNumber),
        type = Value(type),
        data = Value(data);
  static Insertable<Annotation> custom({
    Expression<int>? id,
    Expression<int>? fileId,
    Expression<int>? pageNumber,
    Expression<String>? type,
    Expression<String>? data,
    Expression<int>? color,
    Expression<double>? opacity,
    Expression<double>? strokeWidth,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fileId != null) 'file_id': fileId,
      if (pageNumber != null) 'page_number': pageNumber,
      if (type != null) 'type': type,
      if (data != null) 'data': data,
      if (color != null) 'color': color,
      if (opacity != null) 'opacity': opacity,
      if (strokeWidth != null) 'stroke_width': strokeWidth,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
    });
  }

  AnnotationsCompanion copyWith(
      {Value<int>? id,
      Value<int>? fileId,
      Value<int>? pageNumber,
      Value<String>? type,
      Value<String>? data,
      Value<int?>? color,
      Value<double>? opacity,
      Value<double>? strokeWidth,
      Value<int>? sortOrder,
      Value<DateTime>? createdAt,
      Value<DateTime>? modifiedAt}) {
    return AnnotationsCompanion(
      id: id ?? this.id,
      fileId: fileId ?? this.fileId,
      pageNumber: pageNumber ?? this.pageNumber,
      type: type ?? this.type,
      data: data ?? this.data,
      color: color ?? this.color,
      opacity: opacity ?? this.opacity,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fileId.present) {
      map['file_id'] = Variable<int>(fileId.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (opacity.present) {
      map['opacity'] = Variable<double>(opacity.value);
    }
    if (strokeWidth.present) {
      map['stroke_width'] = Variable<double>(strokeWidth.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnnotationsCompanion(')
          ..write('id: $id, ')
          ..write('fileId: $fileId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('type: $type, ')
          ..write('data: $data, ')
          ..write('color: $color, ')
          ..write('opacity: $opacity, ')
          ..write('strokeWidth: $strokeWidth, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }
}

class $SignaturesTable extends Signatures
    with TableInfo<$SignaturesTable, Signature> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignaturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
      'label', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Signature'));
  static const VerificationMeta _imagePathMeta =
      const VerificationMeta('imagePath');
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
      'image_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [id, label, imagePath, type, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signatures';
  @override
  VerificationContext validateIntegrity(Insertable<Signature> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
          _labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    }
    if (data.containsKey('image_path')) {
      context.handle(_imagePathMeta,
          imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta));
    } else if (isInserting) {
      context.missing(_imagePathMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Signature map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Signature(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      label: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label'])!,
      imagePath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_path'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SignaturesTable createAlias(String alias) {
    return $SignaturesTable(attachedDatabase, alias);
  }
}

class Signature extends DataClass implements Insertable<Signature> {
  final int id;
  final String label;
  final String imagePath;
  final String type;
  final DateTime createdAt;
  const Signature(
      {required this.id,
      required this.label,
      required this.imagePath,
      required this.type,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['label'] = Variable<String>(label);
    map['image_path'] = Variable<String>(imagePath);
    map['type'] = Variable<String>(type);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SignaturesCompanion toCompanion(bool nullToAbsent) {
    return SignaturesCompanion(
      id: Value(id),
      label: Value(label),
      imagePath: Value(imagePath),
      type: Value(type),
      createdAt: Value(createdAt),
    );
  }

  factory Signature.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Signature(
      id: serializer.fromJson<int>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      imagePath: serializer.fromJson<String>(json['imagePath']),
      type: serializer.fromJson<String>(json['type']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'label': serializer.toJson<String>(label),
      'imagePath': serializer.toJson<String>(imagePath),
      'type': serializer.toJson<String>(type),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Signature copyWith(
          {int? id,
          String? label,
          String? imagePath,
          String? type,
          DateTime? createdAt}) =>
      Signature(
        id: id ?? this.id,
        label: label ?? this.label,
        imagePath: imagePath ?? this.imagePath,
        type: type ?? this.type,
        createdAt: createdAt ?? this.createdAt,
      );
  Signature copyWithCompanion(SignaturesCompanion data) {
    return Signature(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      type: data.type.present ? data.type.value : this.type,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Signature(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('imagePath: $imagePath, ')
          ..write('type: $type, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, label, imagePath, type, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Signature &&
          other.id == this.id &&
          other.label == this.label &&
          other.imagePath == this.imagePath &&
          other.type == this.type &&
          other.createdAt == this.createdAt);
}

class SignaturesCompanion extends UpdateCompanion<Signature> {
  final Value<int> id;
  final Value<String> label;
  final Value<String> imagePath;
  final Value<String> type;
  final Value<DateTime> createdAt;
  const SignaturesCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.type = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SignaturesCompanion.insert({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    required String imagePath,
    required String type,
    this.createdAt = const Value.absent(),
  })  : imagePath = Value(imagePath),
        type = Value(type);
  static Insertable<Signature> custom({
    Expression<int>? id,
    Expression<String>? label,
    Expression<String>? imagePath,
    Expression<String>? type,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (imagePath != null) 'image_path': imagePath,
      if (type != null) 'type': type,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SignaturesCompanion copyWith(
      {Value<int>? id,
      Value<String>? label,
      Value<String>? imagePath,
      Value<String>? type,
      Value<DateTime>? createdAt}) {
    return SignaturesCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      imagePath: imagePath ?? this.imagePath,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignaturesCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('imagePath: $imagePath, ')
          ..write('type: $type, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $RecycleBinEntriesTable extends RecycleBinEntries
    with TableInfo<$RecycleBinEntriesTable, RecycleBinEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecycleBinEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _originalPathMeta =
      const VerificationMeta('originalPath');
  @override
  late final GeneratedColumn<String> originalPath = GeneratedColumn<String>(
      'original_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sizeBytesMeta =
      const VerificationMeta('sizeBytes');
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
      'size_bytes', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, originalPath, name, sizeBytes, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recycle_bin_entries';
  @override
  VerificationContext validateIntegrity(Insertable<RecycleBinEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('original_path')) {
      context.handle(
          _originalPathMeta,
          originalPath.isAcceptableOrUnknown(
              data['original_path']!, _originalPathMeta));
    } else if (isInserting) {
      context.missing(_originalPathMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(_sizeBytesMeta,
          sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecycleBinEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecycleBinEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      originalPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}original_path'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      sizeBytes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}size_bytes'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at'])!,
    );
  }

  @override
  $RecycleBinEntriesTable createAlias(String alias) {
    return $RecycleBinEntriesTable(attachedDatabase, alias);
  }
}

class RecycleBinEntry extends DataClass implements Insertable<RecycleBinEntry> {
  final int id;
  final String originalPath;
  final String name;
  final int sizeBytes;
  final DateTime deletedAt;
  const RecycleBinEntry(
      {required this.id,
      required this.originalPath,
      required this.name,
      required this.sizeBytes,
      required this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['original_path'] = Variable<String>(originalPath);
    map['name'] = Variable<String>(name);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['deleted_at'] = Variable<DateTime>(deletedAt);
    return map;
  }

  RecycleBinEntriesCompanion toCompanion(bool nullToAbsent) {
    return RecycleBinEntriesCompanion(
      id: Value(id),
      originalPath: Value(originalPath),
      name: Value(name),
      sizeBytes: Value(sizeBytes),
      deletedAt: Value(deletedAt),
    );
  }

  factory RecycleBinEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecycleBinEntry(
      id: serializer.fromJson<int>(json['id']),
      originalPath: serializer.fromJson<String>(json['originalPath']),
      name: serializer.fromJson<String>(json['name']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      deletedAt: serializer.fromJson<DateTime>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'originalPath': serializer.toJson<String>(originalPath),
      'name': serializer.toJson<String>(name),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'deletedAt': serializer.toJson<DateTime>(deletedAt),
    };
  }

  RecycleBinEntry copyWith(
          {int? id,
          String? originalPath,
          String? name,
          int? sizeBytes,
          DateTime? deletedAt}) =>
      RecycleBinEntry(
        id: id ?? this.id,
        originalPath: originalPath ?? this.originalPath,
        name: name ?? this.name,
        sizeBytes: sizeBytes ?? this.sizeBytes,
        deletedAt: deletedAt ?? this.deletedAt,
      );
  RecycleBinEntry copyWithCompanion(RecycleBinEntriesCompanion data) {
    return RecycleBinEntry(
      id: data.id.present ? data.id.value : this.id,
      originalPath: data.originalPath.present
          ? data.originalPath.value
          : this.originalPath,
      name: data.name.present ? data.name.value : this.name,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecycleBinEntry(')
          ..write('id: $id, ')
          ..write('originalPath: $originalPath, ')
          ..write('name: $name, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, originalPath, name, sizeBytes, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecycleBinEntry &&
          other.id == this.id &&
          other.originalPath == this.originalPath &&
          other.name == this.name &&
          other.sizeBytes == this.sizeBytes &&
          other.deletedAt == this.deletedAt);
}

class RecycleBinEntriesCompanion extends UpdateCompanion<RecycleBinEntry> {
  final Value<int> id;
  final Value<String> originalPath;
  final Value<String> name;
  final Value<int> sizeBytes;
  final Value<DateTime> deletedAt;
  const RecycleBinEntriesCompanion({
    this.id = const Value.absent(),
    this.originalPath = const Value.absent(),
    this.name = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.deletedAt = const Value.absent(),
  });
  RecycleBinEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String originalPath,
    required String name,
    this.sizeBytes = const Value.absent(),
    this.deletedAt = const Value.absent(),
  })  : originalPath = Value(originalPath),
        name = Value(name);
  static Insertable<RecycleBinEntry> custom({
    Expression<int>? id,
    Expression<String>? originalPath,
    Expression<String>? name,
    Expression<int>? sizeBytes,
    Expression<DateTime>? deletedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (originalPath != null) 'original_path': originalPath,
      if (name != null) 'name': name,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (deletedAt != null) 'deleted_at': deletedAt,
    });
  }

  RecycleBinEntriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? originalPath,
      Value<String>? name,
      Value<int>? sizeBytes,
      Value<DateTime>? deletedAt}) {
    return RecycleBinEntriesCompanion(
      id: id ?? this.id,
      originalPath: originalPath ?? this.originalPath,
      name: name ?? this.name,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (originalPath.present) {
      map['original_path'] = Variable<String>(originalPath.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecycleBinEntriesCompanion(')
          ..write('id: $id, ')
          ..write('originalPath: $originalPath, ')
          ..write('name: $name, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }
}

class $OperationHistoryTable extends OperationHistory
    with TableInfo<$OperationHistoryTable, OperationHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OperationHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _operationTypeMeta =
      const VerificationMeta('operationType');
  @override
  late final GeneratedColumn<String> operationType = GeneratedColumn<String>(
      'operation_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _successMeta =
      const VerificationMeta('success');
  @override
  late final GeneratedColumn<bool> success = GeneratedColumn<bool>(
      'success', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("success" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _durationMsMeta =
      const VerificationMeta('durationMs');
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
      'duration_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _inputInfoMeta =
      const VerificationMeta('inputInfo');
  @override
  late final GeneratedColumn<String> inputInfo = GeneratedColumn<String>(
      'input_info', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _outputInfoMeta =
      const VerificationMeta('outputInfo');
  @override
  late final GeneratedColumn<String> outputInfo = GeneratedColumn<String>(
      'output_info', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _performedAtMeta =
      const VerificationMeta('performedAt');
  @override
  late final GeneratedColumn<DateTime> performedAt = GeneratedColumn<DateTime>(
      'performed_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        operationType,
        success,
        durationMs,
        inputInfo,
        outputInfo,
        performedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'operation_history';
  @override
  VerificationContext validateIntegrity(
      Insertable<OperationHistoryData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('operation_type')) {
      context.handle(
          _operationTypeMeta,
          operationType.isAcceptableOrUnknown(
              data['operation_type']!, _operationTypeMeta));
    } else if (isInserting) {
      context.missing(_operationTypeMeta);
    }
    if (data.containsKey('success')) {
      context.handle(_successMeta,
          success.isAcceptableOrUnknown(data['success']!, _successMeta));
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
          _durationMsMeta,
          durationMs.isAcceptableOrUnknown(
              data['duration_ms']!, _durationMsMeta));
    }
    if (data.containsKey('input_info')) {
      context.handle(_inputInfoMeta,
          inputInfo.isAcceptableOrUnknown(data['input_info']!, _inputInfoMeta));
    }
    if (data.containsKey('output_info')) {
      context.handle(
          _outputInfoMeta,
          outputInfo.isAcceptableOrUnknown(
              data['output_info']!, _outputInfoMeta));
    }
    if (data.containsKey('performed_at')) {
      context.handle(
          _performedAtMeta,
          performedAt.isAcceptableOrUnknown(
              data['performed_at']!, _performedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OperationHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OperationHistoryData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      operationType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation_type'])!,
      success: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}success'])!,
      durationMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration_ms']),
      inputInfo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}input_info']),
      outputInfo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}output_info']),
      performedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}performed_at'])!,
    );
  }

  @override
  $OperationHistoryTable createAlias(String alias) {
    return $OperationHistoryTable(attachedDatabase, alias);
  }
}

class OperationHistoryData extends DataClass
    implements Insertable<OperationHistoryData> {
  final int id;
  final String operationType;
  final bool success;
  final int? durationMs;
  final String? inputInfo;
  final String? outputInfo;
  final DateTime performedAt;
  const OperationHistoryData(
      {required this.id,
      required this.operationType,
      required this.success,
      this.durationMs,
      this.inputInfo,
      this.outputInfo,
      required this.performedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['operation_type'] = Variable<String>(operationType);
    map['success'] = Variable<bool>(success);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || inputInfo != null) {
      map['input_info'] = Variable<String>(inputInfo);
    }
    if (!nullToAbsent || outputInfo != null) {
      map['output_info'] = Variable<String>(outputInfo);
    }
    map['performed_at'] = Variable<DateTime>(performedAt);
    return map;
  }

  OperationHistoryCompanion toCompanion(bool nullToAbsent) {
    return OperationHistoryCompanion(
      id: Value(id),
      operationType: Value(operationType),
      success: Value(success),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      inputInfo: inputInfo == null && nullToAbsent
          ? const Value.absent()
          : Value(inputInfo),
      outputInfo: outputInfo == null && nullToAbsent
          ? const Value.absent()
          : Value(outputInfo),
      performedAt: Value(performedAt),
    );
  }

  factory OperationHistoryData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OperationHistoryData(
      id: serializer.fromJson<int>(json['id']),
      operationType: serializer.fromJson<String>(json['operationType']),
      success: serializer.fromJson<bool>(json['success']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      inputInfo: serializer.fromJson<String?>(json['inputInfo']),
      outputInfo: serializer.fromJson<String?>(json['outputInfo']),
      performedAt: serializer.fromJson<DateTime>(json['performedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'operationType': serializer.toJson<String>(operationType),
      'success': serializer.toJson<bool>(success),
      'durationMs': serializer.toJson<int?>(durationMs),
      'inputInfo': serializer.toJson<String?>(inputInfo),
      'outputInfo': serializer.toJson<String?>(outputInfo),
      'performedAt': serializer.toJson<DateTime>(performedAt),
    };
  }

  OperationHistoryData copyWith(
          {int? id,
          String? operationType,
          bool? success,
          Value<int?> durationMs = const Value.absent(),
          Value<String?> inputInfo = const Value.absent(),
          Value<String?> outputInfo = const Value.absent(),
          DateTime? performedAt}) =>
      OperationHistoryData(
        id: id ?? this.id,
        operationType: operationType ?? this.operationType,
        success: success ?? this.success,
        durationMs: durationMs.present ? durationMs.value : this.durationMs,
        inputInfo: inputInfo.present ? inputInfo.value : this.inputInfo,
        outputInfo: outputInfo.present ? outputInfo.value : this.outputInfo,
        performedAt: performedAt ?? this.performedAt,
      );
  OperationHistoryData copyWithCompanion(OperationHistoryCompanion data) {
    return OperationHistoryData(
      id: data.id.present ? data.id.value : this.id,
      operationType: data.operationType.present
          ? data.operationType.value
          : this.operationType,
      success: data.success.present ? data.success.value : this.success,
      durationMs:
          data.durationMs.present ? data.durationMs.value : this.durationMs,
      inputInfo: data.inputInfo.present ? data.inputInfo.value : this.inputInfo,
      outputInfo:
          data.outputInfo.present ? data.outputInfo.value : this.outputInfo,
      performedAt:
          data.performedAt.present ? data.performedAt.value : this.performedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OperationHistoryData(')
          ..write('id: $id, ')
          ..write('operationType: $operationType, ')
          ..write('success: $success, ')
          ..write('durationMs: $durationMs, ')
          ..write('inputInfo: $inputInfo, ')
          ..write('outputInfo: $outputInfo, ')
          ..write('performedAt: $performedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, operationType, success, durationMs,
      inputInfo, outputInfo, performedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OperationHistoryData &&
          other.id == this.id &&
          other.operationType == this.operationType &&
          other.success == this.success &&
          other.durationMs == this.durationMs &&
          other.inputInfo == this.inputInfo &&
          other.outputInfo == this.outputInfo &&
          other.performedAt == this.performedAt);
}

class OperationHistoryCompanion extends UpdateCompanion<OperationHistoryData> {
  final Value<int> id;
  final Value<String> operationType;
  final Value<bool> success;
  final Value<int?> durationMs;
  final Value<String?> inputInfo;
  final Value<String?> outputInfo;
  final Value<DateTime> performedAt;
  const OperationHistoryCompanion({
    this.id = const Value.absent(),
    this.operationType = const Value.absent(),
    this.success = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.inputInfo = const Value.absent(),
    this.outputInfo = const Value.absent(),
    this.performedAt = const Value.absent(),
  });
  OperationHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String operationType,
    this.success = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.inputInfo = const Value.absent(),
    this.outputInfo = const Value.absent(),
    this.performedAt = const Value.absent(),
  }) : operationType = Value(operationType);
  static Insertable<OperationHistoryData> custom({
    Expression<int>? id,
    Expression<String>? operationType,
    Expression<bool>? success,
    Expression<int>? durationMs,
    Expression<String>? inputInfo,
    Expression<String>? outputInfo,
    Expression<DateTime>? performedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operationType != null) 'operation_type': operationType,
      if (success != null) 'success': success,
      if (durationMs != null) 'duration_ms': durationMs,
      if (inputInfo != null) 'input_info': inputInfo,
      if (outputInfo != null) 'output_info': outputInfo,
      if (performedAt != null) 'performed_at': performedAt,
    });
  }

  OperationHistoryCompanion copyWith(
      {Value<int>? id,
      Value<String>? operationType,
      Value<bool>? success,
      Value<int?>? durationMs,
      Value<String?>? inputInfo,
      Value<String?>? outputInfo,
      Value<DateTime>? performedAt}) {
    return OperationHistoryCompanion(
      id: id ?? this.id,
      operationType: operationType ?? this.operationType,
      success: success ?? this.success,
      durationMs: durationMs ?? this.durationMs,
      inputInfo: inputInfo ?? this.inputInfo,
      outputInfo: outputInfo ?? this.outputInfo,
      performedAt: performedAt ?? this.performedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (operationType.present) {
      map['operation_type'] = Variable<String>(operationType.value);
    }
    if (success.present) {
      map['success'] = Variable<bool>(success.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (inputInfo.present) {
      map['input_info'] = Variable<String>(inputInfo.value);
    }
    if (outputInfo.present) {
      map['output_info'] = Variable<String>(outputInfo.value);
    }
    if (performedAt.present) {
      map['performed_at'] = Variable<DateTime>(performedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OperationHistoryCompanion(')
          ..write('id: $id, ')
          ..write('operationType: $operationType, ')
          ..write('success: $success, ')
          ..write('durationMs: $durationMs, ')
          ..write('inputInfo: $inputInfo, ')
          ..write('outputInfo: $outputInfo, ')
          ..write('performedAt: $performedAt')
          ..write(')'))
        .toString();
  }
}

class $RecentSearchesTable extends RecentSearches
    with TableInfo<$RecentSearchesTable, RecentSearche> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentSearchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _queryMeta = const VerificationMeta('query');
  @override
  late final GeneratedColumn<String> query = GeneratedColumn<String>(
      'query', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _resultCountMeta =
      const VerificationMeta('resultCount');
  @override
  late final GeneratedColumn<int> resultCount = GeneratedColumn<int>(
      'result_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _searchedAtMeta =
      const VerificationMeta('searchedAt');
  @override
  late final GeneratedColumn<DateTime> searchedAt = GeneratedColumn<DateTime>(
      'searched_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [id, query, resultCount, searchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_searches';
  @override
  VerificationContext validateIntegrity(Insertable<RecentSearche> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('query')) {
      context.handle(
          _queryMeta, query.isAcceptableOrUnknown(data['query']!, _queryMeta));
    } else if (isInserting) {
      context.missing(_queryMeta);
    }
    if (data.containsKey('result_count')) {
      context.handle(
          _resultCountMeta,
          resultCount.isAcceptableOrUnknown(
              data['result_count']!, _resultCountMeta));
    }
    if (data.containsKey('searched_at')) {
      context.handle(
          _searchedAtMeta,
          searchedAt.isAcceptableOrUnknown(
              data['searched_at']!, _searchedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecentSearche map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentSearche(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      query: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}query'])!,
      resultCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}result_count'])!,
      searchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}searched_at'])!,
    );
  }

  @override
  $RecentSearchesTable createAlias(String alias) {
    return $RecentSearchesTable(attachedDatabase, alias);
  }
}

class RecentSearche extends DataClass implements Insertable<RecentSearche> {
  final int id;
  final String query;
  final int resultCount;
  final DateTime searchedAt;
  const RecentSearche(
      {required this.id,
      required this.query,
      required this.resultCount,
      required this.searchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['query'] = Variable<String>(query);
    map['result_count'] = Variable<int>(resultCount);
    map['searched_at'] = Variable<DateTime>(searchedAt);
    return map;
  }

  RecentSearchesCompanion toCompanion(bool nullToAbsent) {
    return RecentSearchesCompanion(
      id: Value(id),
      query: Value(query),
      resultCount: Value(resultCount),
      searchedAt: Value(searchedAt),
    );
  }

  factory RecentSearche.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentSearche(
      id: serializer.fromJson<int>(json['id']),
      query: serializer.fromJson<String>(json['query']),
      resultCount: serializer.fromJson<int>(json['resultCount']),
      searchedAt: serializer.fromJson<DateTime>(json['searchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'query': serializer.toJson<String>(query),
      'resultCount': serializer.toJson<int>(resultCount),
      'searchedAt': serializer.toJson<DateTime>(searchedAt),
    };
  }

  RecentSearche copyWith(
          {int? id, String? query, int? resultCount, DateTime? searchedAt}) =>
      RecentSearche(
        id: id ?? this.id,
        query: query ?? this.query,
        resultCount: resultCount ?? this.resultCount,
        searchedAt: searchedAt ?? this.searchedAt,
      );
  RecentSearche copyWithCompanion(RecentSearchesCompanion data) {
    return RecentSearche(
      id: data.id.present ? data.id.value : this.id,
      query: data.query.present ? data.query.value : this.query,
      resultCount:
          data.resultCount.present ? data.resultCount.value : this.resultCount,
      searchedAt:
          data.searchedAt.present ? data.searchedAt.value : this.searchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentSearche(')
          ..write('id: $id, ')
          ..write('query: $query, ')
          ..write('resultCount: $resultCount, ')
          ..write('searchedAt: $searchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, query, resultCount, searchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentSearche &&
          other.id == this.id &&
          other.query == this.query &&
          other.resultCount == this.resultCount &&
          other.searchedAt == this.searchedAt);
}

class RecentSearchesCompanion extends UpdateCompanion<RecentSearche> {
  final Value<int> id;
  final Value<String> query;
  final Value<int> resultCount;
  final Value<DateTime> searchedAt;
  const RecentSearchesCompanion({
    this.id = const Value.absent(),
    this.query = const Value.absent(),
    this.resultCount = const Value.absent(),
    this.searchedAt = const Value.absent(),
  });
  RecentSearchesCompanion.insert({
    this.id = const Value.absent(),
    required String query,
    this.resultCount = const Value.absent(),
    this.searchedAt = const Value.absent(),
  }) : query = Value(query);
  static Insertable<RecentSearche> custom({
    Expression<int>? id,
    Expression<String>? query,
    Expression<int>? resultCount,
    Expression<DateTime>? searchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (query != null) 'query': query,
      if (resultCount != null) 'result_count': resultCount,
      if (searchedAt != null) 'searched_at': searchedAt,
    });
  }

  RecentSearchesCompanion copyWith(
      {Value<int>? id,
      Value<String>? query,
      Value<int>? resultCount,
      Value<DateTime>? searchedAt}) {
    return RecentSearchesCompanion(
      id: id ?? this.id,
      query: query ?? this.query,
      resultCount: resultCount ?? this.resultCount,
      searchedAt: searchedAt ?? this.searchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (query.present) {
      map['query'] = Variable<String>(query.value);
    }
    if (resultCount.present) {
      map['result_count'] = Variable<int>(resultCount.value);
    }
    if (searchedAt.present) {
      map['searched_at'] = Variable<DateTime>(searchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentSearchesCompanion(')
          ..write('id: $id, ')
          ..write('query: $query, ')
          ..write('resultCount: $resultCount, ')
          ..write('searchedAt: $searchedAt')
          ..write(')'))
        .toString();
  }
}

class $AnalyticsEntriesTable extends AnalyticsEntries
    with TableInfo<$AnalyticsEntriesTable, AnalyticsEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnalyticsEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _eventNameMeta =
      const VerificationMeta('eventName');
  @override
  late final GeneratedColumn<String> eventName = GeneratedColumn<String>(
      'event_name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 60),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _propertiesMeta =
      const VerificationMeta('properties');
  @override
  late final GeneratedColumn<String> properties = GeneratedColumn<String>(
      'properties', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _sessionIdMeta =
      const VerificationMeta('sessionId');
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
      'session_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, eventName, properties, timestamp, sessionId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'analytics_entries';
  @override
  VerificationContext validateIntegrity(Insertable<AnalyticsEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event_name')) {
      context.handle(_eventNameMeta,
          eventName.isAcceptableOrUnknown(data['event_name']!, _eventNameMeta));
    } else if (isInserting) {
      context.missing(_eventNameMeta);
    }
    if (data.containsKey('properties')) {
      context.handle(
          _propertiesMeta,
          properties.isAcceptableOrUnknown(
              data['properties']!, _propertiesMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(_sessionIdMeta,
          sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnalyticsEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnalyticsEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      eventName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}event_name'])!,
      properties: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}properties'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
      sessionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}session_id']),
    );
  }

  @override
  $AnalyticsEntriesTable createAlias(String alias) {
    return $AnalyticsEntriesTable(attachedDatabase, alias);
  }
}

class AnalyticsEntry extends DataClass implements Insertable<AnalyticsEntry> {
  final int id;
  final String eventName;
  final String properties;
  final DateTime timestamp;
  final String? sessionId;
  const AnalyticsEntry(
      {required this.id,
      required this.eventName,
      required this.properties,
      required this.timestamp,
      this.sessionId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event_name'] = Variable<String>(eventName);
    map['properties'] = Variable<String>(properties);
    map['timestamp'] = Variable<DateTime>(timestamp);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    return map;
  }

  AnalyticsEntriesCompanion toCompanion(bool nullToAbsent) {
    return AnalyticsEntriesCompanion(
      id: Value(id),
      eventName: Value(eventName),
      properties: Value(properties),
      timestamp: Value(timestamp),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
    );
  }

  factory AnalyticsEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnalyticsEntry(
      id: serializer.fromJson<int>(json['id']),
      eventName: serializer.fromJson<String>(json['eventName']),
      properties: serializer.fromJson<String>(json['properties']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'eventName': serializer.toJson<String>(eventName),
      'properties': serializer.toJson<String>(properties),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'sessionId': serializer.toJson<String?>(sessionId),
    };
  }

  AnalyticsEntry copyWith(
          {int? id,
          String? eventName,
          String? properties,
          DateTime? timestamp,
          Value<String?> sessionId = const Value.absent()}) =>
      AnalyticsEntry(
        id: id ?? this.id,
        eventName: eventName ?? this.eventName,
        properties: properties ?? this.properties,
        timestamp: timestamp ?? this.timestamp,
        sessionId: sessionId.present ? sessionId.value : this.sessionId,
      );
  AnalyticsEntry copyWithCompanion(AnalyticsEntriesCompanion data) {
    return AnalyticsEntry(
      id: data.id.present ? data.id.value : this.id,
      eventName: data.eventName.present ? data.eventName.value : this.eventName,
      properties:
          data.properties.present ? data.properties.value : this.properties,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnalyticsEntry(')
          ..write('id: $id, ')
          ..write('eventName: $eventName, ')
          ..write('properties: $properties, ')
          ..write('timestamp: $timestamp, ')
          ..write('sessionId: $sessionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, eventName, properties, timestamp, sessionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnalyticsEntry &&
          other.id == this.id &&
          other.eventName == this.eventName &&
          other.properties == this.properties &&
          other.timestamp == this.timestamp &&
          other.sessionId == this.sessionId);
}

class AnalyticsEntriesCompanion extends UpdateCompanion<AnalyticsEntry> {
  final Value<int> id;
  final Value<String> eventName;
  final Value<String> properties;
  final Value<DateTime> timestamp;
  final Value<String?> sessionId;
  const AnalyticsEntriesCompanion({
    this.id = const Value.absent(),
    this.eventName = const Value.absent(),
    this.properties = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.sessionId = const Value.absent(),
  });
  AnalyticsEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String eventName,
    this.properties = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.sessionId = const Value.absent(),
  }) : eventName = Value(eventName);
  static Insertable<AnalyticsEntry> custom({
    Expression<int>? id,
    Expression<String>? eventName,
    Expression<String>? properties,
    Expression<DateTime>? timestamp,
    Expression<String>? sessionId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventName != null) 'event_name': eventName,
      if (properties != null) 'properties': properties,
      if (timestamp != null) 'timestamp': timestamp,
      if (sessionId != null) 'session_id': sessionId,
    });
  }

  AnalyticsEntriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? eventName,
      Value<String>? properties,
      Value<DateTime>? timestamp,
      Value<String?>? sessionId}) {
    return AnalyticsEntriesCompanion(
      id: id ?? this.id,
      eventName: eventName ?? this.eventName,
      properties: properties ?? this.properties,
      timestamp: timestamp ?? this.timestamp,
      sessionId: sessionId ?? this.sessionId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eventName.present) {
      map['event_name'] = Variable<String>(eventName.value);
    }
    if (properties.present) {
      map['properties'] = Variable<String>(properties.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnalyticsEntriesCompanion(')
          ..write('id: $id, ')
          ..write('eventName: $eventName, ')
          ..write('properties: $properties, ')
          ..write('timestamp: $timestamp, ')
          ..write('sessionId: $sessionId')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FileEntriesTable fileEntries = $FileEntriesTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $AnnotationsTable annotations = $AnnotationsTable(this);
  late final $SignaturesTable signatures = $SignaturesTable(this);
  late final $RecycleBinEntriesTable recycleBinEntries =
      $RecycleBinEntriesTable(this);
  late final $OperationHistoryTable operationHistory =
      $OperationHistoryTable(this);
  late final $RecentSearchesTable recentSearches = $RecentSearchesTable(this);
  late final $AnalyticsEntriesTable analyticsEntries =
      $AnalyticsEntriesTable(this);
  late final FileDao fileDao = FileDao(this as AppDatabase);
  late final BookmarkDao bookmarkDao = BookmarkDao(this as AppDatabase);
  late final OperationHistoryDao operationHistoryDao =
      OperationHistoryDao(this as AppDatabase);
  late final RecycleBinDao recycleBinDao = RecycleBinDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        fileEntries,
        bookmarks,
        annotations,
        signatures,
        recycleBinEntries,
        operationHistory,
        recentSearches,
        analyticsEntries
      ];
}

typedef $$FileEntriesTableCreateCompanionBuilder = FileEntriesCompanion
    Function({
  Value<int> id,
  required String path,
  required String name,
  Value<String> extension,
  Value<int> sizeBytes,
  Value<int?> pageCount,
  Value<bool> isEncrypted,
  Value<bool> isFavorite,
  Value<String?> thumbnailPath,
  Value<DateTime> createdAt,
  Value<DateTime> modifiedAt,
  Value<DateTime?> lastOpenedAt,
  Value<int> viewCount,
});
typedef $$FileEntriesTableUpdateCompanionBuilder = FileEntriesCompanion
    Function({
  Value<int> id,
  Value<String> path,
  Value<String> name,
  Value<String> extension,
  Value<int> sizeBytes,
  Value<int?> pageCount,
  Value<bool> isEncrypted,
  Value<bool> isFavorite,
  Value<String?> thumbnailPath,
  Value<DateTime> createdAt,
  Value<DateTime> modifiedAt,
  Value<DateTime?> lastOpenedAt,
  Value<int> viewCount,
});

class $$FileEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FileEntriesTable,
    FileEntry,
    $$FileEntriesTableFilterComposer,
    $$FileEntriesTableOrderingComposer,
    $$FileEntriesTableCreateCompanionBuilder,
    $$FileEntriesTableUpdateCompanionBuilder> {
  $$FileEntriesTableTableManager(_$AppDatabase db, $FileEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$FileEntriesTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$FileEntriesTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> path = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> extension = const Value.absent(),
            Value<int> sizeBytes = const Value.absent(),
            Value<int?> pageCount = const Value.absent(),
            Value<bool> isEncrypted = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<String?> thumbnailPath = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> modifiedAt = const Value.absent(),
            Value<DateTime?> lastOpenedAt = const Value.absent(),
            Value<int> viewCount = const Value.absent(),
          }) =>
              FileEntriesCompanion(
            id: id,
            path: path,
            name: name,
            extension: extension,
            sizeBytes: sizeBytes,
            pageCount: pageCount,
            isEncrypted: isEncrypted,
            isFavorite: isFavorite,
            thumbnailPath: thumbnailPath,
            createdAt: createdAt,
            modifiedAt: modifiedAt,
            lastOpenedAt: lastOpenedAt,
            viewCount: viewCount,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String path,
            required String name,
            Value<String> extension = const Value.absent(),
            Value<int> sizeBytes = const Value.absent(),
            Value<int?> pageCount = const Value.absent(),
            Value<bool> isEncrypted = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<String?> thumbnailPath = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> modifiedAt = const Value.absent(),
            Value<DateTime?> lastOpenedAt = const Value.absent(),
            Value<int> viewCount = const Value.absent(),
          }) =>
              FileEntriesCompanion.insert(
            id: id,
            path: path,
            name: name,
            extension: extension,
            sizeBytes: sizeBytes,
            pageCount: pageCount,
            isEncrypted: isEncrypted,
            isFavorite: isFavorite,
            thumbnailPath: thumbnailPath,
            createdAt: createdAt,
            modifiedAt: modifiedAt,
            lastOpenedAt: lastOpenedAt,
            viewCount: viewCount,
          ),
        ));
}

class $$FileEntriesTableFilterComposer
    extends FilterComposer<_$AppDatabase, $FileEntriesTable> {
  $$FileEntriesTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get path => $state.composableBuilder(
      column: $state.table.path,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get extension => $state.composableBuilder(
      column: $state.table.extension,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get sizeBytes => $state.composableBuilder(
      column: $state.table.sizeBytes,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get pageCount => $state.composableBuilder(
      column: $state.table.pageCount,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isEncrypted => $state.composableBuilder(
      column: $state.table.isEncrypted,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isFavorite => $state.composableBuilder(
      column: $state.table.isFavorite,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get thumbnailPath => $state.composableBuilder(
      column: $state.table.thumbnailPath,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get modifiedAt => $state.composableBuilder(
      column: $state.table.modifiedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get lastOpenedAt => $state.composableBuilder(
      column: $state.table.lastOpenedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get viewCount => $state.composableBuilder(
      column: $state.table.viewCount,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ComposableFilter bookmarksRefs(
      ComposableFilter Function($$BookmarksTableFilterComposer f) f) {
    final $$BookmarksTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $state.db.bookmarks,
        getReferencedColumn: (t) => t.fileId,
        builder: (joinBuilder, parentComposers) =>
            $$BookmarksTableFilterComposer(ComposerState(
                $state.db, $state.db.bookmarks, joinBuilder, parentComposers)));
    return f(composer);
  }

  ComposableFilter annotationsRefs(
      ComposableFilter Function($$AnnotationsTableFilterComposer f) f) {
    final $$AnnotationsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $state.db.annotations,
        getReferencedColumn: (t) => t.fileId,
        builder: (joinBuilder, parentComposers) =>
            $$AnnotationsTableFilterComposer(ComposerState($state.db,
                $state.db.annotations, joinBuilder, parentComposers)));
    return f(composer);
  }
}

class $$FileEntriesTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $FileEntriesTable> {
  $$FileEntriesTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get path => $state.composableBuilder(
      column: $state.table.path,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get extension => $state.composableBuilder(
      column: $state.table.extension,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get sizeBytes => $state.composableBuilder(
      column: $state.table.sizeBytes,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get pageCount => $state.composableBuilder(
      column: $state.table.pageCount,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isEncrypted => $state.composableBuilder(
      column: $state.table.isEncrypted,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isFavorite => $state.composableBuilder(
      column: $state.table.isFavorite,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get thumbnailPath => $state.composableBuilder(
      column: $state.table.thumbnailPath,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get modifiedAt => $state.composableBuilder(
      column: $state.table.modifiedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get lastOpenedAt => $state.composableBuilder(
      column: $state.table.lastOpenedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get viewCount => $state.composableBuilder(
      column: $state.table.viewCount,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  required int fileId,
  required int pageNumber,
  Value<String?> label,
  Value<DateTime> createdAt,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  Value<int> fileId,
  Value<int> pageNumber,
  Value<String?> label,
  Value<DateTime> createdAt,
});

class $$BookmarksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BookmarksTable,
    Bookmark,
    $$BookmarksTableFilterComposer,
    $$BookmarksTableOrderingComposer,
    $$BookmarksTableCreateCompanionBuilder,
    $$BookmarksTableUpdateCompanionBuilder> {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$BookmarksTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$BookmarksTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> fileId = const Value.absent(),
            Value<int> pageNumber = const Value.absent(),
            Value<String?> label = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              BookmarksCompanion(
            id: id,
            fileId: fileId,
            pageNumber: pageNumber,
            label: label,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int fileId,
            required int pageNumber,
            Value<String?> label = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              BookmarksCompanion.insert(
            id: id,
            fileId: fileId,
            pageNumber: pageNumber,
            label: label,
            createdAt: createdAt,
          ),
        ));
}

class $$BookmarksTableFilterComposer
    extends FilterComposer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get pageNumber => $state.composableBuilder(
      column: $state.table.pageNumber,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get label => $state.composableBuilder(
      column: $state.table.label,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$FileEntriesTableFilterComposer get fileId {
    final $$FileEntriesTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fileId,
        referencedTable: $state.db.fileEntries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$FileEntriesTableFilterComposer(ComposerState($state.db,
                $state.db.fileEntries, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$BookmarksTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get pageNumber => $state.composableBuilder(
      column: $state.table.pageNumber,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get label => $state.composableBuilder(
      column: $state.table.label,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$FileEntriesTableOrderingComposer get fileId {
    final $$FileEntriesTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fileId,
        referencedTable: $state.db.fileEntries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$FileEntriesTableOrderingComposer(ComposerState($state.db,
                $state.db.fileEntries, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$AnnotationsTableCreateCompanionBuilder = AnnotationsCompanion
    Function({
  Value<int> id,
  required int fileId,
  required int pageNumber,
  required String type,
  required String data,
  Value<int?> color,
  Value<double> opacity,
  Value<double> strokeWidth,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
  Value<DateTime> modifiedAt,
});
typedef $$AnnotationsTableUpdateCompanionBuilder = AnnotationsCompanion
    Function({
  Value<int> id,
  Value<int> fileId,
  Value<int> pageNumber,
  Value<String> type,
  Value<String> data,
  Value<int?> color,
  Value<double> opacity,
  Value<double> strokeWidth,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
  Value<DateTime> modifiedAt,
});

class $$AnnotationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AnnotationsTable,
    Annotation,
    $$AnnotationsTableFilterComposer,
    $$AnnotationsTableOrderingComposer,
    $$AnnotationsTableCreateCompanionBuilder,
    $$AnnotationsTableUpdateCompanionBuilder> {
  $$AnnotationsTableTableManager(_$AppDatabase db, $AnnotationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$AnnotationsTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$AnnotationsTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> fileId = const Value.absent(),
            Value<int> pageNumber = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> data = const Value.absent(),
            Value<int?> color = const Value.absent(),
            Value<double> opacity = const Value.absent(),
            Value<double> strokeWidth = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> modifiedAt = const Value.absent(),
          }) =>
              AnnotationsCompanion(
            id: id,
            fileId: fileId,
            pageNumber: pageNumber,
            type: type,
            data: data,
            color: color,
            opacity: opacity,
            strokeWidth: strokeWidth,
            sortOrder: sortOrder,
            createdAt: createdAt,
            modifiedAt: modifiedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int fileId,
            required int pageNumber,
            required String type,
            required String data,
            Value<int?> color = const Value.absent(),
            Value<double> opacity = const Value.absent(),
            Value<double> strokeWidth = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> modifiedAt = const Value.absent(),
          }) =>
              AnnotationsCompanion.insert(
            id: id,
            fileId: fileId,
            pageNumber: pageNumber,
            type: type,
            data: data,
            color: color,
            opacity: opacity,
            strokeWidth: strokeWidth,
            sortOrder: sortOrder,
            createdAt: createdAt,
            modifiedAt: modifiedAt,
          ),
        ));
}

class $$AnnotationsTableFilterComposer
    extends FilterComposer<_$AppDatabase, $AnnotationsTable> {
  $$AnnotationsTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get pageNumber => $state.composableBuilder(
      column: $state.table.pageNumber,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get type => $state.composableBuilder(
      column: $state.table.type,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get data => $state.composableBuilder(
      column: $state.table.data,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get color => $state.composableBuilder(
      column: $state.table.color,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get opacity => $state.composableBuilder(
      column: $state.table.opacity,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get strokeWidth => $state.composableBuilder(
      column: $state.table.strokeWidth,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get sortOrder => $state.composableBuilder(
      column: $state.table.sortOrder,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get modifiedAt => $state.composableBuilder(
      column: $state.table.modifiedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$FileEntriesTableFilterComposer get fileId {
    final $$FileEntriesTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fileId,
        referencedTable: $state.db.fileEntries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$FileEntriesTableFilterComposer(ComposerState($state.db,
                $state.db.fileEntries, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$AnnotationsTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $AnnotationsTable> {
  $$AnnotationsTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get pageNumber => $state.composableBuilder(
      column: $state.table.pageNumber,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get type => $state.composableBuilder(
      column: $state.table.type,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get data => $state.composableBuilder(
      column: $state.table.data,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get color => $state.composableBuilder(
      column: $state.table.color,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get opacity => $state.composableBuilder(
      column: $state.table.opacity,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get strokeWidth => $state.composableBuilder(
      column: $state.table.strokeWidth,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get sortOrder => $state.composableBuilder(
      column: $state.table.sortOrder,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get modifiedAt => $state.composableBuilder(
      column: $state.table.modifiedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$FileEntriesTableOrderingComposer get fileId {
    final $$FileEntriesTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fileId,
        referencedTable: $state.db.fileEntries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$FileEntriesTableOrderingComposer(ComposerState($state.db,
                $state.db.fileEntries, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$SignaturesTableCreateCompanionBuilder = SignaturesCompanion Function({
  Value<int> id,
  Value<String> label,
  required String imagePath,
  required String type,
  Value<DateTime> createdAt,
});
typedef $$SignaturesTableUpdateCompanionBuilder = SignaturesCompanion Function({
  Value<int> id,
  Value<String> label,
  Value<String> imagePath,
  Value<String> type,
  Value<DateTime> createdAt,
});

class $$SignaturesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SignaturesTable,
    Signature,
    $$SignaturesTableFilterComposer,
    $$SignaturesTableOrderingComposer,
    $$SignaturesTableCreateCompanionBuilder,
    $$SignaturesTableUpdateCompanionBuilder> {
  $$SignaturesTableTableManager(_$AppDatabase db, $SignaturesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$SignaturesTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$SignaturesTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> label = const Value.absent(),
            Value<String> imagePath = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              SignaturesCompanion(
            id: id,
            label: label,
            imagePath: imagePath,
            type: type,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> label = const Value.absent(),
            required String imagePath,
            required String type,
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              SignaturesCompanion.insert(
            id: id,
            label: label,
            imagePath: imagePath,
            type: type,
            createdAt: createdAt,
          ),
        ));
}

class $$SignaturesTableFilterComposer
    extends FilterComposer<_$AppDatabase, $SignaturesTable> {
  $$SignaturesTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get label => $state.composableBuilder(
      column: $state.table.label,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get imagePath => $state.composableBuilder(
      column: $state.table.imagePath,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get type => $state.composableBuilder(
      column: $state.table.type,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));
}

class $$SignaturesTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $SignaturesTable> {
  $$SignaturesTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get label => $state.composableBuilder(
      column: $state.table.label,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get imagePath => $state.composableBuilder(
      column: $state.table.imagePath,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get type => $state.composableBuilder(
      column: $state.table.type,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$RecycleBinEntriesTableCreateCompanionBuilder
    = RecycleBinEntriesCompanion Function({
  Value<int> id,
  required String originalPath,
  required String name,
  Value<int> sizeBytes,
  Value<DateTime> deletedAt,
});
typedef $$RecycleBinEntriesTableUpdateCompanionBuilder
    = RecycleBinEntriesCompanion Function({
  Value<int> id,
  Value<String> originalPath,
  Value<String> name,
  Value<int> sizeBytes,
  Value<DateTime> deletedAt,
});

class $$RecycleBinEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RecycleBinEntriesTable,
    RecycleBinEntry,
    $$RecycleBinEntriesTableFilterComposer,
    $$RecycleBinEntriesTableOrderingComposer,
    $$RecycleBinEntriesTableCreateCompanionBuilder,
    $$RecycleBinEntriesTableUpdateCompanionBuilder> {
  $$RecycleBinEntriesTableTableManager(
      _$AppDatabase db, $RecycleBinEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$RecycleBinEntriesTableFilterComposer(ComposerState(db, table)),
          orderingComposer: $$RecycleBinEntriesTableOrderingComposer(
              ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> originalPath = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> sizeBytes = const Value.absent(),
            Value<DateTime> deletedAt = const Value.absent(),
          }) =>
              RecycleBinEntriesCompanion(
            id: id,
            originalPath: originalPath,
            name: name,
            sizeBytes: sizeBytes,
            deletedAt: deletedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String originalPath,
            required String name,
            Value<int> sizeBytes = const Value.absent(),
            Value<DateTime> deletedAt = const Value.absent(),
          }) =>
              RecycleBinEntriesCompanion.insert(
            id: id,
            originalPath: originalPath,
            name: name,
            sizeBytes: sizeBytes,
            deletedAt: deletedAt,
          ),
        ));
}

class $$RecycleBinEntriesTableFilterComposer
    extends FilterComposer<_$AppDatabase, $RecycleBinEntriesTable> {
  $$RecycleBinEntriesTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get originalPath => $state.composableBuilder(
      column: $state.table.originalPath,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get sizeBytes => $state.composableBuilder(
      column: $state.table.sizeBytes,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get deletedAt => $state.composableBuilder(
      column: $state.table.deletedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));
}

class $$RecycleBinEntriesTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $RecycleBinEntriesTable> {
  $$RecycleBinEntriesTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get originalPath => $state.composableBuilder(
      column: $state.table.originalPath,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get sizeBytes => $state.composableBuilder(
      column: $state.table.sizeBytes,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get deletedAt => $state.composableBuilder(
      column: $state.table.deletedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$OperationHistoryTableCreateCompanionBuilder
    = OperationHistoryCompanion Function({
  Value<int> id,
  required String operationType,
  Value<bool> success,
  Value<int?> durationMs,
  Value<String?> inputInfo,
  Value<String?> outputInfo,
  Value<DateTime> performedAt,
});
typedef $$OperationHistoryTableUpdateCompanionBuilder
    = OperationHistoryCompanion Function({
  Value<int> id,
  Value<String> operationType,
  Value<bool> success,
  Value<int?> durationMs,
  Value<String?> inputInfo,
  Value<String?> outputInfo,
  Value<DateTime> performedAt,
});

class $$OperationHistoryTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OperationHistoryTable,
    OperationHistoryData,
    $$OperationHistoryTableFilterComposer,
    $$OperationHistoryTableOrderingComposer,
    $$OperationHistoryTableCreateCompanionBuilder,
    $$OperationHistoryTableUpdateCompanionBuilder> {
  $$OperationHistoryTableTableManager(
      _$AppDatabase db, $OperationHistoryTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$OperationHistoryTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$OperationHistoryTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> operationType = const Value.absent(),
            Value<bool> success = const Value.absent(),
            Value<int?> durationMs = const Value.absent(),
            Value<String?> inputInfo = const Value.absent(),
            Value<String?> outputInfo = const Value.absent(),
            Value<DateTime> performedAt = const Value.absent(),
          }) =>
              OperationHistoryCompanion(
            id: id,
            operationType: operationType,
            success: success,
            durationMs: durationMs,
            inputInfo: inputInfo,
            outputInfo: outputInfo,
            performedAt: performedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String operationType,
            Value<bool> success = const Value.absent(),
            Value<int?> durationMs = const Value.absent(),
            Value<String?> inputInfo = const Value.absent(),
            Value<String?> outputInfo = const Value.absent(),
            Value<DateTime> performedAt = const Value.absent(),
          }) =>
              OperationHistoryCompanion.insert(
            id: id,
            operationType: operationType,
            success: success,
            durationMs: durationMs,
            inputInfo: inputInfo,
            outputInfo: outputInfo,
            performedAt: performedAt,
          ),
        ));
}

class $$OperationHistoryTableFilterComposer
    extends FilterComposer<_$AppDatabase, $OperationHistoryTable> {
  $$OperationHistoryTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get operationType => $state.composableBuilder(
      column: $state.table.operationType,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get success => $state.composableBuilder(
      column: $state.table.success,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get durationMs => $state.composableBuilder(
      column: $state.table.durationMs,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get inputInfo => $state.composableBuilder(
      column: $state.table.inputInfo,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get outputInfo => $state.composableBuilder(
      column: $state.table.outputInfo,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get performedAt => $state.composableBuilder(
      column: $state.table.performedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));
}

class $$OperationHistoryTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $OperationHistoryTable> {
  $$OperationHistoryTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get operationType => $state.composableBuilder(
      column: $state.table.operationType,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get success => $state.composableBuilder(
      column: $state.table.success,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get durationMs => $state.composableBuilder(
      column: $state.table.durationMs,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get inputInfo => $state.composableBuilder(
      column: $state.table.inputInfo,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get outputInfo => $state.composableBuilder(
      column: $state.table.outputInfo,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get performedAt => $state.composableBuilder(
      column: $state.table.performedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$RecentSearchesTableCreateCompanionBuilder = RecentSearchesCompanion
    Function({
  Value<int> id,
  required String query,
  Value<int> resultCount,
  Value<DateTime> searchedAt,
});
typedef $$RecentSearchesTableUpdateCompanionBuilder = RecentSearchesCompanion
    Function({
  Value<int> id,
  Value<String> query,
  Value<int> resultCount,
  Value<DateTime> searchedAt,
});

class $$RecentSearchesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RecentSearchesTable,
    RecentSearche,
    $$RecentSearchesTableFilterComposer,
    $$RecentSearchesTableOrderingComposer,
    $$RecentSearchesTableCreateCompanionBuilder,
    $$RecentSearchesTableUpdateCompanionBuilder> {
  $$RecentSearchesTableTableManager(
      _$AppDatabase db, $RecentSearchesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$RecentSearchesTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$RecentSearchesTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> query = const Value.absent(),
            Value<int> resultCount = const Value.absent(),
            Value<DateTime> searchedAt = const Value.absent(),
          }) =>
              RecentSearchesCompanion(
            id: id,
            query: query,
            resultCount: resultCount,
            searchedAt: searchedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String query,
            Value<int> resultCount = const Value.absent(),
            Value<DateTime> searchedAt = const Value.absent(),
          }) =>
              RecentSearchesCompanion.insert(
            id: id,
            query: query,
            resultCount: resultCount,
            searchedAt: searchedAt,
          ),
        ));
}

class $$RecentSearchesTableFilterComposer
    extends FilterComposer<_$AppDatabase, $RecentSearchesTable> {
  $$RecentSearchesTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get query => $state.composableBuilder(
      column: $state.table.query,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get resultCount => $state.composableBuilder(
      column: $state.table.resultCount,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get searchedAt => $state.composableBuilder(
      column: $state.table.searchedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));
}

class $$RecentSearchesTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $RecentSearchesTable> {
  $$RecentSearchesTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get query => $state.composableBuilder(
      column: $state.table.query,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get resultCount => $state.composableBuilder(
      column: $state.table.resultCount,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get searchedAt => $state.composableBuilder(
      column: $state.table.searchedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$AnalyticsEntriesTableCreateCompanionBuilder
    = AnalyticsEntriesCompanion Function({
  Value<int> id,
  required String eventName,
  Value<String> properties,
  Value<DateTime> timestamp,
  Value<String?> sessionId,
});
typedef $$AnalyticsEntriesTableUpdateCompanionBuilder
    = AnalyticsEntriesCompanion Function({
  Value<int> id,
  Value<String> eventName,
  Value<String> properties,
  Value<DateTime> timestamp,
  Value<String?> sessionId,
});

class $$AnalyticsEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AnalyticsEntriesTable,
    AnalyticsEntry,
    $$AnalyticsEntriesTableFilterComposer,
    $$AnalyticsEntriesTableOrderingComposer,
    $$AnalyticsEntriesTableCreateCompanionBuilder,
    $$AnalyticsEntriesTableUpdateCompanionBuilder> {
  $$AnalyticsEntriesTableTableManager(
      _$AppDatabase db, $AnalyticsEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$AnalyticsEntriesTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$AnalyticsEntriesTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> eventName = const Value.absent(),
            Value<String> properties = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
            Value<String?> sessionId = const Value.absent(),
          }) =>
              AnalyticsEntriesCompanion(
            id: id,
            eventName: eventName,
            properties: properties,
            timestamp: timestamp,
            sessionId: sessionId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String eventName,
            Value<String> properties = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
            Value<String?> sessionId = const Value.absent(),
          }) =>
              AnalyticsEntriesCompanion.insert(
            id: id,
            eventName: eventName,
            properties: properties,
            timestamp: timestamp,
            sessionId: sessionId,
          ),
        ));
}

class $$AnalyticsEntriesTableFilterComposer
    extends FilterComposer<_$AppDatabase, $AnalyticsEntriesTable> {
  $$AnalyticsEntriesTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get eventName => $state.composableBuilder(
      column: $state.table.eventName,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get properties => $state.composableBuilder(
      column: $state.table.properties,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get timestamp => $state.composableBuilder(
      column: $state.table.timestamp,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get sessionId => $state.composableBuilder(
      column: $state.table.sessionId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));
}

class $$AnalyticsEntriesTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $AnalyticsEntriesTable> {
  $$AnalyticsEntriesTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get eventName => $state.composableBuilder(
      column: $state.table.eventName,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get properties => $state.composableBuilder(
      column: $state.table.properties,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get timestamp => $state.composableBuilder(
      column: $state.table.timestamp,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get sessionId => $state.composableBuilder(
      column: $state.table.sessionId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FileEntriesTableTableManager get fileEntries =>
      $$FileEntriesTableTableManager(_db, _db.fileEntries);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$AnnotationsTableTableManager get annotations =>
      $$AnnotationsTableTableManager(_db, _db.annotations);
  $$SignaturesTableTableManager get signatures =>
      $$SignaturesTableTableManager(_db, _db.signatures);
  $$RecycleBinEntriesTableTableManager get recycleBinEntries =>
      $$RecycleBinEntriesTableTableManager(_db, _db.recycleBinEntries);
  $$OperationHistoryTableTableManager get operationHistory =>
      $$OperationHistoryTableTableManager(_db, _db.operationHistory);
  $$RecentSearchesTableTableManager get recentSearches =>
      $$RecentSearchesTableTableManager(_db, _db.recentSearches);
  $$AnalyticsEntriesTableTableManager get analyticsEntries =>
      $$AnalyticsEntriesTableTableManager(_db, _db.analyticsEntries);
}
