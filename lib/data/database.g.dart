// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SeriesTable extends Series with TableInfo<$SeriesTable, BookSeries> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    name,
    description,
    updatedAt,
    deleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'series';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookSeries> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookSeries map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookSeries(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
    );
  }

  @override
  $SeriesTable createAlias(String alias) {
    return $SeriesTable(attachedDatabase, alias);
  }
}

class BookSeries extends DataClass implements Insertable<BookSeries> {
  final int id;
  final String uuid;
  final String name;
  final String description;
  final DateTime updatedAt;
  final bool deleted;
  const BookSeries({
    required this.id,
    required this.uuid,
    required this.name,
    required this.description,
    required this.updatedAt,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    return map;
  }

  SeriesCompanion toCompanion(bool nullToAbsent) {
    return SeriesCompanion(
      id: Value(id),
      uuid: Value(uuid),
      name: Value(name),
      description: Value(description),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
    );
  }

  factory BookSeries.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookSeries(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
    };
  }

  BookSeries copyWith({
    int? id,
    String? uuid,
    String? name,
    String? description,
    DateTime? updatedAt,
    bool? deleted,
  }) => BookSeries(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    name: name ?? this.name,
    description: description ?? this.description,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
  );
  BookSeries copyWithCompanion(SeriesCompanion data) {
    return BookSeries(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookSeries(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, uuid, name, description, updatedAt, deleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookSeries &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.name == this.name &&
          other.description == this.description &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted);
}

class SeriesCompanion extends UpdateCompanion<BookSeries> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> name;
  final Value<String> description;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  const SeriesCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
  });
  SeriesCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String name,
    this.description = const Value.absent(),
    required DateTime updatedAt,
    this.deleted = const Value.absent(),
  }) : uuid = Value(uuid),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<BookSeries> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? name,
    Expression<String>? description,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
    });
  }

  SeriesCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? name,
    Value<String>? description,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
  }) {
    return SeriesCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      description: description ?? this.description,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeriesCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }
}

class $BooksTable extends Books with TableInfo<$BooksTable, Book> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _fileHashMeta = const VerificationMeta(
    'fileHash',
  );
  @override
  late final GeneratedColumn<String> fileHash = GeneratedColumn<String>(
    'file_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (format IN (\'epub\', \'txt\', \'pdf\'))',
  );
  static const VerificationMeta _localFileNameMeta = const VerificationMeta(
    'localFileName',
  );
  @override
  late final GeneratedColumn<String> localFileName = GeneratedColumn<String>(
    'local_file_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasLocalFileMeta = const VerificationMeta(
    'hasLocalFile',
  );
  @override
  late final GeneratedColumn<bool> hasLocalFile = GeneratedColumn<bool>(
    'has_local_file',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_local_file" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _coverFileNameMeta = const VerificationMeta(
    'coverFileName',
  );
  @override
  late final GeneratedColumn<String> coverFileName = GeneratedColumn<String>(
    'cover_file_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seriesUuidMeta = const VerificationMeta(
    'seriesUuid',
  );
  @override
  late final GeneratedColumn<String> seriesUuid = GeneratedColumn<String>(
    'series_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES series (uuid)',
    ),
  );
  static const VerificationMeta _seriesIndexMeta = const VerificationMeta(
    'seriesIndex',
  );
  @override
  late final GeneratedColumn<double> seriesIndex = GeneratedColumn<double>(
    'series_index',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finishedMeta = const VerificationMeta(
    'finished',
  );
  @override
  late final GeneratedColumn<bool> finished = GeneratedColumn<bool>(
    'finished',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("finished" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta(
    'lastOpenedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
    'last_opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _finishedOverrideMeta = const VerificationMeta(
    'finishedOverride',
  );
  @override
  late final GeneratedColumn<int> finishedOverride = GeneratedColumn<int>(
    'finished_override',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    fileHash,
    title,
    author,
    format,
    localFileName,
    hasLocalFile,
    coverFileName,
    seriesUuid,
    seriesIndex,
    finished,
    finishedAt,
    addedAt,
    lastOpenedAt,
    updatedAt,
    deleted,
    finishedOverride,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books';
  @override
  VerificationContext validateIntegrity(
    Insertable<Book> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('file_hash')) {
      context.handle(
        _fileHashMeta,
        fileHash.isAcceptableOrUnknown(data['file_hash']!, _fileHashMeta),
      );
    } else if (isInserting) {
      context.missing(_fileHashMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('local_file_name')) {
      context.handle(
        _localFileNameMeta,
        localFileName.isAcceptableOrUnknown(
          data['local_file_name']!,
          _localFileNameMeta,
        ),
      );
    }
    if (data.containsKey('has_local_file')) {
      context.handle(
        _hasLocalFileMeta,
        hasLocalFile.isAcceptableOrUnknown(
          data['has_local_file']!,
          _hasLocalFileMeta,
        ),
      );
    }
    if (data.containsKey('cover_file_name')) {
      context.handle(
        _coverFileNameMeta,
        coverFileName.isAcceptableOrUnknown(
          data['cover_file_name']!,
          _coverFileNameMeta,
        ),
      );
    }
    if (data.containsKey('series_uuid')) {
      context.handle(
        _seriesUuidMeta,
        seriesUuid.isAcceptableOrUnknown(data['series_uuid']!, _seriesUuidMeta),
      );
    }
    if (data.containsKey('series_index')) {
      context.handle(
        _seriesIndexMeta,
        seriesIndex.isAcceptableOrUnknown(
          data['series_index']!,
          _seriesIndexMeta,
        ),
      );
    }
    if (data.containsKey('finished')) {
      context.handle(
        _finishedMeta,
        finished.isAcceptableOrUnknown(data['finished']!, _finishedMeta),
      );
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(
        _lastOpenedAtMeta,
        lastOpenedAt.isAcceptableOrUnknown(
          data['last_opened_at']!,
          _lastOpenedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('finished_override')) {
      context.handle(
        _finishedOverrideMeta,
        finishedOverride.isAcceptableOrUnknown(
          data['finished_override']!,
          _finishedOverrideMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Book map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Book(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      fileHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_hash'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      localFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_file_name'],
      ),
      hasLocalFile: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_local_file'],
      )!,
      coverFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_file_name'],
      ),
      seriesUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_uuid'],
      ),
      seriesIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}series_index'],
      ),
      finished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}finished'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      lastOpenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_opened_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      finishedOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finished_override'],
      )!,
    );
  }

  @override
  $BooksTable createAlias(String alias) {
    return $BooksTable(attachedDatabase, alias);
  }
}

class Book extends DataClass implements Insertable<Book> {
  final int id;
  final String uuid;
  final String fileHash;
  final String title;
  final String author;
  final String format;
  final String? localFileName;
  final bool hasLocalFile;
  final String? coverFileName;
  final String? seriesUuid;
  final double? seriesIndex;
  final bool finished;
  final DateTime? finishedAt;
  final DateTime addedAt;
  final DateTime? lastOpenedAt;
  final DateTime updatedAt;
  final bool deleted;
  final int finishedOverride;
  const Book({
    required this.id,
    required this.uuid,
    required this.fileHash,
    required this.title,
    required this.author,
    required this.format,
    this.localFileName,
    required this.hasLocalFile,
    this.coverFileName,
    this.seriesUuid,
    this.seriesIndex,
    required this.finished,
    this.finishedAt,
    required this.addedAt,
    this.lastOpenedAt,
    required this.updatedAt,
    required this.deleted,
    required this.finishedOverride,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['file_hash'] = Variable<String>(fileHash);
    map['title'] = Variable<String>(title);
    map['author'] = Variable<String>(author);
    map['format'] = Variable<String>(format);
    if (!nullToAbsent || localFileName != null) {
      map['local_file_name'] = Variable<String>(localFileName);
    }
    map['has_local_file'] = Variable<bool>(hasLocalFile);
    if (!nullToAbsent || coverFileName != null) {
      map['cover_file_name'] = Variable<String>(coverFileName);
    }
    if (!nullToAbsent || seriesUuid != null) {
      map['series_uuid'] = Variable<String>(seriesUuid);
    }
    if (!nullToAbsent || seriesIndex != null) {
      map['series_index'] = Variable<double>(seriesIndex);
    }
    map['finished'] = Variable<bool>(finished);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || lastOpenedAt != null) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['finished_override'] = Variable<int>(finishedOverride);
    return map;
  }

  BooksCompanion toCompanion(bool nullToAbsent) {
    return BooksCompanion(
      id: Value(id),
      uuid: Value(uuid),
      fileHash: Value(fileHash),
      title: Value(title),
      author: Value(author),
      format: Value(format),
      localFileName: localFileName == null && nullToAbsent
          ? const Value.absent()
          : Value(localFileName),
      hasLocalFile: Value(hasLocalFile),
      coverFileName: coverFileName == null && nullToAbsent
          ? const Value.absent()
          : Value(coverFileName),
      seriesUuid: seriesUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(seriesUuid),
      seriesIndex: seriesIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(seriesIndex),
      finished: Value(finished),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      addedAt: Value(addedAt),
      lastOpenedAt: lastOpenedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOpenedAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      finishedOverride: Value(finishedOverride),
    );
  }

  factory Book.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Book(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      fileHash: serializer.fromJson<String>(json['fileHash']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String>(json['author']),
      format: serializer.fromJson<String>(json['format']),
      localFileName: serializer.fromJson<String?>(json['localFileName']),
      hasLocalFile: serializer.fromJson<bool>(json['hasLocalFile']),
      coverFileName: serializer.fromJson<String?>(json['coverFileName']),
      seriesUuid: serializer.fromJson<String?>(json['seriesUuid']),
      seriesIndex: serializer.fromJson<double?>(json['seriesIndex']),
      finished: serializer.fromJson<bool>(json['finished']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      lastOpenedAt: serializer.fromJson<DateTime?>(json['lastOpenedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      finishedOverride: serializer.fromJson<int>(json['finishedOverride']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'fileHash': serializer.toJson<String>(fileHash),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String>(author),
      'format': serializer.toJson<String>(format),
      'localFileName': serializer.toJson<String?>(localFileName),
      'hasLocalFile': serializer.toJson<bool>(hasLocalFile),
      'coverFileName': serializer.toJson<String?>(coverFileName),
      'seriesUuid': serializer.toJson<String?>(seriesUuid),
      'seriesIndex': serializer.toJson<double?>(seriesIndex),
      'finished': serializer.toJson<bool>(finished),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'lastOpenedAt': serializer.toJson<DateTime?>(lastOpenedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'finishedOverride': serializer.toJson<int>(finishedOverride),
    };
  }

  Book copyWith({
    int? id,
    String? uuid,
    String? fileHash,
    String? title,
    String? author,
    String? format,
    Value<String?> localFileName = const Value.absent(),
    bool? hasLocalFile,
    Value<String?> coverFileName = const Value.absent(),
    Value<String?> seriesUuid = const Value.absent(),
    Value<double?> seriesIndex = const Value.absent(),
    bool? finished,
    Value<DateTime?> finishedAt = const Value.absent(),
    DateTime? addedAt,
    Value<DateTime?> lastOpenedAt = const Value.absent(),
    DateTime? updatedAt,
    bool? deleted,
    int? finishedOverride,
  }) => Book(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    fileHash: fileHash ?? this.fileHash,
    title: title ?? this.title,
    author: author ?? this.author,
    format: format ?? this.format,
    localFileName: localFileName.present
        ? localFileName.value
        : this.localFileName,
    hasLocalFile: hasLocalFile ?? this.hasLocalFile,
    coverFileName: coverFileName.present
        ? coverFileName.value
        : this.coverFileName,
    seriesUuid: seriesUuid.present ? seriesUuid.value : this.seriesUuid,
    seriesIndex: seriesIndex.present ? seriesIndex.value : this.seriesIndex,
    finished: finished ?? this.finished,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    addedAt: addedAt ?? this.addedAt,
    lastOpenedAt: lastOpenedAt.present ? lastOpenedAt.value : this.lastOpenedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    finishedOverride: finishedOverride ?? this.finishedOverride,
  );
  Book copyWithCompanion(BooksCompanion data) {
    return Book(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      fileHash: data.fileHash.present ? data.fileHash.value : this.fileHash,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      format: data.format.present ? data.format.value : this.format,
      localFileName: data.localFileName.present
          ? data.localFileName.value
          : this.localFileName,
      hasLocalFile: data.hasLocalFile.present
          ? data.hasLocalFile.value
          : this.hasLocalFile,
      coverFileName: data.coverFileName.present
          ? data.coverFileName.value
          : this.coverFileName,
      seriesUuid: data.seriesUuid.present
          ? data.seriesUuid.value
          : this.seriesUuid,
      seriesIndex: data.seriesIndex.present
          ? data.seriesIndex.value
          : this.seriesIndex,
      finished: data.finished.present ? data.finished.value : this.finished,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      lastOpenedAt: data.lastOpenedAt.present
          ? data.lastOpenedAt.value
          : this.lastOpenedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      finishedOverride: data.finishedOverride.present
          ? data.finishedOverride.value
          : this.finishedOverride,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Book(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('fileHash: $fileHash, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('format: $format, ')
          ..write('localFileName: $localFileName, ')
          ..write('hasLocalFile: $hasLocalFile, ')
          ..write('coverFileName: $coverFileName, ')
          ..write('seriesUuid: $seriesUuid, ')
          ..write('seriesIndex: $seriesIndex, ')
          ..write('finished: $finished, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('finishedOverride: $finishedOverride')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    fileHash,
    title,
    author,
    format,
    localFileName,
    hasLocalFile,
    coverFileName,
    seriesUuid,
    seriesIndex,
    finished,
    finishedAt,
    addedAt,
    lastOpenedAt,
    updatedAt,
    deleted,
    finishedOverride,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Book &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.fileHash == this.fileHash &&
          other.title == this.title &&
          other.author == this.author &&
          other.format == this.format &&
          other.localFileName == this.localFileName &&
          other.hasLocalFile == this.hasLocalFile &&
          other.coverFileName == this.coverFileName &&
          other.seriesUuid == this.seriesUuid &&
          other.seriesIndex == this.seriesIndex &&
          other.finished == this.finished &&
          other.finishedAt == this.finishedAt &&
          other.addedAt == this.addedAt &&
          other.lastOpenedAt == this.lastOpenedAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.finishedOverride == this.finishedOverride);
}

class BooksCompanion extends UpdateCompanion<Book> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> fileHash;
  final Value<String> title;
  final Value<String> author;
  final Value<String> format;
  final Value<String?> localFileName;
  final Value<bool> hasLocalFile;
  final Value<String?> coverFileName;
  final Value<String?> seriesUuid;
  final Value<double?> seriesIndex;
  final Value<bool> finished;
  final Value<DateTime?> finishedAt;
  final Value<DateTime> addedAt;
  final Value<DateTime?> lastOpenedAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<int> finishedOverride;
  const BooksCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.fileHash = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.format = const Value.absent(),
    this.localFileName = const Value.absent(),
    this.hasLocalFile = const Value.absent(),
    this.coverFileName = const Value.absent(),
    this.seriesUuid = const Value.absent(),
    this.seriesIndex = const Value.absent(),
    this.finished = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.finishedOverride = const Value.absent(),
  });
  BooksCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String fileHash,
    required String title,
    this.author = const Value.absent(),
    required String format,
    this.localFileName = const Value.absent(),
    this.hasLocalFile = const Value.absent(),
    this.coverFileName = const Value.absent(),
    this.seriesUuid = const Value.absent(),
    this.seriesIndex = const Value.absent(),
    this.finished = const Value.absent(),
    this.finishedAt = const Value.absent(),
    required DateTime addedAt,
    this.lastOpenedAt = const Value.absent(),
    required DateTime updatedAt,
    this.deleted = const Value.absent(),
    this.finishedOverride = const Value.absent(),
  }) : uuid = Value(uuid),
       fileHash = Value(fileHash),
       title = Value(title),
       format = Value(format),
       addedAt = Value(addedAt),
       updatedAt = Value(updatedAt);
  static Insertable<Book> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? fileHash,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? format,
    Expression<String>? localFileName,
    Expression<bool>? hasLocalFile,
    Expression<String>? coverFileName,
    Expression<String>? seriesUuid,
    Expression<double>? seriesIndex,
    Expression<bool>? finished,
    Expression<DateTime>? finishedAt,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? lastOpenedAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<int>? finishedOverride,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (fileHash != null) 'file_hash': fileHash,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (format != null) 'format': format,
      if (localFileName != null) 'local_file_name': localFileName,
      if (hasLocalFile != null) 'has_local_file': hasLocalFile,
      if (coverFileName != null) 'cover_file_name': coverFileName,
      if (seriesUuid != null) 'series_uuid': seriesUuid,
      if (seriesIndex != null) 'series_index': seriesIndex,
      if (finished != null) 'finished': finished,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (addedAt != null) 'added_at': addedAt,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (finishedOverride != null) 'finished_override': finishedOverride,
    });
  }

  BooksCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? fileHash,
    Value<String>? title,
    Value<String>? author,
    Value<String>? format,
    Value<String?>? localFileName,
    Value<bool>? hasLocalFile,
    Value<String?>? coverFileName,
    Value<String?>? seriesUuid,
    Value<double?>? seriesIndex,
    Value<bool>? finished,
    Value<DateTime?>? finishedAt,
    Value<DateTime>? addedAt,
    Value<DateTime?>? lastOpenedAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<int>? finishedOverride,
  }) {
    return BooksCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      fileHash: fileHash ?? this.fileHash,
      title: title ?? this.title,
      author: author ?? this.author,
      format: format ?? this.format,
      localFileName: localFileName ?? this.localFileName,
      hasLocalFile: hasLocalFile ?? this.hasLocalFile,
      coverFileName: coverFileName ?? this.coverFileName,
      seriesUuid: seriesUuid ?? this.seriesUuid,
      seriesIndex: seriesIndex ?? this.seriesIndex,
      finished: finished ?? this.finished,
      finishedAt: finishedAt ?? this.finishedAt,
      addedAt: addedAt ?? this.addedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      finishedOverride: finishedOverride ?? this.finishedOverride,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (fileHash.present) {
      map['file_hash'] = Variable<String>(fileHash.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (localFileName.present) {
      map['local_file_name'] = Variable<String>(localFileName.value);
    }
    if (hasLocalFile.present) {
      map['has_local_file'] = Variable<bool>(hasLocalFile.value);
    }
    if (coverFileName.present) {
      map['cover_file_name'] = Variable<String>(coverFileName.value);
    }
    if (seriesUuid.present) {
      map['series_uuid'] = Variable<String>(seriesUuid.value);
    }
    if (seriesIndex.present) {
      map['series_index'] = Variable<double>(seriesIndex.value);
    }
    if (finished.present) {
      map['finished'] = Variable<bool>(finished.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (finishedOverride.present) {
      map['finished_override'] = Variable<int>(finishedOverride.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('fileHash: $fileHash, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('format: $format, ')
          ..write('localFileName: $localFileName, ')
          ..write('hasLocalFile: $hasLocalFile, ')
          ..write('coverFileName: $coverFileName, ')
          ..write('seriesUuid: $seriesUuid, ')
          ..write('seriesIndex: $seriesIndex, ')
          ..write('finished: $finished, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('finishedOverride: $finishedOverride')
          ..write(')'))
        .toString();
  }
}

class $ProgressTable extends Progress
    with TableInfo<$ProgressTable, ReadingProgress> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookHashMeta = const VerificationMeta(
    'bookHash',
  );
  @override
  late final GeneratedColumn<String> bookHash = GeneratedColumn<String>(
    'book_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (file_hash)',
    ),
  );
  static const VerificationMeta _locatorMeta = const VerificationMeta(
    'locator',
  );
  @override
  late final GeneratedColumn<String> locator = GeneratedColumn<String>(
    'locator',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _percentMeta = const VerificationMeta(
    'percent',
  );
  @override
  late final GeneratedColumn<double> percent = GeneratedColumn<double>(
    'percent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (percent BETWEEN 0 AND 1)',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncedPercentMeta = const VerificationMeta(
    'lastSyncedPercent',
  );
  @override
  late final GeneratedColumn<double> lastSyncedPercent =
      GeneratedColumn<double>(
        'last_synced_percent',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<String> revision = GeneratedColumn<String>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookHash,
    locator,
    percent,
    deviceId,
    updatedAt,
    lastSyncedPercent,
    revision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingProgress> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_hash')) {
      context.handle(
        _bookHashMeta,
        bookHash.isAcceptableOrUnknown(data['book_hash']!, _bookHashMeta),
      );
    } else if (isInserting) {
      context.missing(_bookHashMeta);
    }
    if (data.containsKey('locator')) {
      context.handle(
        _locatorMeta,
        locator.isAcceptableOrUnknown(data['locator']!, _locatorMeta),
      );
    } else if (isInserting) {
      context.missing(_locatorMeta);
    }
    if (data.containsKey('percent')) {
      context.handle(
        _percentMeta,
        percent.isAcceptableOrUnknown(data['percent']!, _percentMeta),
      );
    } else if (isInserting) {
      context.missing(_percentMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('last_synced_percent')) {
      context.handle(
        _lastSyncedPercentMeta,
        lastSyncedPercent.isAcceptableOrUnknown(
          data['last_synced_percent']!,
          _lastSyncedPercentMeta,
        ),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookHash};
  @override
  ReadingProgress map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingProgress(
      bookHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_hash'],
      )!,
      locator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locator'],
      )!,
      percent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}percent'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      lastSyncedPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}last_synced_percent'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $ProgressTable createAlias(String alias) {
    return $ProgressTable(attachedDatabase, alias);
  }
}

class ReadingProgress extends DataClass implements Insertable<ReadingProgress> {
  final String bookHash;
  final String locator;
  final double percent;
  final String deviceId;
  final DateTime updatedAt;
  final double? lastSyncedPercent;
  final String revision;
  const ReadingProgress({
    required this.bookHash,
    required this.locator,
    required this.percent,
    required this.deviceId,
    required this.updatedAt,
    this.lastSyncedPercent,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_hash'] = Variable<String>(bookHash);
    map['locator'] = Variable<String>(locator);
    map['percent'] = Variable<double>(percent);
    map['device_id'] = Variable<String>(deviceId);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || lastSyncedPercent != null) {
      map['last_synced_percent'] = Variable<double>(lastSyncedPercent);
    }
    map['revision'] = Variable<String>(revision);
    return map;
  }

  ProgressCompanion toCompanion(bool nullToAbsent) {
    return ProgressCompanion(
      bookHash: Value(bookHash),
      locator: Value(locator),
      percent: Value(percent),
      deviceId: Value(deviceId),
      updatedAt: Value(updatedAt),
      lastSyncedPercent: lastSyncedPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedPercent),
      revision: Value(revision),
    );
  }

  factory ReadingProgress.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingProgress(
      bookHash: serializer.fromJson<String>(json['bookHash']),
      locator: serializer.fromJson<String>(json['locator']),
      percent: serializer.fromJson<double>(json['percent']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastSyncedPercent: serializer.fromJson<double?>(
        json['lastSyncedPercent'],
      ),
      revision: serializer.fromJson<String>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookHash': serializer.toJson<String>(bookHash),
      'locator': serializer.toJson<String>(locator),
      'percent': serializer.toJson<double>(percent),
      'deviceId': serializer.toJson<String>(deviceId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastSyncedPercent': serializer.toJson<double?>(lastSyncedPercent),
      'revision': serializer.toJson<String>(revision),
    };
  }

  ReadingProgress copyWith({
    String? bookHash,
    String? locator,
    double? percent,
    String? deviceId,
    DateTime? updatedAt,
    Value<double?> lastSyncedPercent = const Value.absent(),
    String? revision,
  }) => ReadingProgress(
    bookHash: bookHash ?? this.bookHash,
    locator: locator ?? this.locator,
    percent: percent ?? this.percent,
    deviceId: deviceId ?? this.deviceId,
    updatedAt: updatedAt ?? this.updatedAt,
    lastSyncedPercent: lastSyncedPercent.present
        ? lastSyncedPercent.value
        : this.lastSyncedPercent,
    revision: revision ?? this.revision,
  );
  ReadingProgress copyWithCompanion(ProgressCompanion data) {
    return ReadingProgress(
      bookHash: data.bookHash.present ? data.bookHash.value : this.bookHash,
      locator: data.locator.present ? data.locator.value : this.locator,
      percent: data.percent.present ? data.percent.value : this.percent,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastSyncedPercent: data.lastSyncedPercent.present
          ? data.lastSyncedPercent.value
          : this.lastSyncedPercent,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgress(')
          ..write('bookHash: $bookHash, ')
          ..write('locator: $locator, ')
          ..write('percent: $percent, ')
          ..write('deviceId: $deviceId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSyncedPercent: $lastSyncedPercent, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookHash,
    locator,
    percent,
    deviceId,
    updatedAt,
    lastSyncedPercent,
    revision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingProgress &&
          other.bookHash == this.bookHash &&
          other.locator == this.locator &&
          other.percent == this.percent &&
          other.deviceId == this.deviceId &&
          other.updatedAt == this.updatedAt &&
          other.lastSyncedPercent == this.lastSyncedPercent &&
          other.revision == this.revision);
}

class ProgressCompanion extends UpdateCompanion<ReadingProgress> {
  final Value<String> bookHash;
  final Value<String> locator;
  final Value<double> percent;
  final Value<String> deviceId;
  final Value<DateTime> updatedAt;
  final Value<double?> lastSyncedPercent;
  final Value<String> revision;
  final Value<int> rowid;
  const ProgressCompanion({
    this.bookHash = const Value.absent(),
    this.locator = const Value.absent(),
    this.percent = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastSyncedPercent = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgressCompanion.insert({
    required String bookHash,
    required String locator,
    required double percent,
    required String deviceId,
    required DateTime updatedAt,
    this.lastSyncedPercent = const Value.absent(),
    required String revision,
    this.rowid = const Value.absent(),
  }) : bookHash = Value(bookHash),
       locator = Value(locator),
       percent = Value(percent),
       deviceId = Value(deviceId),
       updatedAt = Value(updatedAt),
       revision = Value(revision);
  static Insertable<ReadingProgress> custom({
    Expression<String>? bookHash,
    Expression<String>? locator,
    Expression<double>? percent,
    Expression<String>? deviceId,
    Expression<DateTime>? updatedAt,
    Expression<double>? lastSyncedPercent,
    Expression<String>? revision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookHash != null) 'book_hash': bookHash,
      if (locator != null) 'locator': locator,
      if (percent != null) 'percent': percent,
      if (deviceId != null) 'device_id': deviceId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastSyncedPercent != null) 'last_synced_percent': lastSyncedPercent,
      if (revision != null) 'revision': revision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgressCompanion copyWith({
    Value<String>? bookHash,
    Value<String>? locator,
    Value<double>? percent,
    Value<String>? deviceId,
    Value<DateTime>? updatedAt,
    Value<double?>? lastSyncedPercent,
    Value<String>? revision,
    Value<int>? rowid,
  }) {
    return ProgressCompanion(
      bookHash: bookHash ?? this.bookHash,
      locator: locator ?? this.locator,
      percent: percent ?? this.percent,
      deviceId: deviceId ?? this.deviceId,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSyncedPercent: lastSyncedPercent ?? this.lastSyncedPercent,
      revision: revision ?? this.revision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookHash.present) {
      map['book_hash'] = Variable<String>(bookHash.value);
    }
    if (locator.present) {
      map['locator'] = Variable<String>(locator.value);
    }
    if (percent.present) {
      map['percent'] = Variable<double>(percent.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastSyncedPercent.present) {
      map['last_synced_percent'] = Variable<double>(lastSyncedPercent.value);
    }
    if (revision.present) {
      map['revision'] = Variable<String>(revision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressCompanion(')
          ..write('bookHash: $bookHash, ')
          ..write('locator: $locator, ')
          ..write('percent: $percent, ')
          ..write('deviceId: $deviceId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSyncedPercent: $lastSyncedPercent, ')
          ..write('revision: $revision, ')
          ..write('rowid: $rowid')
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
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _bookHashMeta = const VerificationMeta(
    'bookHash',
  );
  @override
  late final GeneratedColumn<String> bookHash = GeneratedColumn<String>(
    'book_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (file_hash)',
    ),
  );
  static const VerificationMeta _locatorMeta = const VerificationMeta(
    'locator',
  );
  @override
  late final GeneratedColumn<String> locator = GeneratedColumn<String>(
    'locator',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _excerptMeta = const VerificationMeta(
    'excerpt',
  );
  @override
  late final GeneratedColumn<String> excerpt = GeneratedColumn<String>(
    'excerpt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    bookHash,
    locator,
    excerpt,
    note,
    createdAt,
    updatedAt,
    deleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('book_hash')) {
      context.handle(
        _bookHashMeta,
        bookHash.isAcceptableOrUnknown(data['book_hash']!, _bookHashMeta),
      );
    } else if (isInserting) {
      context.missing(_bookHashMeta);
    }
    if (data.containsKey('locator')) {
      context.handle(
        _locatorMeta,
        locator.isAcceptableOrUnknown(data['locator']!, _locatorMeta),
      );
    } else if (isInserting) {
      context.missing(_locatorMeta);
    }
    if (data.containsKey('excerpt')) {
      context.handle(
        _excerptMeta,
        excerpt.isAcceptableOrUnknown(data['excerpt']!, _excerptMeta),
      );
    } else if (isInserting) {
      context.missing(_excerptMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      bookHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_hash'],
      )!,
      locator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locator'],
      )!,
      excerpt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}excerpt'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final int id;
  final String uuid;
  final String bookHash;
  final String locator;
  final String excerpt;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  const Bookmark({
    required this.id,
    required this.uuid,
    required this.bookHash,
    required this.locator,
    required this.excerpt,
    required this.note,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['book_hash'] = Variable<String>(bookHash);
    map['locator'] = Variable<String>(locator);
    map['excerpt'] = Variable<String>(excerpt);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      uuid: Value(uuid),
      bookHash: Value(bookHash),
      locator: Value(locator),
      excerpt: Value(excerpt),
      note: Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
    );
  }

  factory Bookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      bookHash: serializer.fromJson<String>(json['bookHash']),
      locator: serializer.fromJson<String>(json['locator']),
      excerpt: serializer.fromJson<String>(json['excerpt']),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'bookHash': serializer.toJson<String>(bookHash),
      'locator': serializer.toJson<String>(locator),
      'excerpt': serializer.toJson<String>(excerpt),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
    };
  }

  Bookmark copyWith({
    int? id,
    String? uuid,
    String? bookHash,
    String? locator,
    String? excerpt,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
  }) => Bookmark(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    bookHash: bookHash ?? this.bookHash,
    locator: locator ?? this.locator,
    excerpt: excerpt ?? this.excerpt,
    note: note ?? this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
  );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      bookHash: data.bookHash.present ? data.bookHash.value : this.bookHash,
      locator: data.locator.present ? data.locator.value : this.locator,
      excerpt: data.excerpt.present ? data.excerpt.value : this.excerpt,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('bookHash: $bookHash, ')
          ..write('locator: $locator, ')
          ..write('excerpt: $excerpt, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    bookHash,
    locator,
    excerpt,
    note,
    createdAt,
    updatedAt,
    deleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.bookHash == this.bookHash &&
          other.locator == this.locator &&
          other.excerpt == this.excerpt &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> bookHash;
  final Value<String> locator;
  final Value<String> excerpt;
  final Value<String> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.bookHash = const Value.absent(),
    this.locator = const Value.absent(),
    this.excerpt = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String bookHash,
    required String locator,
    required String excerpt,
    required String note,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deleted = const Value.absent(),
  }) : uuid = Value(uuid),
       bookHash = Value(bookHash),
       locator = Value(locator),
       excerpt = Value(excerpt),
       note = Value(note),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? bookHash,
    Expression<String>? locator,
    Expression<String>? excerpt,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (bookHash != null) 'book_hash': bookHash,
      if (locator != null) 'locator': locator,
      if (excerpt != null) 'excerpt': excerpt,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? bookHash,
    Value<String>? locator,
    Value<String>? excerpt,
    Value<String>? note,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      bookHash: bookHash ?? this.bookHash,
      locator: locator ?? this.locator,
      excerpt: excerpt ?? this.excerpt,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (bookHash.present) {
      map['book_hash'] = Variable<String>(bookHash.value);
    }
    if (locator.present) {
      map['locator'] = Variable<String>(locator.value);
    }
    if (excerpt.present) {
      map['excerpt'] = Variable<String>(excerpt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('bookHash: $bookHash, ')
          ..write('locator: $locator, ')
          ..write('excerpt: $excerpt, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }
}

class $ReadingSessionsTable extends ReadingSessions
    with TableInfo<$ReadingSessionsTable, ReadingSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _bookHashMeta = const VerificationMeta(
    'bookHash',
  );
  @override
  late final GeneratedColumn<String> bookHash = GeneratedColumn<String>(
    'book_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (file_hash)',
    ),
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<DateTime> start = GeneratedColumn<DateTime>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (duration_sec > 0)',
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    bookHash,
    start,
    durationSec,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('book_hash')) {
      context.handle(
        _bookHashMeta,
        bookHash.isAcceptableOrUnknown(data['book_hash']!, _bookHashMeta),
      );
    } else if (isInserting) {
      context.missing(_bookHashMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      bookHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_hash'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start'],
      )!,
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  $ReadingSessionsTable createAlias(String alias) {
    return $ReadingSessionsTable(attachedDatabase, alias);
  }
}

class ReadingSession extends DataClass implements Insertable<ReadingSession> {
  final int id;
  final String uuid;
  final String bookHash;
  final DateTime start;
  final int durationSec;
  final String deviceId;
  const ReadingSession({
    required this.id,
    required this.uuid,
    required this.bookHash,
    required this.start,
    required this.durationSec,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['book_hash'] = Variable<String>(bookHash);
    map['start'] = Variable<DateTime>(start);
    map['duration_sec'] = Variable<int>(durationSec);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  ReadingSessionsCompanion toCompanion(bool nullToAbsent) {
    return ReadingSessionsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      bookHash: Value(bookHash),
      start: Value(start),
      durationSec: Value(durationSec),
      deviceId: Value(deviceId),
    );
  }

  factory ReadingSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingSession(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      bookHash: serializer.fromJson<String>(json['bookHash']),
      start: serializer.fromJson<DateTime>(json['start']),
      durationSec: serializer.fromJson<int>(json['durationSec']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'bookHash': serializer.toJson<String>(bookHash),
      'start': serializer.toJson<DateTime>(start),
      'durationSec': serializer.toJson<int>(durationSec),
      'deviceId': serializer.toJson<String>(deviceId),
    };
  }

  ReadingSession copyWith({
    int? id,
    String? uuid,
    String? bookHash,
    DateTime? start,
    int? durationSec,
    String? deviceId,
  }) => ReadingSession(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    bookHash: bookHash ?? this.bookHash,
    start: start ?? this.start,
    durationSec: durationSec ?? this.durationSec,
    deviceId: deviceId ?? this.deviceId,
  );
  ReadingSession copyWithCompanion(ReadingSessionsCompanion data) {
    return ReadingSession(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      bookHash: data.bookHash.present ? data.bookHash.value : this.bookHash,
      start: data.start.present ? data.start.value : this.start,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSession(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('bookHash: $bookHash, ')
          ..write('start: $start, ')
          ..write('durationSec: $durationSec, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, uuid, bookHash, start, durationSec, deviceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingSession &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.bookHash == this.bookHash &&
          other.start == this.start &&
          other.durationSec == this.durationSec &&
          other.deviceId == this.deviceId);
}

class ReadingSessionsCompanion extends UpdateCompanion<ReadingSession> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> bookHash;
  final Value<DateTime> start;
  final Value<int> durationSec;
  final Value<String> deviceId;
  const ReadingSessionsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.bookHash = const Value.absent(),
    this.start = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.deviceId = const Value.absent(),
  });
  ReadingSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String bookHash,
    required DateTime start,
    required int durationSec,
    required String deviceId,
  }) : uuid = Value(uuid),
       bookHash = Value(bookHash),
       start = Value(start),
       durationSec = Value(durationSec),
       deviceId = Value(deviceId);
  static Insertable<ReadingSession> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? bookHash,
    Expression<DateTime>? start,
    Expression<int>? durationSec,
    Expression<String>? deviceId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (bookHash != null) 'book_hash': bookHash,
      if (start != null) 'start': start,
      if (durationSec != null) 'duration_sec': durationSec,
      if (deviceId != null) 'device_id': deviceId,
    });
  }

  ReadingSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? bookHash,
    Value<DateTime>? start,
    Value<int>? durationSec,
    Value<String>? deviceId,
  }) {
    return ReadingSessionsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      bookHash: bookHash ?? this.bookHash,
      start: start ?? this.start,
      durationSec: durationSec ?? this.durationSec,
      deviceId: deviceId ?? this.deviceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (bookHash.present) {
      map['book_hash'] = Variable<String>(bookHash.value);
    }
    if (start.present) {
      map['start'] = Variable<DateTime>(start.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSessionsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('bookHash: $bookHash, ')
          ..write('start: $start, ')
          ..write('durationSec: $durationSec, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }
}

class $TranslationCacheTable extends TranslationCache
    with TableInfo<$TranslationCacheTable, CachedTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranslationCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hashMeta = const VerificationMeta('hash');
  @override
  late final GeneratedColumn<String> hash = GeneratedColumn<String>(
    'hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetLangMeta = const VerificationMeta(
    'targetLang',
  );
  @override
  late final GeneratedColumn<String> targetLang = GeneratedColumn<String>(
    'target_lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    hash,
    provider,
    mode,
    targetLang,
    result,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'translation_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hash')) {
      context.handle(
        _hashMeta,
        hash.isAcceptableOrUnknown(data['hash']!, _hashMeta),
      );
    } else if (isInserting) {
      context.missing(_hashMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    } else if (isInserting) {
      context.missing(_providerMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('target_lang')) {
      context.handle(
        _targetLangMeta,
        targetLang.isAcceptableOrUnknown(data['target_lang']!, _targetLangMeta),
      );
    } else if (isInserting) {
      context.missing(_targetLangMeta);
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {hash};
  @override
  CachedTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedTranslation(
      hash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      targetLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_lang'],
      )!,
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TranslationCacheTable createAlias(String alias) {
    return $TranslationCacheTable(attachedDatabase, alias);
  }
}

class CachedTranslation extends DataClass
    implements Insertable<CachedTranslation> {
  final String hash;
  final String provider;
  final String mode;
  final String targetLang;
  final String result;
  final DateTime createdAt;
  const CachedTranslation({
    required this.hash,
    required this.provider,
    required this.mode,
    required this.targetLang,
    required this.result,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hash'] = Variable<String>(hash);
    map['provider'] = Variable<String>(provider);
    map['mode'] = Variable<String>(mode);
    map['target_lang'] = Variable<String>(targetLang);
    map['result'] = Variable<String>(result);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TranslationCacheCompanion toCompanion(bool nullToAbsent) {
    return TranslationCacheCompanion(
      hash: Value(hash),
      provider: Value(provider),
      mode: Value(mode),
      targetLang: Value(targetLang),
      result: Value(result),
      createdAt: Value(createdAt),
    );
  }

  factory CachedTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedTranslation(
      hash: serializer.fromJson<String>(json['hash']),
      provider: serializer.fromJson<String>(json['provider']),
      mode: serializer.fromJson<String>(json['mode']),
      targetLang: serializer.fromJson<String>(json['targetLang']),
      result: serializer.fromJson<String>(json['result']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hash': serializer.toJson<String>(hash),
      'provider': serializer.toJson<String>(provider),
      'mode': serializer.toJson<String>(mode),
      'targetLang': serializer.toJson<String>(targetLang),
      'result': serializer.toJson<String>(result),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CachedTranslation copyWith({
    String? hash,
    String? provider,
    String? mode,
    String? targetLang,
    String? result,
    DateTime? createdAt,
  }) => CachedTranslation(
    hash: hash ?? this.hash,
    provider: provider ?? this.provider,
    mode: mode ?? this.mode,
    targetLang: targetLang ?? this.targetLang,
    result: result ?? this.result,
    createdAt: createdAt ?? this.createdAt,
  );
  CachedTranslation copyWithCompanion(TranslationCacheCompanion data) {
    return CachedTranslation(
      hash: data.hash.present ? data.hash.value : this.hash,
      provider: data.provider.present ? data.provider.value : this.provider,
      mode: data.mode.present ? data.mode.value : this.mode,
      targetLang: data.targetLang.present
          ? data.targetLang.value
          : this.targetLang,
      result: data.result.present ? data.result.value : this.result,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedTranslation(')
          ..write('hash: $hash, ')
          ..write('provider: $provider, ')
          ..write('mode: $mode, ')
          ..write('targetLang: $targetLang, ')
          ..write('result: $result, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(hash, provider, mode, targetLang, result, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedTranslation &&
          other.hash == this.hash &&
          other.provider == this.provider &&
          other.mode == this.mode &&
          other.targetLang == this.targetLang &&
          other.result == this.result &&
          other.createdAt == this.createdAt);
}

class TranslationCacheCompanion extends UpdateCompanion<CachedTranslation> {
  final Value<String> hash;
  final Value<String> provider;
  final Value<String> mode;
  final Value<String> targetLang;
  final Value<String> result;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const TranslationCacheCompanion({
    this.hash = const Value.absent(),
    this.provider = const Value.absent(),
    this.mode = const Value.absent(),
    this.targetLang = const Value.absent(),
    this.result = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TranslationCacheCompanion.insert({
    required String hash,
    required String provider,
    required String mode,
    required String targetLang,
    required String result,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : hash = Value(hash),
       provider = Value(provider),
       mode = Value(mode),
       targetLang = Value(targetLang),
       result = Value(result),
       createdAt = Value(createdAt);
  static Insertable<CachedTranslation> custom({
    Expression<String>? hash,
    Expression<String>? provider,
    Expression<String>? mode,
    Expression<String>? targetLang,
    Expression<String>? result,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hash != null) 'hash': hash,
      if (provider != null) 'provider': provider,
      if (mode != null) 'mode': mode,
      if (targetLang != null) 'target_lang': targetLang,
      if (result != null) 'result': result,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TranslationCacheCompanion copyWith({
    Value<String>? hash,
    Value<String>? provider,
    Value<String>? mode,
    Value<String>? targetLang,
    Value<String>? result,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return TranslationCacheCompanion(
      hash: hash ?? this.hash,
      provider: provider ?? this.provider,
      mode: mode ?? this.mode,
      targetLang: targetLang ?? this.targetLang,
      result: result ?? this.result,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hash.present) {
      map['hash'] = Variable<String>(hash.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (targetLang.present) {
      map['target_lang'] = Variable<String>(targetLang.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranslationCacheCompanion(')
          ..write('hash: $hash, ')
          ..write('provider: $provider, ')
          ..write('mode: $mode, ')
          ..write('targetLang: $targetLang, ')
          ..write('result: $result, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProgressBaselinesTable extends ProgressBaselines
    with TableInfo<$ProgressBaselinesTable, ProgressBaseline> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressBaselinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _peerIdMeta = const VerificationMeta('peerId');
  @override
  late final GeneratedColumn<String> peerId = GeneratedColumn<String>(
    'peer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookHashMeta = const VerificationMeta(
    'bookHash',
  );
  @override
  late final GeneratedColumn<String> bookHash = GeneratedColumn<String>(
    'book_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (file_hash)',
    ),
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<String> revision = GeneratedColumn<String>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [peerId, bookHash, revision];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress_baselines';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressBaseline> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('peer_id')) {
      context.handle(
        _peerIdMeta,
        peerId.isAcceptableOrUnknown(data['peer_id']!, _peerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_peerIdMeta);
    }
    if (data.containsKey('book_hash')) {
      context.handle(
        _bookHashMeta,
        bookHash.isAcceptableOrUnknown(data['book_hash']!, _bookHashMeta),
      );
    } else if (isInserting) {
      context.missing(_bookHashMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {peerId, bookHash};
  @override
  ProgressBaseline map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressBaseline(
      peerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peer_id'],
      )!,
      bookHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_hash'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $ProgressBaselinesTable createAlias(String alias) {
    return $ProgressBaselinesTable(attachedDatabase, alias);
  }
}

class ProgressBaseline extends DataClass
    implements Insertable<ProgressBaseline> {
  final String peerId;
  final String bookHash;
  final String revision;
  const ProgressBaseline({
    required this.peerId,
    required this.bookHash,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['peer_id'] = Variable<String>(peerId);
    map['book_hash'] = Variable<String>(bookHash);
    map['revision'] = Variable<String>(revision);
    return map;
  }

  ProgressBaselinesCompanion toCompanion(bool nullToAbsent) {
    return ProgressBaselinesCompanion(
      peerId: Value(peerId),
      bookHash: Value(bookHash),
      revision: Value(revision),
    );
  }

  factory ProgressBaseline.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressBaseline(
      peerId: serializer.fromJson<String>(json['peerId']),
      bookHash: serializer.fromJson<String>(json['bookHash']),
      revision: serializer.fromJson<String>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'peerId': serializer.toJson<String>(peerId),
      'bookHash': serializer.toJson<String>(bookHash),
      'revision': serializer.toJson<String>(revision),
    };
  }

  ProgressBaseline copyWith({
    String? peerId,
    String? bookHash,
    String? revision,
  }) => ProgressBaseline(
    peerId: peerId ?? this.peerId,
    bookHash: bookHash ?? this.bookHash,
    revision: revision ?? this.revision,
  );
  ProgressBaseline copyWithCompanion(ProgressBaselinesCompanion data) {
    return ProgressBaseline(
      peerId: data.peerId.present ? data.peerId.value : this.peerId,
      bookHash: data.bookHash.present ? data.bookHash.value : this.bookHash,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressBaseline(')
          ..write('peerId: $peerId, ')
          ..write('bookHash: $bookHash, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(peerId, bookHash, revision);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressBaseline &&
          other.peerId == this.peerId &&
          other.bookHash == this.bookHash &&
          other.revision == this.revision);
}

class ProgressBaselinesCompanion extends UpdateCompanion<ProgressBaseline> {
  final Value<String> peerId;
  final Value<String> bookHash;
  final Value<String> revision;
  final Value<int> rowid;
  const ProgressBaselinesCompanion({
    this.peerId = const Value.absent(),
    this.bookHash = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgressBaselinesCompanion.insert({
    required String peerId,
    required String bookHash,
    required String revision,
    this.rowid = const Value.absent(),
  }) : peerId = Value(peerId),
       bookHash = Value(bookHash),
       revision = Value(revision);
  static Insertable<ProgressBaseline> custom({
    Expression<String>? peerId,
    Expression<String>? bookHash,
    Expression<String>? revision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (peerId != null) 'peer_id': peerId,
      if (bookHash != null) 'book_hash': bookHash,
      if (revision != null) 'revision': revision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgressBaselinesCompanion copyWith({
    Value<String>? peerId,
    Value<String>? bookHash,
    Value<String>? revision,
    Value<int>? rowid,
  }) {
    return ProgressBaselinesCompanion(
      peerId: peerId ?? this.peerId,
      bookHash: bookHash ?? this.bookHash,
      revision: revision ?? this.revision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (peerId.present) {
      map['peer_id'] = Variable<String>(peerId.value);
    }
    if (bookHash.present) {
      map['book_hash'] = Variable<String>(bookHash.value);
    }
    if (revision.present) {
      map['revision'] = Variable<String>(revision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressBaselinesCompanion(')
          ..write('peerId: $peerId, ')
          ..write('bookHash: $bookHash, ')
          ..write('revision: $revision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ReaderDatabase extends GeneratedDatabase {
  _$ReaderDatabase(QueryExecutor e) : super(e);
  $ReaderDatabaseManager get managers => $ReaderDatabaseManager(this);
  late final $SeriesTable series = $SeriesTable(this);
  late final $BooksTable books = $BooksTable(this);
  late final $ProgressTable progress = $ProgressTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $ReadingSessionsTable readingSessions = $ReadingSessionsTable(
    this,
  );
  late final $TranslationCacheTable translationCache = $TranslationCacheTable(
    this,
  );
  late final $ProgressBaselinesTable progressBaselines =
      $ProgressBaselinesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    series,
    books,
    progress,
    bookmarks,
    readingSessions,
    translationCache,
    progressBaselines,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$SeriesTableCreateCompanionBuilder = SeriesCompanion Function({
  Value<int> id,
  required String uuid,
  required String name,
  Value<String> description,
  required DateTime updatedAt,
  Value<bool> deleted,
});
typedef $$SeriesTableUpdateCompanionBuilder = SeriesCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<String> name,
  Value<String> description,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
});

final class $$SeriesTableReferences
    extends BaseReferences<_$ReaderDatabase, $SeriesTable, BookSeries> {
  $$SeriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BooksTable, List<Book>> _booksRefsTable(
    _$ReaderDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.books,
    aliasName: 'series__uuid__books__series_uuid',
  );

  $$BooksTableProcessedTableManager get booksRefs {
    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.seriesUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!));

    final cache = $_typedResult.readTableOrNull(_booksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SeriesTableFilterComposer
    extends Composer<_$ReaderDatabase, $SeriesTable> {
  $$SeriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> booksRefs(
    Expression<bool> Function($$BooksTableFilterComposer f) f,
  ) {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.seriesUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SeriesTableOrderingComposer
    extends Composer<_$ReaderDatabase, $SeriesTable> {
  $$SeriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeriesTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $SeriesTable> {
  $$SeriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  Expression<T> booksRefs<T extends Object>(
    Expression<T> Function($$BooksTableAnnotationComposer a) f,
  ) {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.seriesUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SeriesTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $SeriesTable,
          BookSeries,
          $$SeriesTableFilterComposer,
          $$SeriesTableOrderingComposer,
          $$SeriesTableAnnotationComposer,
          $$SeriesTableCreateCompanionBuilder,
          $$SeriesTableUpdateCompanionBuilder,
          (BookSeries, $$SeriesTableReferences),
          BookSeries,
          PrefetchHooks Function({bool booksRefs})
        > {
  $$SeriesTableTableManager(_$ReaderDatabase db, $SeriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
              }) => SeriesCompanion(
                id: id,
                uuid: uuid,
                name: name,
                description: description,
                updatedAt: updatedAt,
                deleted: deleted,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String name,
                Value<String> description = const Value.absent(),
                required DateTime updatedAt,
                Value<bool> deleted = const Value.absent(),
              }) => SeriesCompanion.insert(
                id: id,
                uuid: uuid,
                name: name,
                description: description,
                updatedAt: updatedAt,
                deleted: deleted,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SeriesTable, BookSeries>(table),
                  $$SeriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({booksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (booksRefs) db.books],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (booksRefs)
                    await $_getPrefetchedDataByColumns<
                      BookSeries,
                      $SeriesTable,
                      Book,
                      $BooksTable
                    >(
                      currentTable: table,
                      referencedTable: $$SeriesTableReferences._booksRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$SeriesTableReferences(db, table, p0).booksRefs,
                      currentColumn: 'uuid',
                      referencedColumn: 'series_uuid',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SeriesTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $SeriesTable,
      BookSeries,
      $$SeriesTableFilterComposer,
      $$SeriesTableOrderingComposer,
      $$SeriesTableAnnotationComposer,
      $$SeriesTableCreateCompanionBuilder,
      $$SeriesTableUpdateCompanionBuilder,
      (BookSeries, $$SeriesTableReferences),
      BookSeries,
      PrefetchHooks Function({bool booksRefs})
    >;
typedef $$BooksTableCreateCompanionBuilder = BooksCompanion Function({
  Value<int> id,
  required String uuid,
  required String fileHash,
  required String title,
  Value<String> author,
  required String format,
  Value<String?> localFileName,
  Value<bool> hasLocalFile,
  Value<String?> coverFileName,
  Value<String?> seriesUuid,
  Value<double?> seriesIndex,
  Value<bool> finished,
  Value<DateTime?> finishedAt,
  required DateTime addedAt,
  Value<DateTime?> lastOpenedAt,
  required DateTime updatedAt,
  Value<bool> deleted,
  Value<int> finishedOverride,
});
typedef $$BooksTableUpdateCompanionBuilder = BooksCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<String> fileHash,
  Value<String> title,
  Value<String> author,
  Value<String> format,
  Value<String?> localFileName,
  Value<bool> hasLocalFile,
  Value<String?> coverFileName,
  Value<String?> seriesUuid,
  Value<double?> seriesIndex,
  Value<bool> finished,
  Value<DateTime?> finishedAt,
  Value<DateTime> addedAt,
  Value<DateTime?> lastOpenedAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<int> finishedOverride,
});

final class $$BooksTableReferences
    extends BaseReferences<_$ReaderDatabase, $BooksTable, Book> {
  $$BooksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SeriesTable _seriesUuidTable(_$ReaderDatabase db) =>
      db.series.createAlias('books__series_uuid__series__uuid');

  $$SeriesTableProcessedTableManager? get seriesUuid {
    final $_column = $_itemColumn<String>('series_uuid');
    if ($_column == null) return null;
    final manager = $$SeriesTableTableManager(
      $_db,
      $_db.series,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_seriesUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ProgressTable, List<ReadingProgress>>
  _progressRefsTable(_$ReaderDatabase db) => MultiTypedResultKey.fromTable(
    db.progress,
    aliasName: 'books__file_hash__progress__book_hash',
  );

  $$ProgressTableProcessedTableManager get progressRefs {
    final manager = $$ProgressTableTableManager($_db, $_db.progress).filter(
      (f) => f.bookHash.fileHash.sqlEquals($_itemColumn<String>('file_hash')!),
    );

    final cache = $_typedResult.readTableOrNull(_progressRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BookmarksTable, List<Bookmark>>
  _bookmarksRefsTable(_$ReaderDatabase db) => MultiTypedResultKey.fromTable(
    db.bookmarks,
    aliasName: 'books__file_hash__bookmarks__book_hash',
  );

  $$BookmarksTableProcessedTableManager get bookmarksRefs {
    final manager = $$BookmarksTableTableManager($_db, $_db.bookmarks).filter(
      (f) => f.bookHash.fileHash.sqlEquals($_itemColumn<String>('file_hash')!),
    );

    final cache = $_typedResult.readTableOrNull(_bookmarksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReadingSessionsTable, List<ReadingSession>>
  _readingSessionsRefsTable(_$ReaderDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.readingSessions,
        aliasName: 'books__file_hash__reading_sessions__book_hash',
      );

  $$ReadingSessionsTableProcessedTableManager get readingSessionsRefs {
    final manager =
        $$ReadingSessionsTableTableManager($_db, $_db.readingSessions).filter(
          (f) =>
              f.bookHash.fileHash.sqlEquals($_itemColumn<String>('file_hash')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _readingSessionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProgressBaselinesTable, List<ProgressBaseline>>
  _progressBaselinesRefsTable(_$ReaderDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.progressBaselines,
        aliasName: 'books__file_hash__progress_baselines__book_hash',
      );

  $$ProgressBaselinesTableProcessedTableManager get progressBaselinesRefs {
    final manager =
        $$ProgressBaselinesTableTableManager(
          $_db,
          $_db.progressBaselines,
        ).filter(
          (f) =>
              f.bookHash.fileHash.sqlEquals($_itemColumn<String>('file_hash')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _progressBaselinesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BooksTableFilterComposer
    extends Composer<_$ReaderDatabase, $BooksTable> {
  $$BooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileHash => $composableBuilder(
    column: $table.fileHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localFileName => $composableBuilder(
    column: $table.localFileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasLocalFile => $composableBuilder(
    column: $table.hasLocalFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverFileName => $composableBuilder(
    column: $table.coverFileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get seriesIndex => $composableBuilder(
    column: $table.seriesIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finishedOverride => $composableBuilder(
    column: $table.finishedOverride,
    builder: (column) => ColumnFilters(column),
  );

  $$SeriesTableFilterComposer get seriesUuid {
    final $$SeriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesUuid,
      referencedTable: $db.series,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableFilterComposer(
            $db: $db,
            $table: $db.series,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> progressRefs(
    Expression<bool> Function($$ProgressTableFilterComposer f) f,
  ) {
    final $$ProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileHash,
      referencedTable: $db.progress,
      getReferencedColumn: (t) => t.bookHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgressTableFilterComposer(
            $db: $db,
            $table: $db.progress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bookmarksRefs(
    Expression<bool> Function($$BookmarksTableFilterComposer f) f,
  ) {
    final $$BookmarksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileHash,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.bookHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableFilterComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> readingSessionsRefs(
    Expression<bool> Function($$ReadingSessionsTableFilterComposer f) f,
  ) {
    final $$ReadingSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileHash,
      referencedTable: $db.readingSessions,
      getReferencedColumn: (t) => t.bookHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingSessionsTableFilterComposer(
            $db: $db,
            $table: $db.readingSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> progressBaselinesRefs(
    Expression<bool> Function($$ProgressBaselinesTableFilterComposer f) f,
  ) {
    final $$ProgressBaselinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileHash,
      referencedTable: $db.progressBaselines,
      getReferencedColumn: (t) => t.bookHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgressBaselinesTableFilterComposer(
            $db: $db,
            $table: $db.progressBaselines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BooksTableOrderingComposer
    extends Composer<_$ReaderDatabase, $BooksTable> {
  $$BooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileHash => $composableBuilder(
    column: $table.fileHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localFileName => $composableBuilder(
    column: $table.localFileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasLocalFile => $composableBuilder(
    column: $table.hasLocalFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverFileName => $composableBuilder(
    column: $table.coverFileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get seriesIndex => $composableBuilder(
    column: $table.seriesIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finishedOverride => $composableBuilder(
    column: $table.finishedOverride,
    builder: (column) => ColumnOrderings(column),
  );

  $$SeriesTableOrderingComposer get seriesUuid {
    final $$SeriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesUuid,
      referencedTable: $db.series,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableOrderingComposer(
            $db: $db,
            $table: $db.series,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BooksTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $BooksTable> {
  $$BooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get fileHash =>
      $composableBuilder(column: $table.fileHash, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get localFileName => $composableBuilder(
    column: $table.localFileName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasLocalFile => $composableBuilder(
    column: $table.hasLocalFile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverFileName => $composableBuilder(
    column: $table.coverFileName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get seriesIndex => $composableBuilder(
    column: $table.seriesIndex,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get finished =>
      $composableBuilder(column: $table.finished, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get finishedOverride => $composableBuilder(
    column: $table.finishedOverride,
    builder: (column) => column,
  );

  $$SeriesTableAnnotationComposer get seriesUuid {
    final $$SeriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesUuid,
      referencedTable: $db.series,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableAnnotationComposer(
            $db: $db,
            $table: $db.series,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> progressRefs<T extends Object>(
    Expression<T> Function($$ProgressTableAnnotationComposer a) f,
  ) {
    final $$ProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileHash,
      referencedTable: $db.progress,
      getReferencedColumn: (t) => t.bookHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.progress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bookmarksRefs<T extends Object>(
    Expression<T> Function($$BookmarksTableAnnotationComposer a) f,
  ) {
    final $$BookmarksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileHash,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.bookHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableAnnotationComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> readingSessionsRefs<T extends Object>(
    Expression<T> Function($$ReadingSessionsTableAnnotationComposer a) f,
  ) {
    final $$ReadingSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fileHash,
      referencedTable: $db.readingSessions,
      getReferencedColumn: (t) => t.bookHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.readingSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> progressBaselinesRefs<T extends Object>(
    Expression<T> Function($$ProgressBaselinesTableAnnotationComposer a) f,
  ) {
    final $$ProgressBaselinesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.fileHash,
          referencedTable: $db.progressBaselines,
          getReferencedColumn: (t) => t.bookHash,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProgressBaselinesTableAnnotationComposer(
                $db: $db,
                $table: $db.progressBaselines,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$BooksTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $BooksTable,
          Book,
          $$BooksTableFilterComposer,
          $$BooksTableOrderingComposer,
          $$BooksTableAnnotationComposer,
          $$BooksTableCreateCompanionBuilder,
          $$BooksTableUpdateCompanionBuilder,
          (Book, $$BooksTableReferences),
          Book,
          PrefetchHooks Function({
            bool seriesUuid,
            bool progressRefs,
            bool bookmarksRefs,
            bool readingSessionsRefs,
            bool progressBaselinesRefs,
          })
        > {
  $$BooksTableTableManager(_$ReaderDatabase db, $BooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> fileHash = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String?> localFileName = const Value.absent(),
                Value<bool> hasLocalFile = const Value.absent(),
                Value<String?> coverFileName = const Value.absent(),
                Value<String?> seriesUuid = const Value.absent(),
                Value<double?> seriesIndex = const Value.absent(),
                Value<bool> finished = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> finishedOverride = const Value.absent(),
              }) => BooksCompanion(
                id: id,
                uuid: uuid,
                fileHash: fileHash,
                title: title,
                author: author,
                format: format,
                localFileName: localFileName,
                hasLocalFile: hasLocalFile,
                coverFileName: coverFileName,
                seriesUuid: seriesUuid,
                seriesIndex: seriesIndex,
                finished: finished,
                finishedAt: finishedAt,
                addedAt: addedAt,
                lastOpenedAt: lastOpenedAt,
                updatedAt: updatedAt,
                deleted: deleted,
                finishedOverride: finishedOverride,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String fileHash,
                required String title,
                Value<String> author = const Value.absent(),
                required String format,
                Value<String?> localFileName = const Value.absent(),
                Value<bool> hasLocalFile = const Value.absent(),
                Value<String?> coverFileName = const Value.absent(),
                Value<String?> seriesUuid = const Value.absent(),
                Value<double?> seriesIndex = const Value.absent(),
                Value<bool> finished = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                required DateTime addedAt,
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                required DateTime updatedAt,
                Value<bool> deleted = const Value.absent(),
                Value<int> finishedOverride = const Value.absent(),
              }) => BooksCompanion.insert(
                id: id,
                uuid: uuid,
                fileHash: fileHash,
                title: title,
                author: author,
                format: format,
                localFileName: localFileName,
                hasLocalFile: hasLocalFile,
                coverFileName: coverFileName,
                seriesUuid: seriesUuid,
                seriesIndex: seriesIndex,
                finished: finished,
                finishedAt: finishedAt,
                addedAt: addedAt,
                lastOpenedAt: lastOpenedAt,
                updatedAt: updatedAt,
                deleted: deleted,
                finishedOverride: finishedOverride,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BooksTable, Book>(table),
                  $$BooksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                seriesUuid = false,
                progressRefs = false,
                bookmarksRefs = false,
                readingSessionsRefs = false,
                progressBaselinesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (progressRefs) db.progress,
                    if (bookmarksRefs) db.bookmarks,
                    if (readingSessionsRefs) db.readingSessions,
                    if (progressBaselinesRefs) db.progressBaselines,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (seriesUuid) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.seriesUuid,
                            referencedTable: $$BooksTableReferences
                                ._seriesUuidTable(db),
                            referencedColumn: $$BooksTableReferences
                                ._seriesUuidTable(db)
                                .uuid,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (progressRefs)
                        await $_getPrefetchedDataByColumns<
                          Book,
                          $BooksTable,
                          ReadingProgress,
                          $ProgressTable
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._progressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).progressRefs,
                          currentColumn: 'file_hash',
                          referencedColumn: 'book_hash',
                          typedResults: items,
                        ),
                      if (bookmarksRefs)
                        await $_getPrefetchedDataByColumns<
                          Book,
                          $BooksTable,
                          Bookmark,
                          $BookmarksTable
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._bookmarksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).bookmarksRefs,
                          currentColumn: 'file_hash',
                          referencedColumn: 'book_hash',
                          typedResults: items,
                        ),
                      if (readingSessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Book,
                          $BooksTable,
                          ReadingSession,
                          $ReadingSessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._readingSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).readingSessionsRefs,
                          currentColumn: 'file_hash',
                          referencedColumn: 'book_hash',
                          typedResults: items,
                        ),
                      if (progressBaselinesRefs)
                        await $_getPrefetchedDataByColumns<
                          Book,
                          $BooksTable,
                          ProgressBaseline,
                          $ProgressBaselinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._progressBaselinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).progressBaselinesRefs,
                          currentColumn: 'file_hash',
                          referencedColumn: 'book_hash',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BooksTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $BooksTable,
      Book,
      $$BooksTableFilterComposer,
      $$BooksTableOrderingComposer,
      $$BooksTableAnnotationComposer,
      $$BooksTableCreateCompanionBuilder,
      $$BooksTableUpdateCompanionBuilder,
      (Book, $$BooksTableReferences),
      Book,
      PrefetchHooks Function({
        bool seriesUuid,
        bool progressRefs,
        bool bookmarksRefs,
        bool readingSessionsRefs,
        bool progressBaselinesRefs,
      })
    >;
typedef $$ProgressTableCreateCompanionBuilder = ProgressCompanion Function({
  required String bookHash,
  required String locator,
  required double percent,
  required String deviceId,
  required DateTime updatedAt,
  Value<double?> lastSyncedPercent,
  required String revision,
  Value<int> rowid,
});
typedef $$ProgressTableUpdateCompanionBuilder = ProgressCompanion Function({
  Value<String> bookHash,
  Value<String> locator,
  Value<double> percent,
  Value<String> deviceId,
  Value<DateTime> updatedAt,
  Value<double?> lastSyncedPercent,
  Value<String> revision,
  Value<int> rowid,
});

final class $$ProgressTableReferences
    extends BaseReferences<_$ReaderDatabase, $ProgressTable, ReadingProgress> {
  $$ProgressTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookHashTable(_$ReaderDatabase db) =>
      db.books.createAlias('progress__book_hash__books__file_hash');

  $$BooksTableProcessedTableManager get bookHash {
    final $_column = $_itemColumn<String>('book_hash')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.fileHash.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookHashTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProgressTableFilterComposer
    extends Composer<_$ReaderDatabase, $ProgressTable> {
  $$ProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get locator => $composableBuilder(
    column: $table.locator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get percent => $composableBuilder(
    column: $table.percent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lastSyncedPercent => $composableBuilder(
    column: $table.lastSyncedPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get bookHash {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookHash,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.fileHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgressTableOrderingComposer
    extends Composer<_$ReaderDatabase, $ProgressTable> {
  $$ProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get locator => $composableBuilder(
    column: $table.locator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get percent => $composableBuilder(
    column: $table.percent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lastSyncedPercent => $composableBuilder(
    column: $table.lastSyncedPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookHash {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookHash,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.fileHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgressTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $ProgressTable> {
  $$ProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get locator =>
      $composableBuilder(column: $table.locator, builder: (column) => column);

  GeneratedColumn<double> get percent =>
      $composableBuilder(column: $table.percent, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<double> get lastSyncedPercent => $composableBuilder(
    column: $table.lastSyncedPercent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookHash {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookHash,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.fileHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgressTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $ProgressTable,
          ReadingProgress,
          $$ProgressTableFilterComposer,
          $$ProgressTableOrderingComposer,
          $$ProgressTableAnnotationComposer,
          $$ProgressTableCreateCompanionBuilder,
          $$ProgressTableUpdateCompanionBuilder,
          (ReadingProgress, $$ProgressTableReferences),
          ReadingProgress,
          PrefetchHooks Function({bool bookHash})
        > {
  $$ProgressTableTableManager(_$ReaderDatabase db, $ProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookHash = const Value.absent(),
                Value<String> locator = const Value.absent(),
                Value<double> percent = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<double?> lastSyncedPercent = const Value.absent(),
                Value<String> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgressCompanion(
                bookHash: bookHash,
                locator: locator,
                percent: percent,
                deviceId: deviceId,
                updatedAt: updatedAt,
                lastSyncedPercent: lastSyncedPercent,
                revision: revision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String bookHash,
                required String locator,
                required double percent,
                required String deviceId,
                required DateTime updatedAt,
                Value<double?> lastSyncedPercent = const Value.absent(),
                required String revision,
                Value<int> rowid = const Value.absent(),
              }) => ProgressCompanion.insert(
                bookHash: bookHash,
                locator: locator,
                percent: percent,
                deviceId: deviceId,
                updatedAt: updatedAt,
                lastSyncedPercent: lastSyncedPercent,
                revision: revision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgressTable, ReadingProgress>(table),
                  $$ProgressTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookHash = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (bookHash) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bookHash,
                        referencedTable: $$ProgressTableReferences
                            ._bookHashTable(db),
                        referencedColumn: $$ProgressTableReferences
                            ._bookHashTable(db)
                            .fileHash,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $ProgressTable,
      ReadingProgress,
      $$ProgressTableFilterComposer,
      $$ProgressTableOrderingComposer,
      $$ProgressTableAnnotationComposer,
      $$ProgressTableCreateCompanionBuilder,
      $$ProgressTableUpdateCompanionBuilder,
      (ReadingProgress, $$ProgressTableReferences),
      ReadingProgress,
      PrefetchHooks Function({bool bookHash})
    >;
typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  required String uuid,
  required String bookHash,
  required String locator,
  required String excerpt,
  required String note,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<bool> deleted,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<String> bookHash,
  Value<String> locator,
  Value<String> excerpt,
  Value<String> note,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
});

final class $$BookmarksTableReferences
    extends BaseReferences<_$ReaderDatabase, $BookmarksTable, Bookmark> {
  $$BookmarksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookHashTable(_$ReaderDatabase db) =>
      db.books.createAlias('bookmarks__book_hash__books__file_hash');

  $$BooksTableProcessedTableManager get bookHash {
    final $_column = $_itemColumn<String>('book_hash')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.fileHash.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookHashTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookmarksTableFilterComposer
    extends Composer<_$ReaderDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locator => $composableBuilder(
    column: $table.locator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get excerpt => $composableBuilder(
    column: $table.excerpt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get bookHash {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookHash,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.fileHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$ReaderDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locator => $composableBuilder(
    column: $table.locator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get excerpt => $composableBuilder(
    column: $table.excerpt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookHash {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookHash,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.fileHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get locator =>
      $composableBuilder(column: $table.locator, builder: (column) => column);

  GeneratedColumn<String> get excerpt =>
      $composableBuilder(column: $table.excerpt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookHash {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookHash,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.fileHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $BookmarksTable,
          Bookmark,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (Bookmark, $$BookmarksTableReferences),
          Bookmark,
          PrefetchHooks Function({bool bookHash})
        > {
  $$BookmarksTableTableManager(_$ReaderDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> bookHash = const Value.absent(),
                Value<String> locator = const Value.absent(),
                Value<String> excerpt = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                uuid: uuid,
                bookHash: bookHash,
                locator: locator,
                excerpt: excerpt,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String bookHash,
                required String locator,
                required String excerpt,
                required String note,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<bool> deleted = const Value.absent(),
              }) => BookmarksCompanion.insert(
                id: id,
                uuid: uuid,
                bookHash: bookHash,
                locator: locator,
                excerpt: excerpt,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTable, Bookmark>(table),
                  $$BookmarksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookHash = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (bookHash) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bookHash,
                        referencedTable: $$BookmarksTableReferences
                            ._bookHashTable(db),
                        referencedColumn: $$BookmarksTableReferences
                            ._bookHashTable(db)
                            .fileHash,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $BookmarksTable,
      Bookmark,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Bookmark, $$BookmarksTableReferences),
      Bookmark,
      PrefetchHooks Function({bool bookHash})
    >;
typedef $$ReadingSessionsTableCreateCompanionBuilder =
    ReadingSessionsCompanion Function({
      Value<int> id,
      required String uuid,
      required String bookHash,
      required DateTime start,
      required int durationSec,
      required String deviceId,
    });
typedef $$ReadingSessionsTableUpdateCompanionBuilder =
    ReadingSessionsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> bookHash,
      Value<DateTime> start,
      Value<int> durationSec,
      Value<String> deviceId,
    });

final class $$ReadingSessionsTableReferences
    extends
        BaseReferences<
          _$ReaderDatabase,
          $ReadingSessionsTable,
          ReadingSession
        > {
  $$ReadingSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BooksTable _bookHashTable(_$ReaderDatabase db) =>
      db.books.createAlias('reading_sessions__book_hash__books__file_hash');

  $$BooksTableProcessedTableManager get bookHash {
    final $_column = $_itemColumn<String>('book_hash')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.fileHash.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookHashTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingSessionsTableFilterComposer
    extends Composer<_$ReaderDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get bookHash {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookHash,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.fileHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingSessionsTableOrderingComposer
    extends Composer<_$ReaderDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookHash {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookHash,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.fileHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingSessionsTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookHash {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookHash,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.fileHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingSessionsTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $ReadingSessionsTable,
          ReadingSession,
          $$ReadingSessionsTableFilterComposer,
          $$ReadingSessionsTableOrderingComposer,
          $$ReadingSessionsTableAnnotationComposer,
          $$ReadingSessionsTableCreateCompanionBuilder,
          $$ReadingSessionsTableUpdateCompanionBuilder,
          (ReadingSession, $$ReadingSessionsTableReferences),
          ReadingSession,
          PrefetchHooks Function({bool bookHash})
        > {
  $$ReadingSessionsTableTableManager(
    _$ReaderDatabase db,
    $ReadingSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> bookHash = const Value.absent(),
                Value<DateTime> start = const Value.absent(),
                Value<int> durationSec = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
              }) => ReadingSessionsCompanion(
                id: id,
                uuid: uuid,
                bookHash: bookHash,
                start: start,
                durationSec: durationSec,
                deviceId: deviceId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String bookHash,
                required DateTime start,
                required int durationSec,
                required String deviceId,
              }) => ReadingSessionsCompanion.insert(
                id: id,
                uuid: uuid,
                bookHash: bookHash,
                start: start,
                durationSec: durationSec,
                deviceId: deviceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingSessionsTable, ReadingSession>(table),
                  $$ReadingSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookHash = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (bookHash) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bookHash,
                        referencedTable: $$ReadingSessionsTableReferences
                            ._bookHashTable(db),
                        referencedColumn: $$ReadingSessionsTableReferences
                            ._bookHashTable(db)
                            .fileHash,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReadingSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $ReadingSessionsTable,
      ReadingSession,
      $$ReadingSessionsTableFilterComposer,
      $$ReadingSessionsTableOrderingComposer,
      $$ReadingSessionsTableAnnotationComposer,
      $$ReadingSessionsTableCreateCompanionBuilder,
      $$ReadingSessionsTableUpdateCompanionBuilder,
      (ReadingSession, $$ReadingSessionsTableReferences),
      ReadingSession,
      PrefetchHooks Function({bool bookHash})
    >;
typedef $$TranslationCacheTableCreateCompanionBuilder =
    TranslationCacheCompanion Function({
      required String hash,
      required String provider,
      required String mode,
      required String targetLang,
      required String result,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$TranslationCacheTableUpdateCompanionBuilder =
    TranslationCacheCompanion Function({
      Value<String> hash,
      Value<String> provider,
      Value<String> mode,
      Value<String> targetLang,
      Value<String> result,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$TranslationCacheTableFilterComposer
    extends Composer<_$ReaderDatabase, $TranslationCacheTable> {
  $$TranslationCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetLang => $composableBuilder(
    column: $table.targetLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TranslationCacheTableOrderingComposer
    extends Composer<_$ReaderDatabase, $TranslationCacheTable> {
  $$TranslationCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetLang => $composableBuilder(
    column: $table.targetLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TranslationCacheTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $TranslationCacheTable> {
  $$TranslationCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get hash =>
      $composableBuilder(column: $table.hash, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get targetLang => $composableBuilder(
    column: $table.targetLang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TranslationCacheTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $TranslationCacheTable,
          CachedTranslation,
          $$TranslationCacheTableFilterComposer,
          $$TranslationCacheTableOrderingComposer,
          $$TranslationCacheTableAnnotationComposer,
          $$TranslationCacheTableCreateCompanionBuilder,
          $$TranslationCacheTableUpdateCompanionBuilder,
          (
            CachedTranslation,
            BaseReferences<
              _$ReaderDatabase,
              $TranslationCacheTable,
              CachedTranslation
            >,
          ),
          CachedTranslation,
          PrefetchHooks Function()
        > {
  $$TranslationCacheTableTableManager(
    _$ReaderDatabase db,
    $TranslationCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TranslationCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TranslationCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TranslationCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> hash = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> targetLang = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TranslationCacheCompanion(
                hash: hash,
                provider: provider,
                mode: mode,
                targetLang: targetLang,
                result: result,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String hash,
                required String provider,
                required String mode,
                required String targetLang,
                required String result,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TranslationCacheCompanion.insert(
                hash: hash,
                provider: provider,
                mode: mode,
                targetLang: targetLang,
                result: result,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TranslationCacheTable, CachedTranslation>(table),
                  BaseReferences<
                    _$ReaderDatabase,
                    $TranslationCacheTable,
                    CachedTranslation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TranslationCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $TranslationCacheTable,
      CachedTranslation,
      $$TranslationCacheTableFilterComposer,
      $$TranslationCacheTableOrderingComposer,
      $$TranslationCacheTableAnnotationComposer,
      $$TranslationCacheTableCreateCompanionBuilder,
      $$TranslationCacheTableUpdateCompanionBuilder,
      (
        CachedTranslation,
        BaseReferences<
          _$ReaderDatabase,
          $TranslationCacheTable,
          CachedTranslation
        >,
      ),
      CachedTranslation,
      PrefetchHooks Function()
    >;
typedef $$ProgressBaselinesTableCreateCompanionBuilder =
    ProgressBaselinesCompanion Function({
      required String peerId,
      required String bookHash,
      required String revision,
      Value<int> rowid,
    });
typedef $$ProgressBaselinesTableUpdateCompanionBuilder =
    ProgressBaselinesCompanion Function({
      Value<String> peerId,
      Value<String> bookHash,
      Value<String> revision,
      Value<int> rowid,
    });

final class $$ProgressBaselinesTableReferences
    extends
        BaseReferences<
          _$ReaderDatabase,
          $ProgressBaselinesTable,
          ProgressBaseline
        > {
  $$ProgressBaselinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BooksTable _bookHashTable(_$ReaderDatabase db) =>
      db.books.createAlias('progress_baselines__book_hash__books__file_hash');

  $$BooksTableProcessedTableManager get bookHash {
    final $_column = $_itemColumn<String>('book_hash')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.fileHash.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookHashTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProgressBaselinesTableFilterComposer
    extends Composer<_$ReaderDatabase, $ProgressBaselinesTable> {
  $$ProgressBaselinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get peerId => $composableBuilder(
    column: $table.peerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get bookHash {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookHash,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.fileHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgressBaselinesTableOrderingComposer
    extends Composer<_$ReaderDatabase, $ProgressBaselinesTable> {
  $$ProgressBaselinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get peerId => $composableBuilder(
    column: $table.peerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookHash {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookHash,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.fileHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgressBaselinesTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $ProgressBaselinesTable> {
  $$ProgressBaselinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get peerId =>
      $composableBuilder(column: $table.peerId, builder: (column) => column);

  GeneratedColumn<String> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookHash {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookHash,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.fileHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgressBaselinesTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $ProgressBaselinesTable,
          ProgressBaseline,
          $$ProgressBaselinesTableFilterComposer,
          $$ProgressBaselinesTableOrderingComposer,
          $$ProgressBaselinesTableAnnotationComposer,
          $$ProgressBaselinesTableCreateCompanionBuilder,
          $$ProgressBaselinesTableUpdateCompanionBuilder,
          (ProgressBaseline, $$ProgressBaselinesTableReferences),
          ProgressBaseline,
          PrefetchHooks Function({bool bookHash})
        > {
  $$ProgressBaselinesTableTableManager(
    _$ReaderDatabase db,
    $ProgressBaselinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgressBaselinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgressBaselinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgressBaselinesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> peerId = const Value.absent(),
                Value<String> bookHash = const Value.absent(),
                Value<String> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgressBaselinesCompanion(
                peerId: peerId,
                bookHash: bookHash,
                revision: revision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String peerId,
                required String bookHash,
                required String revision,
                Value<int> rowid = const Value.absent(),
              }) => ProgressBaselinesCompanion.insert(
                peerId: peerId,
                bookHash: bookHash,
                revision: revision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgressBaselinesTable, ProgressBaseline>(table),
                  $$ProgressBaselinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookHash = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (bookHash) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bookHash,
                        referencedTable: $$ProgressBaselinesTableReferences
                            ._bookHashTable(db),
                        referencedColumn: $$ProgressBaselinesTableReferences
                            ._bookHashTable(db)
                            .fileHash,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProgressBaselinesTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $ProgressBaselinesTable,
      ProgressBaseline,
      $$ProgressBaselinesTableFilterComposer,
      $$ProgressBaselinesTableOrderingComposer,
      $$ProgressBaselinesTableAnnotationComposer,
      $$ProgressBaselinesTableCreateCompanionBuilder,
      $$ProgressBaselinesTableUpdateCompanionBuilder,
      (ProgressBaseline, $$ProgressBaselinesTableReferences),
      ProgressBaseline,
      PrefetchHooks Function({bool bookHash})
    >;

class $ReaderDatabaseManager {
  final _$ReaderDatabase _db;
  $ReaderDatabaseManager(this._db);
  $$SeriesTableTableManager get series =>
      $$SeriesTableTableManager(_db, _db.series);
  $$BooksTableTableManager get books =>
      $$BooksTableTableManager(_db, _db.books);
  $$ProgressTableTableManager get progress =>
      $$ProgressTableTableManager(_db, _db.progress);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$ReadingSessionsTableTableManager get readingSessions =>
      $$ReadingSessionsTableTableManager(_db, _db.readingSessions);
  $$TranslationCacheTableTableManager get translationCache =>
      $$TranslationCacheTableTableManager(_db, _db.translationCache);
  $$ProgressBaselinesTableTableManager get progressBaselines =>
      $$ProgressBaselinesTableTableManager(_db, _db.progressBaselines);
}
