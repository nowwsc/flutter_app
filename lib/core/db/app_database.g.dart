// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BooksTable extends Books with TableInfo<$BooksTable, BookEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editionMeta = const VerificationMeta(
    'edition',
  );
  @override
  late final GeneratedColumn<String> edition = GeneratedColumn<String>(
    'edition',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BookFormatData, String> format =
      GeneratedColumn<String>(
        'format',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BookFormatData>($BooksTable.$converterformat);
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ParseStatusData, String>
  parseStatus = GeneratedColumn<String>(
    'parse_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  ).withConverter<ParseStatusData>($BooksTable.$converterparseStatus);
  static const VerificationMeta _parseQualityMeta = const VerificationMeta(
    'parseQuality',
  );
  @override
  late final GeneratedColumn<double> parseQuality = GeneratedColumn<double>(
    'parse_quality',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    author,
    edition,
    format,
    filePath,
    fileHash,
    pageCount,
    parseStatus,
    parseQuality,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('edition')) {
      context.handle(
        _editionMeta,
        edition.isAcceptableOrUnknown(data['edition']!, _editionMeta),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('file_hash')) {
      context.handle(
        _fileHashMeta,
        fileHash.isAcceptableOrUnknown(data['file_hash']!, _fileHashMeta),
      );
    } else if (isInserting) {
      context.missing(_fileHashMeta);
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    }
    if (data.containsKey('parse_quality')) {
      context.handle(
        _parseQualityMeta,
        parseQuality.isAcceptableOrUnknown(
          data['parse_quality']!,
          _parseQualityMeta,
        ),
      );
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      edition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition'],
      ),
      format: $BooksTable.$converterformat.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}format'],
        )!,
      ),
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      fileHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_hash'],
      )!,
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      ),
      parseStatus: $BooksTable.$converterparseStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}parse_status'],
        )!,
      ),
      parseQuality: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}parse_quality'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BooksTable createAlias(String alias) {
    return $BooksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BookFormatData, String, String> $converterformat =
      const EnumNameConverter<BookFormatData>(BookFormatData.values);
  static JsonTypeConverter2<ParseStatusData, String, String>
  $converterparseStatus = const EnumNameConverter<ParseStatusData>(
    ParseStatusData.values,
  );
}

class BookEntry extends DataClass implements Insertable<BookEntry> {
  final String id;
  final String title;
  final String? author;
  final String? edition;
  final BookFormatData format;
  final String filePath;
  final String fileHash;
  final int? pageCount;
  final ParseStatusData parseStatus;
  final double? parseQuality;
  final int createdAt;
  final int updatedAt;
  const BookEntry({
    required this.id,
    required this.title,
    this.author,
    this.edition,
    required this.format,
    required this.filePath,
    required this.fileHash,
    this.pageCount,
    required this.parseStatus,
    this.parseQuality,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || edition != null) {
      map['edition'] = Variable<String>(edition);
    }
    {
      map['format'] = Variable<String>(
        $BooksTable.$converterformat.toSql(format),
      );
    }
    map['file_path'] = Variable<String>(filePath);
    map['file_hash'] = Variable<String>(fileHash);
    if (!nullToAbsent || pageCount != null) {
      map['page_count'] = Variable<int>(pageCount);
    }
    {
      map['parse_status'] = Variable<String>(
        $BooksTable.$converterparseStatus.toSql(parseStatus),
      );
    }
    if (!nullToAbsent || parseQuality != null) {
      map['parse_quality'] = Variable<double>(parseQuality);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  BooksCompanion toCompanion(bool nullToAbsent) {
    return BooksCompanion(
      id: Value(id),
      title: Value(title),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      edition: edition == null && nullToAbsent
          ? const Value.absent()
          : Value(edition),
      format: Value(format),
      filePath: Value(filePath),
      fileHash: Value(fileHash),
      pageCount: pageCount == null && nullToAbsent
          ? const Value.absent()
          : Value(pageCount),
      parseStatus: Value(parseStatus),
      parseQuality: parseQuality == null && nullToAbsent
          ? const Value.absent()
          : Value(parseQuality),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BookEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookEntry(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String?>(json['author']),
      edition: serializer.fromJson<String?>(json['edition']),
      format: $BooksTable.$converterformat.fromJson(
        serializer.fromJson<String>(json['format']),
      ),
      filePath: serializer.fromJson<String>(json['filePath']),
      fileHash: serializer.fromJson<String>(json['fileHash']),
      pageCount: serializer.fromJson<int?>(json['pageCount']),
      parseStatus: $BooksTable.$converterparseStatus.fromJson(
        serializer.fromJson<String>(json['parseStatus']),
      ),
      parseQuality: serializer.fromJson<double?>(json['parseQuality']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String?>(author),
      'edition': serializer.toJson<String?>(edition),
      'format': serializer.toJson<String>(
        $BooksTable.$converterformat.toJson(format),
      ),
      'filePath': serializer.toJson<String>(filePath),
      'fileHash': serializer.toJson<String>(fileHash),
      'pageCount': serializer.toJson<int?>(pageCount),
      'parseStatus': serializer.toJson<String>(
        $BooksTable.$converterparseStatus.toJson(parseStatus),
      ),
      'parseQuality': serializer.toJson<double?>(parseQuality),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  BookEntry copyWith({
    String? id,
    String? title,
    Value<String?> author = const Value.absent(),
    Value<String?> edition = const Value.absent(),
    BookFormatData? format,
    String? filePath,
    String? fileHash,
    Value<int?> pageCount = const Value.absent(),
    ParseStatusData? parseStatus,
    Value<double?> parseQuality = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => BookEntry(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author.present ? author.value : this.author,
    edition: edition.present ? edition.value : this.edition,
    format: format ?? this.format,
    filePath: filePath ?? this.filePath,
    fileHash: fileHash ?? this.fileHash,
    pageCount: pageCount.present ? pageCount.value : this.pageCount,
    parseStatus: parseStatus ?? this.parseStatus,
    parseQuality: parseQuality.present ? parseQuality.value : this.parseQuality,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BookEntry copyWithCompanion(BooksCompanion data) {
    return BookEntry(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      edition: data.edition.present ? data.edition.value : this.edition,
      format: data.format.present ? data.format.value : this.format,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileHash: data.fileHash.present ? data.fileHash.value : this.fileHash,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      parseStatus: data.parseStatus.present
          ? data.parseStatus.value
          : this.parseStatus,
      parseQuality: data.parseQuality.present
          ? data.parseQuality.value
          : this.parseQuality,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookEntry(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('edition: $edition, ')
          ..write('format: $format, ')
          ..write('filePath: $filePath, ')
          ..write('fileHash: $fileHash, ')
          ..write('pageCount: $pageCount, ')
          ..write('parseStatus: $parseStatus, ')
          ..write('parseQuality: $parseQuality, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    author,
    edition,
    format,
    filePath,
    fileHash,
    pageCount,
    parseStatus,
    parseQuality,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookEntry &&
          other.id == this.id &&
          other.title == this.title &&
          other.author == this.author &&
          other.edition == this.edition &&
          other.format == this.format &&
          other.filePath == this.filePath &&
          other.fileHash == this.fileHash &&
          other.pageCount == this.pageCount &&
          other.parseStatus == this.parseStatus &&
          other.parseQuality == this.parseQuality &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BooksCompanion extends UpdateCompanion<BookEntry> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> author;
  final Value<String?> edition;
  final Value<BookFormatData> format;
  final Value<String> filePath;
  final Value<String> fileHash;
  final Value<int?> pageCount;
  final Value<ParseStatusData> parseStatus;
  final Value<double?> parseQuality;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const BooksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.edition = const Value.absent(),
    this.format = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileHash = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.parseStatus = const Value.absent(),
    this.parseQuality = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BooksCompanion.insert({
    required String id,
    required String title,
    this.author = const Value.absent(),
    this.edition = const Value.absent(),
    required BookFormatData format,
    required String filePath,
    required String fileHash,
    this.pageCount = const Value.absent(),
    this.parseStatus = const Value.absent(),
    this.parseQuality = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       format = Value(format),
       filePath = Value(filePath),
       fileHash = Value(fileHash),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BookEntry> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? edition,
    Expression<String>? format,
    Expression<String>? filePath,
    Expression<String>? fileHash,
    Expression<int>? pageCount,
    Expression<String>? parseStatus,
    Expression<double>? parseQuality,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (edition != null) 'edition': edition,
      if (format != null) 'format': format,
      if (filePath != null) 'file_path': filePath,
      if (fileHash != null) 'file_hash': fileHash,
      if (pageCount != null) 'page_count': pageCount,
      if (parseStatus != null) 'parse_status': parseStatus,
      if (parseQuality != null) 'parse_quality': parseQuality,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BooksCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? author,
    Value<String?>? edition,
    Value<BookFormatData>? format,
    Value<String>? filePath,
    Value<String>? fileHash,
    Value<int?>? pageCount,
    Value<ParseStatusData>? parseStatus,
    Value<double?>? parseQuality,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return BooksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      edition: edition ?? this.edition,
      format: format ?? this.format,
      filePath: filePath ?? this.filePath,
      fileHash: fileHash ?? this.fileHash,
      pageCount: pageCount ?? this.pageCount,
      parseStatus: parseStatus ?? this.parseStatus,
      parseQuality: parseQuality ?? this.parseQuality,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (edition.present) {
      map['edition'] = Variable<String>(edition.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(
        $BooksTable.$converterformat.toSql(format.value),
      );
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileHash.present) {
      map['file_hash'] = Variable<String>(fileHash.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (parseStatus.present) {
      map['parse_status'] = Variable<String>(
        $BooksTable.$converterparseStatus.toSql(parseStatus.value),
      );
    }
    if (parseQuality.present) {
      map['parse_quality'] = Variable<double>(parseQuality.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('edition: $edition, ')
          ..write('format: $format, ')
          ..write('filePath: $filePath, ')
          ..write('fileHash: $fileHash, ')
          ..write('pageCount: $pageCount, ')
          ..write('parseStatus: $parseStatus, ')
          ..write('parseQuality: $parseQuality, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChaptersTable extends Chapters
    with TableInfo<$ChaptersTable, ChapterEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES book (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chapter (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordinalMeta = const VerificationMeta(
    'ordinal',
  );
  @override
  late final GeneratedColumn<int> ordinal = GeneratedColumn<int>(
    'ordinal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _startPageMeta = const VerificationMeta(
    'startPage',
  );
  @override
  late final GeneratedColumn<int> startPage = GeneratedColumn<int>(
    'start_page',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endPageMeta = const VerificationMeta(
    'endPage',
  );
  @override
  late final GeneratedColumn<int> endPage = GeneratedColumn<int>(
    'end_page',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paragraphsMeta = const VerificationMeta(
    'paragraphs',
  );
  @override
  late final GeneratedColumn<String> paragraphs = GeneratedColumn<String>(
    'paragraphs',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    parentId,
    level,
    ordinal,
    title,
    startPage,
    endPage,
    path,
    paragraphs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapter';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('ordinal')) {
      context.handle(
        _ordinalMeta,
        ordinal.isAcceptableOrUnknown(data['ordinal']!, _ordinalMeta),
      );
    } else if (isInserting) {
      context.missing(_ordinalMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('start_page')) {
      context.handle(
        _startPageMeta,
        startPage.isAcceptableOrUnknown(data['start_page']!, _startPageMeta),
      );
    }
    if (data.containsKey('end_page')) {
      context.handle(
        _endPageMeta,
        endPage.isAcceptableOrUnknown(data['end_page']!, _endPageMeta),
      );
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('paragraphs')) {
      context.handle(
        _paragraphsMeta,
        paragraphs.isAcceptableOrUnknown(data['paragraphs']!, _paragraphsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChapterEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      ordinal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordinal'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_page'],
      ),
      endPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_page'],
      ),
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      paragraphs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paragraphs'],
      )!,
    );
  }

  @override
  $ChaptersTable createAlias(String alias) {
    return $ChaptersTable(attachedDatabase, alias);
  }
}

class ChapterEntry extends DataClass implements Insertable<ChapterEntry> {
  final String id;
  final String bookId;
  final String? parentId;
  final int level;
  final int ordinal;
  final String title;
  final int? startPage;
  final int? endPage;
  final String path;

  /// 本章原文段落，JSON 数组。原文锚点按段落文本指纹匹配。
  final String paragraphs;
  const ChapterEntry({
    required this.id,
    required this.bookId,
    this.parentId,
    required this.level,
    required this.ordinal,
    required this.title,
    this.startPage,
    this.endPage,
    required this.path,
    required this.paragraphs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['book_id'] = Variable<String>(bookId);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['level'] = Variable<int>(level);
    map['ordinal'] = Variable<int>(ordinal);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || startPage != null) {
      map['start_page'] = Variable<int>(startPage);
    }
    if (!nullToAbsent || endPage != null) {
      map['end_page'] = Variable<int>(endPage);
    }
    map['path'] = Variable<String>(path);
    map['paragraphs'] = Variable<String>(paragraphs);
    return map;
  }

  ChaptersCompanion toCompanion(bool nullToAbsent) {
    return ChaptersCompanion(
      id: Value(id),
      bookId: Value(bookId),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      level: Value(level),
      ordinal: Value(ordinal),
      title: Value(title),
      startPage: startPage == null && nullToAbsent
          ? const Value.absent()
          : Value(startPage),
      endPage: endPage == null && nullToAbsent
          ? const Value.absent()
          : Value(endPage),
      path: Value(path),
      paragraphs: Value(paragraphs),
    );
  }

  factory ChapterEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterEntry(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String>(json['bookId']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      level: serializer.fromJson<int>(json['level']),
      ordinal: serializer.fromJson<int>(json['ordinal']),
      title: serializer.fromJson<String>(json['title']),
      startPage: serializer.fromJson<int?>(json['startPage']),
      endPage: serializer.fromJson<int?>(json['endPage']),
      path: serializer.fromJson<String>(json['path']),
      paragraphs: serializer.fromJson<String>(json['paragraphs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String>(bookId),
      'parentId': serializer.toJson<String?>(parentId),
      'level': serializer.toJson<int>(level),
      'ordinal': serializer.toJson<int>(ordinal),
      'title': serializer.toJson<String>(title),
      'startPage': serializer.toJson<int?>(startPage),
      'endPage': serializer.toJson<int?>(endPage),
      'path': serializer.toJson<String>(path),
      'paragraphs': serializer.toJson<String>(paragraphs),
    };
  }

  ChapterEntry copyWith({
    String? id,
    String? bookId,
    Value<String?> parentId = const Value.absent(),
    int? level,
    int? ordinal,
    String? title,
    Value<int?> startPage = const Value.absent(),
    Value<int?> endPage = const Value.absent(),
    String? path,
    String? paragraphs,
  }) => ChapterEntry(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    parentId: parentId.present ? parentId.value : this.parentId,
    level: level ?? this.level,
    ordinal: ordinal ?? this.ordinal,
    title: title ?? this.title,
    startPage: startPage.present ? startPage.value : this.startPage,
    endPage: endPage.present ? endPage.value : this.endPage,
    path: path ?? this.path,
    paragraphs: paragraphs ?? this.paragraphs,
  );
  ChapterEntry copyWithCompanion(ChaptersCompanion data) {
    return ChapterEntry(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      level: data.level.present ? data.level.value : this.level,
      ordinal: data.ordinal.present ? data.ordinal.value : this.ordinal,
      title: data.title.present ? data.title.value : this.title,
      startPage: data.startPage.present ? data.startPage.value : this.startPage,
      endPage: data.endPage.present ? data.endPage.value : this.endPage,
      path: data.path.present ? data.path.value : this.path,
      paragraphs: data.paragraphs.present
          ? data.paragraphs.value
          : this.paragraphs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterEntry(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('parentId: $parentId, ')
          ..write('level: $level, ')
          ..write('ordinal: $ordinal, ')
          ..write('title: $title, ')
          ..write('startPage: $startPage, ')
          ..write('endPage: $endPage, ')
          ..write('path: $path, ')
          ..write('paragraphs: $paragraphs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    parentId,
    level,
    ordinal,
    title,
    startPage,
    endPage,
    path,
    paragraphs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterEntry &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.parentId == this.parentId &&
          other.level == this.level &&
          other.ordinal == this.ordinal &&
          other.title == this.title &&
          other.startPage == this.startPage &&
          other.endPage == this.endPage &&
          other.path == this.path &&
          other.paragraphs == this.paragraphs);
}

class ChaptersCompanion extends UpdateCompanion<ChapterEntry> {
  final Value<String> id;
  final Value<String> bookId;
  final Value<String?> parentId;
  final Value<int> level;
  final Value<int> ordinal;
  final Value<String> title;
  final Value<int?> startPage;
  final Value<int?> endPage;
  final Value<String> path;
  final Value<String> paragraphs;
  final Value<int> rowid;
  const ChaptersCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.parentId = const Value.absent(),
    this.level = const Value.absent(),
    this.ordinal = const Value.absent(),
    this.title = const Value.absent(),
    this.startPage = const Value.absent(),
    this.endPage = const Value.absent(),
    this.path = const Value.absent(),
    this.paragraphs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChaptersCompanion.insert({
    required String id,
    required String bookId,
    this.parentId = const Value.absent(),
    required int level,
    required int ordinal,
    required String title,
    this.startPage = const Value.absent(),
    this.endPage = const Value.absent(),
    required String path,
    this.paragraphs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bookId = Value(bookId),
       level = Value(level),
       ordinal = Value(ordinal),
       title = Value(title),
       path = Value(path);
  static Insertable<ChapterEntry> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<String>? parentId,
    Expression<int>? level,
    Expression<int>? ordinal,
    Expression<String>? title,
    Expression<int>? startPage,
    Expression<int>? endPage,
    Expression<String>? path,
    Expression<String>? paragraphs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (parentId != null) 'parent_id': parentId,
      if (level != null) 'level': level,
      if (ordinal != null) 'ordinal': ordinal,
      if (title != null) 'title': title,
      if (startPage != null) 'start_page': startPage,
      if (endPage != null) 'end_page': endPage,
      if (path != null) 'path': path,
      if (paragraphs != null) 'paragraphs': paragraphs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChaptersCompanion copyWith({
    Value<String>? id,
    Value<String>? bookId,
    Value<String?>? parentId,
    Value<int>? level,
    Value<int>? ordinal,
    Value<String>? title,
    Value<int?>? startPage,
    Value<int?>? endPage,
    Value<String>? path,
    Value<String>? paragraphs,
    Value<int>? rowid,
  }) {
    return ChaptersCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      parentId: parentId ?? this.parentId,
      level: level ?? this.level,
      ordinal: ordinal ?? this.ordinal,
      title: title ?? this.title,
      startPage: startPage ?? this.startPage,
      endPage: endPage ?? this.endPage,
      path: path ?? this.path,
      paragraphs: paragraphs ?? this.paragraphs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (ordinal.present) {
      map['ordinal'] = Variable<int>(ordinal.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startPage.present) {
      map['start_page'] = Variable<int>(startPage.value);
    }
    if (endPage.present) {
      map['end_page'] = Variable<int>(endPage.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (paragraphs.present) {
      map['paragraphs'] = Variable<String>(paragraphs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('parentId: $parentId, ')
          ..write('level: $level, ')
          ..write('ordinal: $ordinal, ')
          ..write('title: $title, ')
          ..write('startPage: $startPage, ')
          ..write('endPage: $endPage, ')
          ..write('path: $path, ')
          ..write('paragraphs: $paragraphs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NodesTable extends Nodes with TableInfo<$NodesTable, NodeEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES book (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chapter (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES node (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('level BETWEEN 1 AND 3'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anchorPathMeta = const VerificationMeta(
    'anchorPath',
  );
  @override
  late final GeneratedColumn<String> anchorPath = GeneratedColumn<String>(
    'anchor_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anchorTextMeta = const VerificationMeta(
    'anchorText',
  );
  @override
  late final GeneratedColumn<String> anchorText = GeneratedColumn<String>(
    'anchor_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anchorPageMeta = const VerificationMeta(
    'anchorPage',
  );
  @override
  late final GeneratedColumn<int> anchorPage = GeneratedColumn<int>(
    'anchor_page',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MasteryData, String> mastery =
      GeneratedColumn<String>(
        'mastery',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('unlearned'),
      ).withConverter<MasteryData>($NodesTable.$convertermastery);
  @override
  late final GeneratedColumnWithTypeConverter<NodeOriginData, String> origin =
      GeneratedColumn<String>(
        'origin',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<NodeOriginData>($NodesTable.$converterorigin);
  static const VerificationMeta _errorCountMeta = const VerificationMeta(
    'errorCount',
  );
  @override
  late final GeneratedColumn<int> errorCount = GeneratedColumn<int>(
    'error_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorAtMeta = const VerificationMeta(
    'lastErrorAt',
  );
  @override
  late final GeneratedColumn<int> lastErrorAt = GeneratedColumn<int>(
    'last_error_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<int> deleted = GeneratedColumn<int>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    chapterId,
    parentId,
    level,
    title,
    summary,
    anchorPath,
    anchorText,
    anchorPage,
    mastery,
    origin,
    errorCount,
    lastErrorAt,
    deleted,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'node';
  @override
  VerificationContext validateIntegrity(
    Insertable<NodeEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('anchor_path')) {
      context.handle(
        _anchorPathMeta,
        anchorPath.isAcceptableOrUnknown(data['anchor_path']!, _anchorPathMeta),
      );
    } else if (isInserting) {
      context.missing(_anchorPathMeta);
    }
    if (data.containsKey('anchor_text')) {
      context.handle(
        _anchorTextMeta,
        anchorText.isAcceptableOrUnknown(data['anchor_text']!, _anchorTextMeta),
      );
    }
    if (data.containsKey('anchor_page')) {
      context.handle(
        _anchorPageMeta,
        anchorPage.isAcceptableOrUnknown(data['anchor_page']!, _anchorPageMeta),
      );
    }
    if (data.containsKey('error_count')) {
      context.handle(
        _errorCountMeta,
        errorCount.isAcceptableOrUnknown(data['error_count']!, _errorCountMeta),
      );
    }
    if (data.containsKey('last_error_at')) {
      context.handle(
        _lastErrorAtMeta,
        lastErrorAt.isAcceptableOrUnknown(
          data['last_error_at']!,
          _lastErrorAtMeta,
        ),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NodeEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NodeEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      ),
      anchorPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor_path'],
      )!,
      anchorText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor_text'],
      ),
      anchorPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anchor_page'],
      ),
      mastery: $NodesTable.$convertermastery.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mastery'],
        )!,
      ),
      origin: $NodesTable.$converterorigin.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origin'],
        )!,
      ),
      errorCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}error_count'],
      )!,
      lastErrorAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_error_at'],
      ),
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NodesTable createAlias(String alias) {
    return $NodesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MasteryData, String, String> $convertermastery =
      const EnumNameConverter<MasteryData>(MasteryData.values);
  static JsonTypeConverter2<NodeOriginData, String, String> $converterorigin =
      const EnumNameConverter<NodeOriginData>(NodeOriginData.values);
}

class NodeEntry extends DataClass implements Insertable<NodeEntry> {
  final String id;
  final String bookId;
  final String chapterId;
  final String? parentId;
  final int level;
  final String title;
  final String? summary;
  final String anchorPath;
  final String? anchorText;
  final int? anchorPage;
  final MasteryData mastery;
  final NodeOriginData origin;
  final int errorCount;
  final int? lastErrorAt;
  final int deleted;
  final int createdAt;
  final int updatedAt;
  const NodeEntry({
    required this.id,
    required this.bookId,
    required this.chapterId,
    this.parentId,
    required this.level,
    required this.title,
    this.summary,
    required this.anchorPath,
    this.anchorText,
    this.anchorPage,
    required this.mastery,
    required this.origin,
    required this.errorCount,
    this.lastErrorAt,
    required this.deleted,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['book_id'] = Variable<String>(bookId);
    map['chapter_id'] = Variable<String>(chapterId);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['level'] = Variable<int>(level);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    map['anchor_path'] = Variable<String>(anchorPath);
    if (!nullToAbsent || anchorText != null) {
      map['anchor_text'] = Variable<String>(anchorText);
    }
    if (!nullToAbsent || anchorPage != null) {
      map['anchor_page'] = Variable<int>(anchorPage);
    }
    {
      map['mastery'] = Variable<String>(
        $NodesTable.$convertermastery.toSql(mastery),
      );
    }
    {
      map['origin'] = Variable<String>(
        $NodesTable.$converterorigin.toSql(origin),
      );
    }
    map['error_count'] = Variable<int>(errorCount);
    if (!nullToAbsent || lastErrorAt != null) {
      map['last_error_at'] = Variable<int>(lastErrorAt);
    }
    map['deleted'] = Variable<int>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  NodesCompanion toCompanion(bool nullToAbsent) {
    return NodesCompanion(
      id: Value(id),
      bookId: Value(bookId),
      chapterId: Value(chapterId),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      level: Value(level),
      title: Value(title),
      summary: summary == null && nullToAbsent
          ? const Value.absent()
          : Value(summary),
      anchorPath: Value(anchorPath),
      anchorText: anchorText == null && nullToAbsent
          ? const Value.absent()
          : Value(anchorText),
      anchorPage: anchorPage == null && nullToAbsent
          ? const Value.absent()
          : Value(anchorPage),
      mastery: Value(mastery),
      origin: Value(origin),
      errorCount: Value(errorCount),
      lastErrorAt: lastErrorAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorAt),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory NodeEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NodeEntry(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String>(json['bookId']),
      chapterId: serializer.fromJson<String>(json['chapterId']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      level: serializer.fromJson<int>(json['level']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String?>(json['summary']),
      anchorPath: serializer.fromJson<String>(json['anchorPath']),
      anchorText: serializer.fromJson<String?>(json['anchorText']),
      anchorPage: serializer.fromJson<int?>(json['anchorPage']),
      mastery: $NodesTable.$convertermastery.fromJson(
        serializer.fromJson<String>(json['mastery']),
      ),
      origin: $NodesTable.$converterorigin.fromJson(
        serializer.fromJson<String>(json['origin']),
      ),
      errorCount: serializer.fromJson<int>(json['errorCount']),
      lastErrorAt: serializer.fromJson<int?>(json['lastErrorAt']),
      deleted: serializer.fromJson<int>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String>(bookId),
      'chapterId': serializer.toJson<String>(chapterId),
      'parentId': serializer.toJson<String?>(parentId),
      'level': serializer.toJson<int>(level),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String?>(summary),
      'anchorPath': serializer.toJson<String>(anchorPath),
      'anchorText': serializer.toJson<String?>(anchorText),
      'anchorPage': serializer.toJson<int?>(anchorPage),
      'mastery': serializer.toJson<String>(
        $NodesTable.$convertermastery.toJson(mastery),
      ),
      'origin': serializer.toJson<String>(
        $NodesTable.$converterorigin.toJson(origin),
      ),
      'errorCount': serializer.toJson<int>(errorCount),
      'lastErrorAt': serializer.toJson<int?>(lastErrorAt),
      'deleted': serializer.toJson<int>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  NodeEntry copyWith({
    String? id,
    String? bookId,
    String? chapterId,
    Value<String?> parentId = const Value.absent(),
    int? level,
    String? title,
    Value<String?> summary = const Value.absent(),
    String? anchorPath,
    Value<String?> anchorText = const Value.absent(),
    Value<int?> anchorPage = const Value.absent(),
    MasteryData? mastery,
    NodeOriginData? origin,
    int? errorCount,
    Value<int?> lastErrorAt = const Value.absent(),
    int? deleted,
    int? createdAt,
    int? updatedAt,
  }) => NodeEntry(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    chapterId: chapterId ?? this.chapterId,
    parentId: parentId.present ? parentId.value : this.parentId,
    level: level ?? this.level,
    title: title ?? this.title,
    summary: summary.present ? summary.value : this.summary,
    anchorPath: anchorPath ?? this.anchorPath,
    anchorText: anchorText.present ? anchorText.value : this.anchorText,
    anchorPage: anchorPage.present ? anchorPage.value : this.anchorPage,
    mastery: mastery ?? this.mastery,
    origin: origin ?? this.origin,
    errorCount: errorCount ?? this.errorCount,
    lastErrorAt: lastErrorAt.present ? lastErrorAt.value : this.lastErrorAt,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NodeEntry copyWithCompanion(NodesCompanion data) {
    return NodeEntry(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      level: data.level.present ? data.level.value : this.level,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      anchorPath: data.anchorPath.present
          ? data.anchorPath.value
          : this.anchorPath,
      anchorText: data.anchorText.present
          ? data.anchorText.value
          : this.anchorText,
      anchorPage: data.anchorPage.present
          ? data.anchorPage.value
          : this.anchorPage,
      mastery: data.mastery.present ? data.mastery.value : this.mastery,
      origin: data.origin.present ? data.origin.value : this.origin,
      errorCount: data.errorCount.present
          ? data.errorCount.value
          : this.errorCount,
      lastErrorAt: data.lastErrorAt.present
          ? data.lastErrorAt.value
          : this.lastErrorAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NodeEntry(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('chapterId: $chapterId, ')
          ..write('parentId: $parentId, ')
          ..write('level: $level, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('anchorPath: $anchorPath, ')
          ..write('anchorText: $anchorText, ')
          ..write('anchorPage: $anchorPage, ')
          ..write('mastery: $mastery, ')
          ..write('origin: $origin, ')
          ..write('errorCount: $errorCount, ')
          ..write('lastErrorAt: $lastErrorAt, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    chapterId,
    parentId,
    level,
    title,
    summary,
    anchorPath,
    anchorText,
    anchorPage,
    mastery,
    origin,
    errorCount,
    lastErrorAt,
    deleted,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NodeEntry &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.chapterId == this.chapterId &&
          other.parentId == this.parentId &&
          other.level == this.level &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.anchorPath == this.anchorPath &&
          other.anchorText == this.anchorText &&
          other.anchorPage == this.anchorPage &&
          other.mastery == this.mastery &&
          other.origin == this.origin &&
          other.errorCount == this.errorCount &&
          other.lastErrorAt == this.lastErrorAt &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class NodesCompanion extends UpdateCompanion<NodeEntry> {
  final Value<String> id;
  final Value<String> bookId;
  final Value<String> chapterId;
  final Value<String?> parentId;
  final Value<int> level;
  final Value<String> title;
  final Value<String?> summary;
  final Value<String> anchorPath;
  final Value<String?> anchorText;
  final Value<int?> anchorPage;
  final Value<MasteryData> mastery;
  final Value<NodeOriginData> origin;
  final Value<int> errorCount;
  final Value<int?> lastErrorAt;
  final Value<int> deleted;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const NodesCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.parentId = const Value.absent(),
    this.level = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.anchorPath = const Value.absent(),
    this.anchorText = const Value.absent(),
    this.anchorPage = const Value.absent(),
    this.mastery = const Value.absent(),
    this.origin = const Value.absent(),
    this.errorCount = const Value.absent(),
    this.lastErrorAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NodesCompanion.insert({
    required String id,
    required String bookId,
    required String chapterId,
    this.parentId = const Value.absent(),
    required int level,
    required String title,
    this.summary = const Value.absent(),
    required String anchorPath,
    this.anchorText = const Value.absent(),
    this.anchorPage = const Value.absent(),
    this.mastery = const Value.absent(),
    required NodeOriginData origin,
    this.errorCount = const Value.absent(),
    this.lastErrorAt = const Value.absent(),
    this.deleted = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bookId = Value(bookId),
       chapterId = Value(chapterId),
       level = Value(level),
       title = Value(title),
       anchorPath = Value(anchorPath),
       origin = Value(origin),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<NodeEntry> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<String>? chapterId,
    Expression<String>? parentId,
    Expression<int>? level,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? anchorPath,
    Expression<String>? anchorText,
    Expression<int>? anchorPage,
    Expression<String>? mastery,
    Expression<String>? origin,
    Expression<int>? errorCount,
    Expression<int>? lastErrorAt,
    Expression<int>? deleted,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (parentId != null) 'parent_id': parentId,
      if (level != null) 'level': level,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (anchorPath != null) 'anchor_path': anchorPath,
      if (anchorText != null) 'anchor_text': anchorText,
      if (anchorPage != null) 'anchor_page': anchorPage,
      if (mastery != null) 'mastery': mastery,
      if (origin != null) 'origin': origin,
      if (errorCount != null) 'error_count': errorCount,
      if (lastErrorAt != null) 'last_error_at': lastErrorAt,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NodesCompanion copyWith({
    Value<String>? id,
    Value<String>? bookId,
    Value<String>? chapterId,
    Value<String?>? parentId,
    Value<int>? level,
    Value<String>? title,
    Value<String?>? summary,
    Value<String>? anchorPath,
    Value<String?>? anchorText,
    Value<int?>? anchorPage,
    Value<MasteryData>? mastery,
    Value<NodeOriginData>? origin,
    Value<int>? errorCount,
    Value<int?>? lastErrorAt,
    Value<int>? deleted,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return NodesCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      chapterId: chapterId ?? this.chapterId,
      parentId: parentId ?? this.parentId,
      level: level ?? this.level,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      anchorPath: anchorPath ?? this.anchorPath,
      anchorText: anchorText ?? this.anchorText,
      anchorPage: anchorPage ?? this.anchorPage,
      mastery: mastery ?? this.mastery,
      origin: origin ?? this.origin,
      errorCount: errorCount ?? this.errorCount,
      lastErrorAt: lastErrorAt ?? this.lastErrorAt,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (anchorPath.present) {
      map['anchor_path'] = Variable<String>(anchorPath.value);
    }
    if (anchorText.present) {
      map['anchor_text'] = Variable<String>(anchorText.value);
    }
    if (anchorPage.present) {
      map['anchor_page'] = Variable<int>(anchorPage.value);
    }
    if (mastery.present) {
      map['mastery'] = Variable<String>(
        $NodesTable.$convertermastery.toSql(mastery.value),
      );
    }
    if (origin.present) {
      map['origin'] = Variable<String>(
        $NodesTable.$converterorigin.toSql(origin.value),
      );
    }
    if (errorCount.present) {
      map['error_count'] = Variable<int>(errorCount.value);
    }
    if (lastErrorAt.present) {
      map['last_error_at'] = Variable<int>(lastErrorAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<int>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NodesCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('chapterId: $chapterId, ')
          ..write('parentId: $parentId, ')
          ..write('level: $level, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('anchorPath: $anchorPath, ')
          ..write('anchorText: $anchorText, ')
          ..write('anchorPage: $anchorPage, ')
          ..write('mastery: $mastery, ')
          ..write('origin: $origin, ')
          ..write('errorCount: $errorCount, ')
          ..write('lastErrorAt: $lastErrorAt, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ErrorRecordsTable extends ErrorRecords
    with TableInfo<$ErrorRecordsTable, ErrorRecordEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ErrorRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES book (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nodeIdMeta = const VerificationMeta('nodeId');
  @override
  late final GeneratedColumn<String> nodeId = GeneratedColumn<String>(
    'node_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES node (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _questionMeta = const VerificationMeta(
    'question',
  );
  @override
  late final GeneratedColumn<String> question = GeneratedColumn<String>(
    'question',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userAnswerMeta = const VerificationMeta(
    'userAnswer',
  );
  @override
  late final GeneratedColumn<String> userAnswer = GeneratedColumn<String>(
    'user_answer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctAnswerMeta = const VerificationMeta(
    'correctAnswer',
  );
  @override
  late final GeneratedColumn<String> correctAnswer = GeneratedColumn<String>(
    'correct_answer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorTypeMeta = const VerificationMeta(
    'errorType',
  );
  @override
  late final GeneratedColumn<String> errorType = GeneratedColumn<String>(
    'error_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<InputMethodData, String>
  inputMethod = GeneratedColumn<String>(
    'input_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<InputMethodData>($ErrorRecordsTable.$converterinputMethod);
  static const VerificationMeta _originalImageMeta = const VerificationMeta(
    'originalImage',
  );
  @override
  late final GeneratedColumn<String> originalImage = GeneratedColumn<String>(
    'original_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ocrConfidenceMeta = const VerificationMeta(
    'ocrConfidence',
  );
  @override
  late final GeneratedColumn<double> ocrConfidence = GeneratedColumn<double>(
    'ocr_confidence',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anchorPageMeta = const VerificationMeta(
    'anchorPage',
  );
  @override
  late final GeneratedColumn<int> anchorPage = GeneratedColumn<int>(
    'anchor_page',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewCountMeta = const VerificationMeta(
    'reviewCount',
  );
  @override
  late final GeneratedColumn<int> reviewCount = GeneratedColumn<int>(
    'review_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReviewResultData?, String>
  lastResult = GeneratedColumn<String>(
    'last_result',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ReviewResultData?>($ErrorRecordsTable.$converterlastResultn);
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<int> lastReviewedAt = GeneratedColumn<int>(
    'last_reviewed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiAdviceMeta = const VerificationMeta(
    'aiAdvice',
  );
  @override
  late final GeneratedColumn<String> aiAdvice = GeneratedColumn<String>(
    'ai_advice',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiDiagnosisMeta = const VerificationMeta(
    'aiDiagnosis',
  );
  @override
  late final GeneratedColumn<String> aiDiagnosis = GeneratedColumn<String>(
    'ai_diagnosis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiAnchorQuoteMeta = const VerificationMeta(
    'aiAnchorQuote',
  );
  @override
  late final GeneratedColumn<String> aiAnchorQuote = GeneratedColumn<String>(
    'ai_anchor_quote',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiConfidenceMeta = const VerificationMeta(
    'aiConfidence',
  );
  @override
  late final GeneratedColumn<double> aiConfidence = GeneratedColumn<double>(
    'ai_confidence',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diagnosisDoubtMeta = const VerificationMeta(
    'diagnosisDoubt',
  );
  @override
  late final GeneratedColumn<int> diagnosisDoubt = GeneratedColumn<int>(
    'diagnosis_doubt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    nodeId,
    question,
    userAnswer,
    correctAnswer,
    errorType,
    inputMethod,
    originalImage,
    ocrConfidence,
    anchorPage,
    occurredAt,
    reviewCount,
    lastResult,
    lastReviewedAt,
    aiAdvice,
    aiDiagnosis,
    aiAnchorQuote,
    aiConfidence,
    diagnosisDoubt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'error_record';
  @override
  VerificationContext validateIntegrity(
    Insertable<ErrorRecordEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('node_id')) {
      context.handle(
        _nodeIdMeta,
        nodeId.isAcceptableOrUnknown(data['node_id']!, _nodeIdMeta),
      );
    }
    if (data.containsKey('question')) {
      context.handle(
        _questionMeta,
        question.isAcceptableOrUnknown(data['question']!, _questionMeta),
      );
    } else if (isInserting) {
      context.missing(_questionMeta);
    }
    if (data.containsKey('user_answer')) {
      context.handle(
        _userAnswerMeta,
        userAnswer.isAcceptableOrUnknown(data['user_answer']!, _userAnswerMeta),
      );
    }
    if (data.containsKey('correct_answer')) {
      context.handle(
        _correctAnswerMeta,
        correctAnswer.isAcceptableOrUnknown(
          data['correct_answer']!,
          _correctAnswerMeta,
        ),
      );
    }
    if (data.containsKey('error_type')) {
      context.handle(
        _errorTypeMeta,
        errorType.isAcceptableOrUnknown(data['error_type']!, _errorTypeMeta),
      );
    }
    if (data.containsKey('original_image')) {
      context.handle(
        _originalImageMeta,
        originalImage.isAcceptableOrUnknown(
          data['original_image']!,
          _originalImageMeta,
        ),
      );
    }
    if (data.containsKey('ocr_confidence')) {
      context.handle(
        _ocrConfidenceMeta,
        ocrConfidence.isAcceptableOrUnknown(
          data['ocr_confidence']!,
          _ocrConfidenceMeta,
        ),
      );
    }
    if (data.containsKey('anchor_page')) {
      context.handle(
        _anchorPageMeta,
        anchorPage.isAcceptableOrUnknown(data['anchor_page']!, _anchorPageMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('review_count')) {
      context.handle(
        _reviewCountMeta,
        reviewCount.isAcceptableOrUnknown(
          data['review_count']!,
          _reviewCountMeta,
        ),
      );
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    }
    if (data.containsKey('ai_advice')) {
      context.handle(
        _aiAdviceMeta,
        aiAdvice.isAcceptableOrUnknown(data['ai_advice']!, _aiAdviceMeta),
      );
    }
    if (data.containsKey('ai_diagnosis')) {
      context.handle(
        _aiDiagnosisMeta,
        aiDiagnosis.isAcceptableOrUnknown(
          data['ai_diagnosis']!,
          _aiDiagnosisMeta,
        ),
      );
    }
    if (data.containsKey('ai_anchor_quote')) {
      context.handle(
        _aiAnchorQuoteMeta,
        aiAnchorQuote.isAcceptableOrUnknown(
          data['ai_anchor_quote']!,
          _aiAnchorQuoteMeta,
        ),
      );
    }
    if (data.containsKey('ai_confidence')) {
      context.handle(
        _aiConfidenceMeta,
        aiConfidence.isAcceptableOrUnknown(
          data['ai_confidence']!,
          _aiConfidenceMeta,
        ),
      );
    }
    if (data.containsKey('diagnosis_doubt')) {
      context.handle(
        _diagnosisDoubtMeta,
        diagnosisDoubt.isAcceptableOrUnknown(
          data['diagnosis_doubt']!,
          _diagnosisDoubtMeta,
        ),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ErrorRecordEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ErrorRecordEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      nodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_id'],
      ),
      question: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question'],
      )!,
      userAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_answer'],
      ),
      correctAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correct_answer'],
      ),
      errorType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_type'],
      ),
      inputMethod: $ErrorRecordsTable.$converterinputMethod.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}input_method'],
        )!,
      ),
      originalImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_image'],
      ),
      ocrConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ocr_confidence'],
      ),
      anchorPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anchor_page'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      reviewCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}review_count'],
      )!,
      lastResult: $ErrorRecordsTable.$converterlastResultn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last_result'],
        ),
      ),
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_reviewed_at'],
      ),
      aiAdvice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_advice'],
      ),
      aiDiagnosis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_diagnosis'],
      ),
      aiAnchorQuote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_anchor_quote'],
      ),
      aiConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ai_confidence'],
      ),
      diagnosisDoubt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diagnosis_doubt'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ErrorRecordsTable createAlias(String alias) {
    return $ErrorRecordsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<InputMethodData, String, String>
  $converterinputMethod = const EnumNameConverter<InputMethodData>(
    InputMethodData.values,
  );
  static JsonTypeConverter2<ReviewResultData, String, String>
  $converterlastResult = const EnumNameConverter<ReviewResultData>(
    ReviewResultData.values,
  );
  static JsonTypeConverter2<ReviewResultData?, String?, String?>
  $converterlastResultn = JsonTypeConverter2.asNullable($converterlastResult);
}

class ErrorRecordEntry extends DataClass
    implements Insertable<ErrorRecordEntry> {
  final String id;
  final String bookId;
  final String? nodeId;
  final String question;
  final String? userAnswer;
  final String? correctAnswer;
  final String? errorType;
  final InputMethodData inputMethod;
  final String? originalImage;
  final double? ocrConfidence;
  final int? anchorPage;
  final int occurredAt;
  final int reviewCount;
  final ReviewResultData? lastResult;
  final int? lastReviewedAt;
  final String? aiAdvice;

  /// T21 错题诊断：结构化诊断结果，随错题持久化，避免重复调用 AI。
  final String? aiDiagnosis;
  final String? aiAnchorQuote;
  final double? aiConfidence;

  /// 用户标记该诊断存疑，1 为存疑。
  final int diagnosisDoubt;
  final int createdAt;
  const ErrorRecordEntry({
    required this.id,
    required this.bookId,
    this.nodeId,
    required this.question,
    this.userAnswer,
    this.correctAnswer,
    this.errorType,
    required this.inputMethod,
    this.originalImage,
    this.ocrConfidence,
    this.anchorPage,
    required this.occurredAt,
    required this.reviewCount,
    this.lastResult,
    this.lastReviewedAt,
    this.aiAdvice,
    this.aiDiagnosis,
    this.aiAnchorQuote,
    this.aiConfidence,
    required this.diagnosisDoubt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['book_id'] = Variable<String>(bookId);
    if (!nullToAbsent || nodeId != null) {
      map['node_id'] = Variable<String>(nodeId);
    }
    map['question'] = Variable<String>(question);
    if (!nullToAbsent || userAnswer != null) {
      map['user_answer'] = Variable<String>(userAnswer);
    }
    if (!nullToAbsent || correctAnswer != null) {
      map['correct_answer'] = Variable<String>(correctAnswer);
    }
    if (!nullToAbsent || errorType != null) {
      map['error_type'] = Variable<String>(errorType);
    }
    {
      map['input_method'] = Variable<String>(
        $ErrorRecordsTable.$converterinputMethod.toSql(inputMethod),
      );
    }
    if (!nullToAbsent || originalImage != null) {
      map['original_image'] = Variable<String>(originalImage);
    }
    if (!nullToAbsent || ocrConfidence != null) {
      map['ocr_confidence'] = Variable<double>(ocrConfidence);
    }
    if (!nullToAbsent || anchorPage != null) {
      map['anchor_page'] = Variable<int>(anchorPage);
    }
    map['occurred_at'] = Variable<int>(occurredAt);
    map['review_count'] = Variable<int>(reviewCount);
    if (!nullToAbsent || lastResult != null) {
      map['last_result'] = Variable<String>(
        $ErrorRecordsTable.$converterlastResultn.toSql(lastResult),
      );
    }
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<int>(lastReviewedAt);
    }
    if (!nullToAbsent || aiAdvice != null) {
      map['ai_advice'] = Variable<String>(aiAdvice);
    }
    if (!nullToAbsent || aiDiagnosis != null) {
      map['ai_diagnosis'] = Variable<String>(aiDiagnosis);
    }
    if (!nullToAbsent || aiAnchorQuote != null) {
      map['ai_anchor_quote'] = Variable<String>(aiAnchorQuote);
    }
    if (!nullToAbsent || aiConfidence != null) {
      map['ai_confidence'] = Variable<double>(aiConfidence);
    }
    map['diagnosis_doubt'] = Variable<int>(diagnosisDoubt);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ErrorRecordsCompanion toCompanion(bool nullToAbsent) {
    return ErrorRecordsCompanion(
      id: Value(id),
      bookId: Value(bookId),
      nodeId: nodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(nodeId),
      question: Value(question),
      userAnswer: userAnswer == null && nullToAbsent
          ? const Value.absent()
          : Value(userAnswer),
      correctAnswer: correctAnswer == null && nullToAbsent
          ? const Value.absent()
          : Value(correctAnswer),
      errorType: errorType == null && nullToAbsent
          ? const Value.absent()
          : Value(errorType),
      inputMethod: Value(inputMethod),
      originalImage: originalImage == null && nullToAbsent
          ? const Value.absent()
          : Value(originalImage),
      ocrConfidence: ocrConfidence == null && nullToAbsent
          ? const Value.absent()
          : Value(ocrConfidence),
      anchorPage: anchorPage == null && nullToAbsent
          ? const Value.absent()
          : Value(anchorPage),
      occurredAt: Value(occurredAt),
      reviewCount: Value(reviewCount),
      lastResult: lastResult == null && nullToAbsent
          ? const Value.absent()
          : Value(lastResult),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      aiAdvice: aiAdvice == null && nullToAbsent
          ? const Value.absent()
          : Value(aiAdvice),
      aiDiagnosis: aiDiagnosis == null && nullToAbsent
          ? const Value.absent()
          : Value(aiDiagnosis),
      aiAnchorQuote: aiAnchorQuote == null && nullToAbsent
          ? const Value.absent()
          : Value(aiAnchorQuote),
      aiConfidence: aiConfidence == null && nullToAbsent
          ? const Value.absent()
          : Value(aiConfidence),
      diagnosisDoubt: Value(diagnosisDoubt),
      createdAt: Value(createdAt),
    );
  }

  factory ErrorRecordEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ErrorRecordEntry(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String>(json['bookId']),
      nodeId: serializer.fromJson<String?>(json['nodeId']),
      question: serializer.fromJson<String>(json['question']),
      userAnswer: serializer.fromJson<String?>(json['userAnswer']),
      correctAnswer: serializer.fromJson<String?>(json['correctAnswer']),
      errorType: serializer.fromJson<String?>(json['errorType']),
      inputMethod: $ErrorRecordsTable.$converterinputMethod.fromJson(
        serializer.fromJson<String>(json['inputMethod']),
      ),
      originalImage: serializer.fromJson<String?>(json['originalImage']),
      ocrConfidence: serializer.fromJson<double?>(json['ocrConfidence']),
      anchorPage: serializer.fromJson<int?>(json['anchorPage']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      reviewCount: serializer.fromJson<int>(json['reviewCount']),
      lastResult: $ErrorRecordsTable.$converterlastResultn.fromJson(
        serializer.fromJson<String?>(json['lastResult']),
      ),
      lastReviewedAt: serializer.fromJson<int?>(json['lastReviewedAt']),
      aiAdvice: serializer.fromJson<String?>(json['aiAdvice']),
      aiDiagnosis: serializer.fromJson<String?>(json['aiDiagnosis']),
      aiAnchorQuote: serializer.fromJson<String?>(json['aiAnchorQuote']),
      aiConfidence: serializer.fromJson<double?>(json['aiConfidence']),
      diagnosisDoubt: serializer.fromJson<int>(json['diagnosisDoubt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String>(bookId),
      'nodeId': serializer.toJson<String?>(nodeId),
      'question': serializer.toJson<String>(question),
      'userAnswer': serializer.toJson<String?>(userAnswer),
      'correctAnswer': serializer.toJson<String?>(correctAnswer),
      'errorType': serializer.toJson<String?>(errorType),
      'inputMethod': serializer.toJson<String>(
        $ErrorRecordsTable.$converterinputMethod.toJson(inputMethod),
      ),
      'originalImage': serializer.toJson<String?>(originalImage),
      'ocrConfidence': serializer.toJson<double?>(ocrConfidence),
      'anchorPage': serializer.toJson<int?>(anchorPage),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'reviewCount': serializer.toJson<int>(reviewCount),
      'lastResult': serializer.toJson<String?>(
        $ErrorRecordsTable.$converterlastResultn.toJson(lastResult),
      ),
      'lastReviewedAt': serializer.toJson<int?>(lastReviewedAt),
      'aiAdvice': serializer.toJson<String?>(aiAdvice),
      'aiDiagnosis': serializer.toJson<String?>(aiDiagnosis),
      'aiAnchorQuote': serializer.toJson<String?>(aiAnchorQuote),
      'aiConfidence': serializer.toJson<double?>(aiConfidence),
      'diagnosisDoubt': serializer.toJson<int>(diagnosisDoubt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  ErrorRecordEntry copyWith({
    String? id,
    String? bookId,
    Value<String?> nodeId = const Value.absent(),
    String? question,
    Value<String?> userAnswer = const Value.absent(),
    Value<String?> correctAnswer = const Value.absent(),
    Value<String?> errorType = const Value.absent(),
    InputMethodData? inputMethod,
    Value<String?> originalImage = const Value.absent(),
    Value<double?> ocrConfidence = const Value.absent(),
    Value<int?> anchorPage = const Value.absent(),
    int? occurredAt,
    int? reviewCount,
    Value<ReviewResultData?> lastResult = const Value.absent(),
    Value<int?> lastReviewedAt = const Value.absent(),
    Value<String?> aiAdvice = const Value.absent(),
    Value<String?> aiDiagnosis = const Value.absent(),
    Value<String?> aiAnchorQuote = const Value.absent(),
    Value<double?> aiConfidence = const Value.absent(),
    int? diagnosisDoubt,
    int? createdAt,
  }) => ErrorRecordEntry(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    nodeId: nodeId.present ? nodeId.value : this.nodeId,
    question: question ?? this.question,
    userAnswer: userAnswer.present ? userAnswer.value : this.userAnswer,
    correctAnswer: correctAnswer.present
        ? correctAnswer.value
        : this.correctAnswer,
    errorType: errorType.present ? errorType.value : this.errorType,
    inputMethod: inputMethod ?? this.inputMethod,
    originalImage: originalImage.present
        ? originalImage.value
        : this.originalImage,
    ocrConfidence: ocrConfidence.present
        ? ocrConfidence.value
        : this.ocrConfidence,
    anchorPage: anchorPage.present ? anchorPage.value : this.anchorPage,
    occurredAt: occurredAt ?? this.occurredAt,
    reviewCount: reviewCount ?? this.reviewCount,
    lastResult: lastResult.present ? lastResult.value : this.lastResult,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
    aiAdvice: aiAdvice.present ? aiAdvice.value : this.aiAdvice,
    aiDiagnosis: aiDiagnosis.present ? aiDiagnosis.value : this.aiDiagnosis,
    aiAnchorQuote: aiAnchorQuote.present
        ? aiAnchorQuote.value
        : this.aiAnchorQuote,
    aiConfidence: aiConfidence.present ? aiConfidence.value : this.aiConfidence,
    diagnosisDoubt: diagnosisDoubt ?? this.diagnosisDoubt,
    createdAt: createdAt ?? this.createdAt,
  );
  ErrorRecordEntry copyWithCompanion(ErrorRecordsCompanion data) {
    return ErrorRecordEntry(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      nodeId: data.nodeId.present ? data.nodeId.value : this.nodeId,
      question: data.question.present ? data.question.value : this.question,
      userAnswer: data.userAnswer.present
          ? data.userAnswer.value
          : this.userAnswer,
      correctAnswer: data.correctAnswer.present
          ? data.correctAnswer.value
          : this.correctAnswer,
      errorType: data.errorType.present ? data.errorType.value : this.errorType,
      inputMethod: data.inputMethod.present
          ? data.inputMethod.value
          : this.inputMethod,
      originalImage: data.originalImage.present
          ? data.originalImage.value
          : this.originalImage,
      ocrConfidence: data.ocrConfidence.present
          ? data.ocrConfidence.value
          : this.ocrConfidence,
      anchorPage: data.anchorPage.present
          ? data.anchorPage.value
          : this.anchorPage,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      reviewCount: data.reviewCount.present
          ? data.reviewCount.value
          : this.reviewCount,
      lastResult: data.lastResult.present
          ? data.lastResult.value
          : this.lastResult,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      aiAdvice: data.aiAdvice.present ? data.aiAdvice.value : this.aiAdvice,
      aiDiagnosis: data.aiDiagnosis.present
          ? data.aiDiagnosis.value
          : this.aiDiagnosis,
      aiAnchorQuote: data.aiAnchorQuote.present
          ? data.aiAnchorQuote.value
          : this.aiAnchorQuote,
      aiConfidence: data.aiConfidence.present
          ? data.aiConfidence.value
          : this.aiConfidence,
      diagnosisDoubt: data.diagnosisDoubt.present
          ? data.diagnosisDoubt.value
          : this.diagnosisDoubt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ErrorRecordEntry(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('nodeId: $nodeId, ')
          ..write('question: $question, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('correctAnswer: $correctAnswer, ')
          ..write('errorType: $errorType, ')
          ..write('inputMethod: $inputMethod, ')
          ..write('originalImage: $originalImage, ')
          ..write('ocrConfidence: $ocrConfidence, ')
          ..write('anchorPage: $anchorPage, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('lastResult: $lastResult, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('aiAdvice: $aiAdvice, ')
          ..write('aiDiagnosis: $aiDiagnosis, ')
          ..write('aiAnchorQuote: $aiAnchorQuote, ')
          ..write('aiConfidence: $aiConfidence, ')
          ..write('diagnosisDoubt: $diagnosisDoubt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    bookId,
    nodeId,
    question,
    userAnswer,
    correctAnswer,
    errorType,
    inputMethod,
    originalImage,
    ocrConfidence,
    anchorPage,
    occurredAt,
    reviewCount,
    lastResult,
    lastReviewedAt,
    aiAdvice,
    aiDiagnosis,
    aiAnchorQuote,
    aiConfidence,
    diagnosisDoubt,
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ErrorRecordEntry &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.nodeId == this.nodeId &&
          other.question == this.question &&
          other.userAnswer == this.userAnswer &&
          other.correctAnswer == this.correctAnswer &&
          other.errorType == this.errorType &&
          other.inputMethod == this.inputMethod &&
          other.originalImage == this.originalImage &&
          other.ocrConfidence == this.ocrConfidence &&
          other.anchorPage == this.anchorPage &&
          other.occurredAt == this.occurredAt &&
          other.reviewCount == this.reviewCount &&
          other.lastResult == this.lastResult &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.aiAdvice == this.aiAdvice &&
          other.aiDiagnosis == this.aiDiagnosis &&
          other.aiAnchorQuote == this.aiAnchorQuote &&
          other.aiConfidence == this.aiConfidence &&
          other.diagnosisDoubt == this.diagnosisDoubt &&
          other.createdAt == this.createdAt);
}

class ErrorRecordsCompanion extends UpdateCompanion<ErrorRecordEntry> {
  final Value<String> id;
  final Value<String> bookId;
  final Value<String?> nodeId;
  final Value<String> question;
  final Value<String?> userAnswer;
  final Value<String?> correctAnswer;
  final Value<String?> errorType;
  final Value<InputMethodData> inputMethod;
  final Value<String?> originalImage;
  final Value<double?> ocrConfidence;
  final Value<int?> anchorPage;
  final Value<int> occurredAt;
  final Value<int> reviewCount;
  final Value<ReviewResultData?> lastResult;
  final Value<int?> lastReviewedAt;
  final Value<String?> aiAdvice;
  final Value<String?> aiDiagnosis;
  final Value<String?> aiAnchorQuote;
  final Value<double?> aiConfidence;
  final Value<int> diagnosisDoubt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ErrorRecordsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.nodeId = const Value.absent(),
    this.question = const Value.absent(),
    this.userAnswer = const Value.absent(),
    this.correctAnswer = const Value.absent(),
    this.errorType = const Value.absent(),
    this.inputMethod = const Value.absent(),
    this.originalImage = const Value.absent(),
    this.ocrConfidence = const Value.absent(),
    this.anchorPage = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.reviewCount = const Value.absent(),
    this.lastResult = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.aiAdvice = const Value.absent(),
    this.aiDiagnosis = const Value.absent(),
    this.aiAnchorQuote = const Value.absent(),
    this.aiConfidence = const Value.absent(),
    this.diagnosisDoubt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ErrorRecordsCompanion.insert({
    required String id,
    required String bookId,
    this.nodeId = const Value.absent(),
    required String question,
    this.userAnswer = const Value.absent(),
    this.correctAnswer = const Value.absent(),
    this.errorType = const Value.absent(),
    required InputMethodData inputMethod,
    this.originalImage = const Value.absent(),
    this.ocrConfidence = const Value.absent(),
    this.anchorPage = const Value.absent(),
    required int occurredAt,
    this.reviewCount = const Value.absent(),
    this.lastResult = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.aiAdvice = const Value.absent(),
    this.aiDiagnosis = const Value.absent(),
    this.aiAnchorQuote = const Value.absent(),
    this.aiConfidence = const Value.absent(),
    this.diagnosisDoubt = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bookId = Value(bookId),
       question = Value(question),
       inputMethod = Value(inputMethod),
       occurredAt = Value(occurredAt),
       createdAt = Value(createdAt);
  static Insertable<ErrorRecordEntry> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<String>? nodeId,
    Expression<String>? question,
    Expression<String>? userAnswer,
    Expression<String>? correctAnswer,
    Expression<String>? errorType,
    Expression<String>? inputMethod,
    Expression<String>? originalImage,
    Expression<double>? ocrConfidence,
    Expression<int>? anchorPage,
    Expression<int>? occurredAt,
    Expression<int>? reviewCount,
    Expression<String>? lastResult,
    Expression<int>? lastReviewedAt,
    Expression<String>? aiAdvice,
    Expression<String>? aiDiagnosis,
    Expression<String>? aiAnchorQuote,
    Expression<double>? aiConfidence,
    Expression<int>? diagnosisDoubt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (nodeId != null) 'node_id': nodeId,
      if (question != null) 'question': question,
      if (userAnswer != null) 'user_answer': userAnswer,
      if (correctAnswer != null) 'correct_answer': correctAnswer,
      if (errorType != null) 'error_type': errorType,
      if (inputMethod != null) 'input_method': inputMethod,
      if (originalImage != null) 'original_image': originalImage,
      if (ocrConfidence != null) 'ocr_confidence': ocrConfidence,
      if (anchorPage != null) 'anchor_page': anchorPage,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (reviewCount != null) 'review_count': reviewCount,
      if (lastResult != null) 'last_result': lastResult,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (aiAdvice != null) 'ai_advice': aiAdvice,
      if (aiDiagnosis != null) 'ai_diagnosis': aiDiagnosis,
      if (aiAnchorQuote != null) 'ai_anchor_quote': aiAnchorQuote,
      if (aiConfidence != null) 'ai_confidence': aiConfidence,
      if (diagnosisDoubt != null) 'diagnosis_doubt': diagnosisDoubt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ErrorRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? bookId,
    Value<String?>? nodeId,
    Value<String>? question,
    Value<String?>? userAnswer,
    Value<String?>? correctAnswer,
    Value<String?>? errorType,
    Value<InputMethodData>? inputMethod,
    Value<String?>? originalImage,
    Value<double?>? ocrConfidence,
    Value<int?>? anchorPage,
    Value<int>? occurredAt,
    Value<int>? reviewCount,
    Value<ReviewResultData?>? lastResult,
    Value<int?>? lastReviewedAt,
    Value<String?>? aiAdvice,
    Value<String?>? aiDiagnosis,
    Value<String?>? aiAnchorQuote,
    Value<double?>? aiConfidence,
    Value<int>? diagnosisDoubt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ErrorRecordsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      nodeId: nodeId ?? this.nodeId,
      question: question ?? this.question,
      userAnswer: userAnswer ?? this.userAnswer,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      errorType: errorType ?? this.errorType,
      inputMethod: inputMethod ?? this.inputMethod,
      originalImage: originalImage ?? this.originalImage,
      ocrConfidence: ocrConfidence ?? this.ocrConfidence,
      anchorPage: anchorPage ?? this.anchorPage,
      occurredAt: occurredAt ?? this.occurredAt,
      reviewCount: reviewCount ?? this.reviewCount,
      lastResult: lastResult ?? this.lastResult,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      aiAdvice: aiAdvice ?? this.aiAdvice,
      aiDiagnosis: aiDiagnosis ?? this.aiDiagnosis,
      aiAnchorQuote: aiAnchorQuote ?? this.aiAnchorQuote,
      aiConfidence: aiConfidence ?? this.aiConfidence,
      diagnosisDoubt: diagnosisDoubt ?? this.diagnosisDoubt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (nodeId.present) {
      map['node_id'] = Variable<String>(nodeId.value);
    }
    if (question.present) {
      map['question'] = Variable<String>(question.value);
    }
    if (userAnswer.present) {
      map['user_answer'] = Variable<String>(userAnswer.value);
    }
    if (correctAnswer.present) {
      map['correct_answer'] = Variable<String>(correctAnswer.value);
    }
    if (errorType.present) {
      map['error_type'] = Variable<String>(errorType.value);
    }
    if (inputMethod.present) {
      map['input_method'] = Variable<String>(
        $ErrorRecordsTable.$converterinputMethod.toSql(inputMethod.value),
      );
    }
    if (originalImage.present) {
      map['original_image'] = Variable<String>(originalImage.value);
    }
    if (ocrConfidence.present) {
      map['ocr_confidence'] = Variable<double>(ocrConfidence.value);
    }
    if (anchorPage.present) {
      map['anchor_page'] = Variable<int>(anchorPage.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (reviewCount.present) {
      map['review_count'] = Variable<int>(reviewCount.value);
    }
    if (lastResult.present) {
      map['last_result'] = Variable<String>(
        $ErrorRecordsTable.$converterlastResultn.toSql(lastResult.value),
      );
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<int>(lastReviewedAt.value);
    }
    if (aiAdvice.present) {
      map['ai_advice'] = Variable<String>(aiAdvice.value);
    }
    if (aiDiagnosis.present) {
      map['ai_diagnosis'] = Variable<String>(aiDiagnosis.value);
    }
    if (aiAnchorQuote.present) {
      map['ai_anchor_quote'] = Variable<String>(aiAnchorQuote.value);
    }
    if (aiConfidence.present) {
      map['ai_confidence'] = Variable<double>(aiConfidence.value);
    }
    if (diagnosisDoubt.present) {
      map['diagnosis_doubt'] = Variable<int>(diagnosisDoubt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ErrorRecordsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('nodeId: $nodeId, ')
          ..write('question: $question, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('correctAnswer: $correctAnswer, ')
          ..write('errorType: $errorType, ')
          ..write('inputMethod: $inputMethod, ')
          ..write('originalImage: $originalImage, ')
          ..write('ocrConfidence: $ocrConfidence, ')
          ..write('anchorPage: $anchorPage, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('lastResult: $lastResult, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('aiAdvice: $aiAdvice, ')
          ..write('aiDiagnosis: $aiDiagnosis, ')
          ..write('aiAnchorQuote: $aiAnchorQuote, ')
          ..write('aiConfidence: $aiConfidence, ')
          ..write('diagnosisDoubt: $diagnosisDoubt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewLogsTable extends ReviewLogs
    with TableInfo<$ReviewLogsTable, ReviewLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nodeIdMeta = const VerificationMeta('nodeId');
  @override
  late final GeneratedColumn<String> nodeId = GeneratedColumn<String>(
    'node_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES node (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _errorIdMeta = const VerificationMeta(
    'errorId',
  );
  @override
  late final GeneratedColumn<String> errorId = GeneratedColumn<String>(
    'error_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES error_record (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _roundMeta = const VerificationMeta('round');
  @override
  late final GeneratedColumn<int> round = GeneratedColumn<int>(
    'round',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReviewResultData, String> result =
      GeneratedColumn<String>(
        'result',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ReviewResultData>($ReviewLogsTable.$converterresult);
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<int> reviewedAt = GeneratedColumn<int>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nodeId,
    errorId,
    round,
    result,
    reviewedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewLogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('node_id')) {
      context.handle(
        _nodeIdMeta,
        nodeId.isAcceptableOrUnknown(data['node_id']!, _nodeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeIdMeta);
    }
    if (data.containsKey('error_id')) {
      context.handle(
        _errorIdMeta,
        errorId.isAcceptableOrUnknown(data['error_id']!, _errorIdMeta),
      );
    }
    if (data.containsKey('round')) {
      context.handle(
        _roundMeta,
        round.isAcceptableOrUnknown(data['round']!, _roundMeta),
      );
    } else if (isInserting) {
      context.missing(_roundMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewLogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLogEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_id'],
      )!,
      errorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_id'],
      ),
      round: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}round'],
      )!,
      result: $ReviewLogsTable.$converterresult.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}result'],
        )!,
      ),
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviewed_at'],
      )!,
    );
  }

  @override
  $ReviewLogsTable createAlias(String alias) {
    return $ReviewLogsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ReviewResultData, String, String> $converterresult =
      const EnumNameConverter<ReviewResultData>(ReviewResultData.values);
}

class ReviewLogEntry extends DataClass implements Insertable<ReviewLogEntry> {
  final String id;
  final String nodeId;
  final String? errorId;
  final int round;
  final ReviewResultData result;
  final int reviewedAt;
  const ReviewLogEntry({
    required this.id,
    required this.nodeId,
    this.errorId,
    required this.round,
    required this.result,
    required this.reviewedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['node_id'] = Variable<String>(nodeId);
    if (!nullToAbsent || errorId != null) {
      map['error_id'] = Variable<String>(errorId);
    }
    map['round'] = Variable<int>(round);
    {
      map['result'] = Variable<String>(
        $ReviewLogsTable.$converterresult.toSql(result),
      );
    }
    map['reviewed_at'] = Variable<int>(reviewedAt);
    return map;
  }

  ReviewLogsCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogsCompanion(
      id: Value(id),
      nodeId: Value(nodeId),
      errorId: errorId == null && nullToAbsent
          ? const Value.absent()
          : Value(errorId),
      round: Value(round),
      result: Value(result),
      reviewedAt: Value(reviewedAt),
    );
  }

  factory ReviewLogEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLogEntry(
      id: serializer.fromJson<String>(json['id']),
      nodeId: serializer.fromJson<String>(json['nodeId']),
      errorId: serializer.fromJson<String?>(json['errorId']),
      round: serializer.fromJson<int>(json['round']),
      result: $ReviewLogsTable.$converterresult.fromJson(
        serializer.fromJson<String>(json['result']),
      ),
      reviewedAt: serializer.fromJson<int>(json['reviewedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nodeId': serializer.toJson<String>(nodeId),
      'errorId': serializer.toJson<String?>(errorId),
      'round': serializer.toJson<int>(round),
      'result': serializer.toJson<String>(
        $ReviewLogsTable.$converterresult.toJson(result),
      ),
      'reviewedAt': serializer.toJson<int>(reviewedAt),
    };
  }

  ReviewLogEntry copyWith({
    String? id,
    String? nodeId,
    Value<String?> errorId = const Value.absent(),
    int? round,
    ReviewResultData? result,
    int? reviewedAt,
  }) => ReviewLogEntry(
    id: id ?? this.id,
    nodeId: nodeId ?? this.nodeId,
    errorId: errorId.present ? errorId.value : this.errorId,
    round: round ?? this.round,
    result: result ?? this.result,
    reviewedAt: reviewedAt ?? this.reviewedAt,
  );
  ReviewLogEntry copyWithCompanion(ReviewLogsCompanion data) {
    return ReviewLogEntry(
      id: data.id.present ? data.id.value : this.id,
      nodeId: data.nodeId.present ? data.nodeId.value : this.nodeId,
      errorId: data.errorId.present ? data.errorId.value : this.errorId,
      round: data.round.present ? data.round.value : this.round,
      result: data.result.present ? data.result.value : this.result,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogEntry(')
          ..write('id: $id, ')
          ..write('nodeId: $nodeId, ')
          ..write('errorId: $errorId, ')
          ..write('round: $round, ')
          ..write('result: $result, ')
          ..write('reviewedAt: $reviewedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nodeId, errorId, round, result, reviewedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLogEntry &&
          other.id == this.id &&
          other.nodeId == this.nodeId &&
          other.errorId == this.errorId &&
          other.round == this.round &&
          other.result == this.result &&
          other.reviewedAt == this.reviewedAt);
}

class ReviewLogsCompanion extends UpdateCompanion<ReviewLogEntry> {
  final Value<String> id;
  final Value<String> nodeId;
  final Value<String?> errorId;
  final Value<int> round;
  final Value<ReviewResultData> result;
  final Value<int> reviewedAt;
  final Value<int> rowid;
  const ReviewLogsCompanion({
    this.id = const Value.absent(),
    this.nodeId = const Value.absent(),
    this.errorId = const Value.absent(),
    this.round = const Value.absent(),
    this.result = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewLogsCompanion.insert({
    required String id,
    required String nodeId,
    this.errorId = const Value.absent(),
    required int round,
    required ReviewResultData result,
    required int reviewedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nodeId = Value(nodeId),
       round = Value(round),
       result = Value(result),
       reviewedAt = Value(reviewedAt);
  static Insertable<ReviewLogEntry> custom({
    Expression<String>? id,
    Expression<String>? nodeId,
    Expression<String>? errorId,
    Expression<int>? round,
    Expression<String>? result,
    Expression<int>? reviewedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nodeId != null) 'node_id': nodeId,
      if (errorId != null) 'error_id': errorId,
      if (round != null) 'round': round,
      if (result != null) 'result': result,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? nodeId,
    Value<String?>? errorId,
    Value<int>? round,
    Value<ReviewResultData>? result,
    Value<int>? reviewedAt,
    Value<int>? rowid,
  }) {
    return ReviewLogsCompanion(
      id: id ?? this.id,
      nodeId: nodeId ?? this.nodeId,
      errorId: errorId ?? this.errorId,
      round: round ?? this.round,
      result: result ?? this.result,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nodeId.present) {
      map['node_id'] = Variable<String>(nodeId.value);
    }
    if (errorId.present) {
      map['error_id'] = Variable<String>(errorId.value);
    }
    if (round.present) {
      map['round'] = Variable<int>(round.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(
        $ReviewLogsTable.$converterresult.toSql(result.value),
      );
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<int>(reviewedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogsCompanion(')
          ..write('id: $id, ')
          ..write('nodeId: $nodeId, ')
          ..write('errorId: $errorId, ')
          ..write('round: $round, ')
          ..write('result: $result, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VariantsTable extends Variants
    with TableInfo<$VariantsTable, VariantEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VariantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nodeIdMeta = const VerificationMeta('nodeId');
  @override
  late final GeneratedColumn<String> nodeId = GeneratedColumn<String>(
    'node_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES node (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceErrorIdMeta = const VerificationMeta(
    'sourceErrorId',
  );
  @override
  late final GeneratedColumn<String> sourceErrorId = GeneratedColumn<String>(
    'source_error_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _questionMeta = const VerificationMeta(
    'question',
  );
  @override
  late final GeneratedColumn<String> question = GeneratedColumn<String>(
    'question',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<String> answer = GeneratedColumn<String>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anchorPageMeta = const VerificationMeta(
    'anchorPage',
  );
  @override
  late final GeneratedColumn<int> anchorPage = GeneratedColumn<int>(
    'anchor_page',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nodeId,
    sourceErrorId,
    question,
    answer,
    explanation,
    anchorPage,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'variant';
  @override
  VerificationContext validateIntegrity(
    Insertable<VariantEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('node_id')) {
      context.handle(
        _nodeIdMeta,
        nodeId.isAcceptableOrUnknown(data['node_id']!, _nodeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeIdMeta);
    }
    if (data.containsKey('source_error_id')) {
      context.handle(
        _sourceErrorIdMeta,
        sourceErrorId.isAcceptableOrUnknown(
          data['source_error_id']!,
          _sourceErrorIdMeta,
        ),
      );
    }
    if (data.containsKey('question')) {
      context.handle(
        _questionMeta,
        question.isAcceptableOrUnknown(data['question']!, _questionMeta),
      );
    } else if (isInserting) {
      context.missing(_questionMeta);
    }
    if (data.containsKey('answer')) {
      context.handle(
        _answerMeta,
        answer.isAcceptableOrUnknown(data['answer']!, _answerMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    }
    if (data.containsKey('anchor_page')) {
      context.handle(
        _anchorPageMeta,
        anchorPage.isAcceptableOrUnknown(data['anchor_page']!, _anchorPageMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VariantEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VariantEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_id'],
      )!,
      sourceErrorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_error_id'],
      ),
      question: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question'],
      )!,
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      ),
      anchorPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anchor_page'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $VariantsTable createAlias(String alias) {
    return $VariantsTable(attachedDatabase, alias);
  }
}

class VariantEntry extends DataClass implements Insertable<VariantEntry> {
  final String id;
  final String nodeId;
  final String? sourceErrorId;
  final String question;
  final String answer;
  final String? explanation;
  final int? anchorPage;
  final int createdAt;
  const VariantEntry({
    required this.id,
    required this.nodeId,
    this.sourceErrorId,
    required this.question,
    required this.answer,
    this.explanation,
    this.anchorPage,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['node_id'] = Variable<String>(nodeId);
    if (!nullToAbsent || sourceErrorId != null) {
      map['source_error_id'] = Variable<String>(sourceErrorId);
    }
    map['question'] = Variable<String>(question);
    map['answer'] = Variable<String>(answer);
    if (!nullToAbsent || explanation != null) {
      map['explanation'] = Variable<String>(explanation);
    }
    if (!nullToAbsent || anchorPage != null) {
      map['anchor_page'] = Variable<int>(anchorPage);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  VariantsCompanion toCompanion(bool nullToAbsent) {
    return VariantsCompanion(
      id: Value(id),
      nodeId: Value(nodeId),
      sourceErrorId: sourceErrorId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceErrorId),
      question: Value(question),
      answer: Value(answer),
      explanation: explanation == null && nullToAbsent
          ? const Value.absent()
          : Value(explanation),
      anchorPage: anchorPage == null && nullToAbsent
          ? const Value.absent()
          : Value(anchorPage),
      createdAt: Value(createdAt),
    );
  }

  factory VariantEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VariantEntry(
      id: serializer.fromJson<String>(json['id']),
      nodeId: serializer.fromJson<String>(json['nodeId']),
      sourceErrorId: serializer.fromJson<String?>(json['sourceErrorId']),
      question: serializer.fromJson<String>(json['question']),
      answer: serializer.fromJson<String>(json['answer']),
      explanation: serializer.fromJson<String?>(json['explanation']),
      anchorPage: serializer.fromJson<int?>(json['anchorPage']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nodeId': serializer.toJson<String>(nodeId),
      'sourceErrorId': serializer.toJson<String?>(sourceErrorId),
      'question': serializer.toJson<String>(question),
      'answer': serializer.toJson<String>(answer),
      'explanation': serializer.toJson<String?>(explanation),
      'anchorPage': serializer.toJson<int?>(anchorPage),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  VariantEntry copyWith({
    String? id,
    String? nodeId,
    Value<String?> sourceErrorId = const Value.absent(),
    String? question,
    String? answer,
    Value<String?> explanation = const Value.absent(),
    Value<int?> anchorPage = const Value.absent(),
    int? createdAt,
  }) => VariantEntry(
    id: id ?? this.id,
    nodeId: nodeId ?? this.nodeId,
    sourceErrorId: sourceErrorId.present
        ? sourceErrorId.value
        : this.sourceErrorId,
    question: question ?? this.question,
    answer: answer ?? this.answer,
    explanation: explanation.present ? explanation.value : this.explanation,
    anchorPage: anchorPage.present ? anchorPage.value : this.anchorPage,
    createdAt: createdAt ?? this.createdAt,
  );
  VariantEntry copyWithCompanion(VariantsCompanion data) {
    return VariantEntry(
      id: data.id.present ? data.id.value : this.id,
      nodeId: data.nodeId.present ? data.nodeId.value : this.nodeId,
      sourceErrorId: data.sourceErrorId.present
          ? data.sourceErrorId.value
          : this.sourceErrorId,
      question: data.question.present ? data.question.value : this.question,
      answer: data.answer.present ? data.answer.value : this.answer,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
      anchorPage: data.anchorPage.present
          ? data.anchorPage.value
          : this.anchorPage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VariantEntry(')
          ..write('id: $id, ')
          ..write('nodeId: $nodeId, ')
          ..write('sourceErrorId: $sourceErrorId, ')
          ..write('question: $question, ')
          ..write('answer: $answer, ')
          ..write('explanation: $explanation, ')
          ..write('anchorPage: $anchorPage, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nodeId,
    sourceErrorId,
    question,
    answer,
    explanation,
    anchorPage,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VariantEntry &&
          other.id == this.id &&
          other.nodeId == this.nodeId &&
          other.sourceErrorId == this.sourceErrorId &&
          other.question == this.question &&
          other.answer == this.answer &&
          other.explanation == this.explanation &&
          other.anchorPage == this.anchorPage &&
          other.createdAt == this.createdAt);
}

class VariantsCompanion extends UpdateCompanion<VariantEntry> {
  final Value<String> id;
  final Value<String> nodeId;
  final Value<String?> sourceErrorId;
  final Value<String> question;
  final Value<String> answer;
  final Value<String?> explanation;
  final Value<int?> anchorPage;
  final Value<int> createdAt;
  final Value<int> rowid;
  const VariantsCompanion({
    this.id = const Value.absent(),
    this.nodeId = const Value.absent(),
    this.sourceErrorId = const Value.absent(),
    this.question = const Value.absent(),
    this.answer = const Value.absent(),
    this.explanation = const Value.absent(),
    this.anchorPage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VariantsCompanion.insert({
    required String id,
    required String nodeId,
    this.sourceErrorId = const Value.absent(),
    required String question,
    required String answer,
    this.explanation = const Value.absent(),
    this.anchorPage = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nodeId = Value(nodeId),
       question = Value(question),
       answer = Value(answer),
       createdAt = Value(createdAt);
  static Insertable<VariantEntry> custom({
    Expression<String>? id,
    Expression<String>? nodeId,
    Expression<String>? sourceErrorId,
    Expression<String>? question,
    Expression<String>? answer,
    Expression<String>? explanation,
    Expression<int>? anchorPage,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nodeId != null) 'node_id': nodeId,
      if (sourceErrorId != null) 'source_error_id': sourceErrorId,
      if (question != null) 'question': question,
      if (answer != null) 'answer': answer,
      if (explanation != null) 'explanation': explanation,
      if (anchorPage != null) 'anchor_page': anchorPage,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VariantsCompanion copyWith({
    Value<String>? id,
    Value<String>? nodeId,
    Value<String?>? sourceErrorId,
    Value<String>? question,
    Value<String>? answer,
    Value<String?>? explanation,
    Value<int?>? anchorPage,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return VariantsCompanion(
      id: id ?? this.id,
      nodeId: nodeId ?? this.nodeId,
      sourceErrorId: sourceErrorId ?? this.sourceErrorId,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      explanation: explanation ?? this.explanation,
      anchorPage: anchorPage ?? this.anchorPage,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nodeId.present) {
      map['node_id'] = Variable<String>(nodeId.value);
    }
    if (sourceErrorId.present) {
      map['source_error_id'] = Variable<String>(sourceErrorId.value);
    }
    if (question.present) {
      map['question'] = Variable<String>(question.value);
    }
    if (answer.present) {
      map['answer'] = Variable<String>(answer.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (anchorPage.present) {
      map['anchor_page'] = Variable<int>(anchorPage.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VariantsCompanion(')
          ..write('id: $id, ')
          ..write('nodeId: $nodeId, ')
          ..write('sourceErrorId: $sourceErrorId, ')
          ..write('question: $question, ')
          ..write('answer: $answer, ')
          ..write('explanation: $explanation, ')
          ..write('anchorPage: $anchorPage, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetasTable extends SyncMetas
    with TableInfo<$SyncMetasTable, SyncMetaEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<int> dirty = GeneratedColumn<int>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [entity, entityId, dirty, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetaEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entity, entityId};
  @override
  SyncMetaEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetaEntry(
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dirty'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SyncMetasTable createAlias(String alias) {
    return $SyncMetasTable(attachedDatabase, alias);
  }
}

class SyncMetaEntry extends DataClass implements Insertable<SyncMetaEntry> {
  final String entity;
  final String entityId;
  final int dirty;
  final int updatedAt;
  const SyncMetaEntry({
    required this.entity,
    required this.entityId,
    required this.dirty,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity'] = Variable<String>(entity);
    map['entity_id'] = Variable<String>(entityId);
    map['dirty'] = Variable<int>(dirty);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  SyncMetasCompanion toCompanion(bool nullToAbsent) {
    return SyncMetasCompanion(
      entity: Value(entity),
      entityId: Value(entityId),
      dirty: Value(dirty),
      updatedAt: Value(updatedAt),
    );
  }

  factory SyncMetaEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetaEntry(
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<String>(json['entityId']),
      dirty: serializer.fromJson<int>(json['dirty']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<String>(entityId),
      'dirty': serializer.toJson<int>(dirty),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  SyncMetaEntry copyWith({
    String? entity,
    String? entityId,
    int? dirty,
    int? updatedAt,
  }) => SyncMetaEntry(
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    dirty: dirty ?? this.dirty,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SyncMetaEntry copyWithCompanion(SyncMetasCompanion data) {
    return SyncMetaEntry(
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaEntry(')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('dirty: $dirty, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entity, entityId, dirty, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetaEntry &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.dirty == this.dirty &&
          other.updatedAt == this.updatedAt);
}

class SyncMetasCompanion extends UpdateCompanion<SyncMetaEntry> {
  final Value<String> entity;
  final Value<String> entityId;
  final Value<int> dirty;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const SyncMetasCompanion({
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.dirty = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetasCompanion.insert({
    required String entity,
    required String entityId,
    this.dirty = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : entity = Value(entity),
       entityId = Value(entityId),
       updatedAt = Value(updatedAt);
  static Insertable<SyncMetaEntry> custom({
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<int>? dirty,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (dirty != null) 'dirty': dirty,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetasCompanion copyWith({
    Value<String>? entity,
    Value<String>? entityId,
    Value<int>? dirty,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return SyncMetasCompanion(
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      dirty: dirty ?? this.dirty,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<int>(dirty.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetasCompanion(')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('dirty: $dirty, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftsTable extends Drafts with TableInfo<$DraftsTable, DraftEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _questionMeta = const VerificationMeta(
    'question',
  );
  @override
  late final GeneratedColumn<String> question = GeneratedColumn<String>(
    'question',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _userAnswerMeta = const VerificationMeta(
    'userAnswer',
  );
  @override
  late final GeneratedColumn<String> userAnswer = GeneratedColumn<String>(
    'user_answer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctAnswerMeta = const VerificationMeta(
    'correctAnswer',
  );
  @override
  late final GeneratedColumn<String> correctAnswer = GeneratedColumn<String>(
    'correct_answer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorTypeMeta = const VerificationMeta(
    'errorType',
  );
  @override
  late final GeneratedColumn<String> errorType = GeneratedColumn<String>(
    'error_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nodeIdMeta = const VerificationMeta('nodeId');
  @override
  late final GeneratedColumn<String> nodeId = GeneratedColumn<String>(
    'node_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _inputMethodMeta = const VerificationMeta(
    'inputMethod',
  );
  @override
  late final GeneratedColumn<String> inputMethod = GeneratedColumn<String>(
    'input_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    question,
    userAnswer,
    correctAnswer,
    errorType,
    nodeId,
    imagePath,
    inputMethod,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('question')) {
      context.handle(
        _questionMeta,
        question.isAcceptableOrUnknown(data['question']!, _questionMeta),
      );
    }
    if (data.containsKey('user_answer')) {
      context.handle(
        _userAnswerMeta,
        userAnswer.isAcceptableOrUnknown(data['user_answer']!, _userAnswerMeta),
      );
    }
    if (data.containsKey('correct_answer')) {
      context.handle(
        _correctAnswerMeta,
        correctAnswer.isAcceptableOrUnknown(
          data['correct_answer']!,
          _correctAnswerMeta,
        ),
      );
    }
    if (data.containsKey('error_type')) {
      context.handle(
        _errorTypeMeta,
        errorType.isAcceptableOrUnknown(data['error_type']!, _errorTypeMeta),
      );
    }
    if (data.containsKey('node_id')) {
      context.handle(
        _nodeIdMeta,
        nodeId.isAcceptableOrUnknown(data['node_id']!, _nodeIdMeta),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('input_method')) {
      context.handle(
        _inputMethodMeta,
        inputMethod.isAcceptableOrUnknown(
          data['input_method']!,
          _inputMethodMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DraftEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      ),
      question: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question'],
      )!,
      userAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_answer'],
      ),
      correctAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correct_answer'],
      ),
      errorType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_type'],
      ),
      nodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_id'],
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      inputMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}input_method'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DraftsTable createAlias(String alias) {
    return $DraftsTable(attachedDatabase, alias);
  }
}

class DraftEntry extends DataClass implements Insertable<DraftEntry> {
  final String id;
  final String? bookId;
  final String question;
  final String? userAnswer;
  final String? correctAnswer;
  final String? errorType;
  final String? nodeId;
  final String? imagePath;
  final String? inputMethod;
  final int updatedAt;
  const DraftEntry({
    required this.id,
    this.bookId,
    required this.question,
    this.userAnswer,
    this.correctAnswer,
    this.errorType,
    this.nodeId,
    this.imagePath,
    this.inputMethod,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<String>(bookId);
    }
    map['question'] = Variable<String>(question);
    if (!nullToAbsent || userAnswer != null) {
      map['user_answer'] = Variable<String>(userAnswer);
    }
    if (!nullToAbsent || correctAnswer != null) {
      map['correct_answer'] = Variable<String>(correctAnswer);
    }
    if (!nullToAbsent || errorType != null) {
      map['error_type'] = Variable<String>(errorType);
    }
    if (!nullToAbsent || nodeId != null) {
      map['node_id'] = Variable<String>(nodeId);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    if (!nullToAbsent || inputMethod != null) {
      map['input_method'] = Variable<String>(inputMethod);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DraftsCompanion toCompanion(bool nullToAbsent) {
    return DraftsCompanion(
      id: Value(id),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      question: Value(question),
      userAnswer: userAnswer == null && nullToAbsent
          ? const Value.absent()
          : Value(userAnswer),
      correctAnswer: correctAnswer == null && nullToAbsent
          ? const Value.absent()
          : Value(correctAnswer),
      errorType: errorType == null && nullToAbsent
          ? const Value.absent()
          : Value(errorType),
      nodeId: nodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(nodeId),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      inputMethod: inputMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(inputMethod),
      updatedAt: Value(updatedAt),
    );
  }

  factory DraftEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftEntry(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String?>(json['bookId']),
      question: serializer.fromJson<String>(json['question']),
      userAnswer: serializer.fromJson<String?>(json['userAnswer']),
      correctAnswer: serializer.fromJson<String?>(json['correctAnswer']),
      errorType: serializer.fromJson<String?>(json['errorType']),
      nodeId: serializer.fromJson<String?>(json['nodeId']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      inputMethod: serializer.fromJson<String?>(json['inputMethod']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String?>(bookId),
      'question': serializer.toJson<String>(question),
      'userAnswer': serializer.toJson<String?>(userAnswer),
      'correctAnswer': serializer.toJson<String?>(correctAnswer),
      'errorType': serializer.toJson<String?>(errorType),
      'nodeId': serializer.toJson<String?>(nodeId),
      'imagePath': serializer.toJson<String?>(imagePath),
      'inputMethod': serializer.toJson<String?>(inputMethod),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DraftEntry copyWith({
    String? id,
    Value<String?> bookId = const Value.absent(),
    String? question,
    Value<String?> userAnswer = const Value.absent(),
    Value<String?> correctAnswer = const Value.absent(),
    Value<String?> errorType = const Value.absent(),
    Value<String?> nodeId = const Value.absent(),
    Value<String?> imagePath = const Value.absent(),
    Value<String?> inputMethod = const Value.absent(),
    int? updatedAt,
  }) => DraftEntry(
    id: id ?? this.id,
    bookId: bookId.present ? bookId.value : this.bookId,
    question: question ?? this.question,
    userAnswer: userAnswer.present ? userAnswer.value : this.userAnswer,
    correctAnswer: correctAnswer.present
        ? correctAnswer.value
        : this.correctAnswer,
    errorType: errorType.present ? errorType.value : this.errorType,
    nodeId: nodeId.present ? nodeId.value : this.nodeId,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    inputMethod: inputMethod.present ? inputMethod.value : this.inputMethod,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DraftEntry copyWithCompanion(DraftsCompanion data) {
    return DraftEntry(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      question: data.question.present ? data.question.value : this.question,
      userAnswer: data.userAnswer.present
          ? data.userAnswer.value
          : this.userAnswer,
      correctAnswer: data.correctAnswer.present
          ? data.correctAnswer.value
          : this.correctAnswer,
      errorType: data.errorType.present ? data.errorType.value : this.errorType,
      nodeId: data.nodeId.present ? data.nodeId.value : this.nodeId,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      inputMethod: data.inputMethod.present
          ? data.inputMethod.value
          : this.inputMethod,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftEntry(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('question: $question, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('correctAnswer: $correctAnswer, ')
          ..write('errorType: $errorType, ')
          ..write('nodeId: $nodeId, ')
          ..write('imagePath: $imagePath, ')
          ..write('inputMethod: $inputMethod, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    question,
    userAnswer,
    correctAnswer,
    errorType,
    nodeId,
    imagePath,
    inputMethod,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftEntry &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.question == this.question &&
          other.userAnswer == this.userAnswer &&
          other.correctAnswer == this.correctAnswer &&
          other.errorType == this.errorType &&
          other.nodeId == this.nodeId &&
          other.imagePath == this.imagePath &&
          other.inputMethod == this.inputMethod &&
          other.updatedAt == this.updatedAt);
}

class DraftsCompanion extends UpdateCompanion<DraftEntry> {
  final Value<String> id;
  final Value<String?> bookId;
  final Value<String> question;
  final Value<String?> userAnswer;
  final Value<String?> correctAnswer;
  final Value<String?> errorType;
  final Value<String?> nodeId;
  final Value<String?> imagePath;
  final Value<String?> inputMethod;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const DraftsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.question = const Value.absent(),
    this.userAnswer = const Value.absent(),
    this.correctAnswer = const Value.absent(),
    this.errorType = const Value.absent(),
    this.nodeId = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.inputMethod = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftsCompanion.insert({
    required String id,
    this.bookId = const Value.absent(),
    this.question = const Value.absent(),
    this.userAnswer = const Value.absent(),
    this.correctAnswer = const Value.absent(),
    this.errorType = const Value.absent(),
    this.nodeId = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.inputMethod = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt);
  static Insertable<DraftEntry> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<String>? question,
    Expression<String>? userAnswer,
    Expression<String>? correctAnswer,
    Expression<String>? errorType,
    Expression<String>? nodeId,
    Expression<String>? imagePath,
    Expression<String>? inputMethod,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (question != null) 'question': question,
      if (userAnswer != null) 'user_answer': userAnswer,
      if (correctAnswer != null) 'correct_answer': correctAnswer,
      if (errorType != null) 'error_type': errorType,
      if (nodeId != null) 'node_id': nodeId,
      if (imagePath != null) 'image_path': imagePath,
      if (inputMethod != null) 'input_method': inputMethod,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftsCompanion copyWith({
    Value<String>? id,
    Value<String?>? bookId,
    Value<String>? question,
    Value<String?>? userAnswer,
    Value<String?>? correctAnswer,
    Value<String?>? errorType,
    Value<String?>? nodeId,
    Value<String?>? imagePath,
    Value<String?>? inputMethod,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return DraftsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      question: question ?? this.question,
      userAnswer: userAnswer ?? this.userAnswer,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      errorType: errorType ?? this.errorType,
      nodeId: nodeId ?? this.nodeId,
      imagePath: imagePath ?? this.imagePath,
      inputMethod: inputMethod ?? this.inputMethod,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (question.present) {
      map['question'] = Variable<String>(question.value);
    }
    if (userAnswer.present) {
      map['user_answer'] = Variable<String>(userAnswer.value);
    }
    if (correctAnswer.present) {
      map['correct_answer'] = Variable<String>(correctAnswer.value);
    }
    if (errorType.present) {
      map['error_type'] = Variable<String>(errorType.value);
    }
    if (nodeId.present) {
      map['node_id'] = Variable<String>(nodeId.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (inputMethod.present) {
      map['input_method'] = Variable<String>(inputMethod.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('question: $question, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('correctAnswer: $correctAnswer, ')
          ..write('errorType: $errorType, ')
          ..write('nodeId: $nodeId, ')
          ..write('imagePath: $imagePath, ')
          ..write('inputMethod: $inputMethod, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BooksTable books = $BooksTable(this);
  late final $ChaptersTable chapters = $ChaptersTable(this);
  late final $NodesTable nodes = $NodesTable(this);
  late final $ErrorRecordsTable errorRecords = $ErrorRecordsTable(this);
  late final $ReviewLogsTable reviewLogs = $ReviewLogsTable(this);
  late final $VariantsTable variants = $VariantsTable(this);
  late final $SyncMetasTable syncMetas = $SyncMetasTable(this);
  late final $DraftsTable drafts = $DraftsTable(this);
  late final Index idxBookHash = Index(
    'idx_book_hash',
    'CREATE UNIQUE INDEX idx_book_hash ON book (file_hash)',
  );
  late final Index idxChapterBook = Index(
    'idx_chapter_book',
    'CREATE INDEX idx_chapter_book ON chapter (book_id, ordinal)',
  );
  late final Index idxNodeBook = Index(
    'idx_node_book',
    'CREATE INDEX idx_node_book ON node (book_id, chapter_id)',
  );
  late final Index idxNodeMastery = Index(
    'idx_node_mastery',
    'CREATE INDEX idx_node_mastery ON node (mastery)',
  );
  late final Index idxErrorNode = Index(
    'idx_error_node',
    'CREATE INDEX idx_error_node ON error_record (node_id, occurred_at)',
  );
  late final Index idxErrorBook = Index(
    'idx_error_book',
    'CREATE INDEX idx_error_book ON error_record (book_id, occurred_at)',
  );
  late final Index idxReviewNode = Index(
    'idx_review_node',
    'CREATE INDEX idx_review_node ON review_log (node_id, reviewed_at)',
  );
  late final Index idxDraftUpdated = Index(
    'idx_draft_updated',
    'CREATE INDEX idx_draft_updated ON draft (updated_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    books,
    chapters,
    nodes,
    errorRecords,
    reviewLogs,
    variants,
    syncMetas,
    drafts,
    idxBookHash,
    idxChapterBook,
    idxNodeBook,
    idxNodeMastery,
    idxErrorNode,
    idxErrorBook,
    idxReviewNode,
    idxDraftUpdated,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'book',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('chapter', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chapter',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('chapter', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'book',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('node', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chapter',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('node', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'node',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('node', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'book',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('error_record', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'node',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('error_record', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'node',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('review_log', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'error_record',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('review_log', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'node',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('variant', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$BooksTableCreateCompanionBuilder = BooksCompanion Function({
  required String id,
  required String title,
  Value<String?> author,
  Value<String?> edition,
  required BookFormatData format,
  required String filePath,
  required String fileHash,
  Value<int?> pageCount,
  Value<ParseStatusData> parseStatus,
  Value<double?> parseQuality,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$BooksTableUpdateCompanionBuilder = BooksCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String?> author,
  Value<String?> edition,
  Value<BookFormatData> format,
  Value<String> filePath,
  Value<String> fileHash,
  Value<int?> pageCount,
  Value<ParseStatusData> parseStatus,
  Value<double?> parseQuality,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$BooksTableReferences
    extends BaseReferences<_$AppDatabase, $BooksTable, BookEntry> {
  $$BooksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChaptersTable, List<ChapterEntry>>
  _chaptersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chapters,
    aliasName: 'book__id__chapter__book_id',
  );

  $$ChaptersTableProcessedTableManager get chaptersRefs {
    final manager = $$ChaptersTableTableManager(
      $_db,
      $_db.chapters,
    ).filter((f) => f.bookId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_chaptersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NodesTable, List<NodeEntry>> _nodesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.nodes,
    aliasName: 'book__id__node__book_id',
  );

  $$NodesTableProcessedTableManager get nodesRefs {
    final manager = $$NodesTableTableManager(
      $_db,
      $_db.nodes,
    ).filter((f) => f.bookId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_nodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ErrorRecordsTable, List<ErrorRecordEntry>>
  _errorRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.errorRecords,
    aliasName: 'book__id__error_record__book_id',
  );

  $$ErrorRecordsTableProcessedTableManager get errorRecordsRefs {
    final manager = $$ErrorRecordsTableTableManager(
      $_db,
      $_db.errorRecords,
    ).filter((f) => f.bookId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_errorRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BooksTableFilterComposer extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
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

  ColumnFilters<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BookFormatData, BookFormatData, String>
  get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileHash => $composableBuilder(
    column: $table.fileHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ParseStatusData, ParseStatusData, String>
  get parseStatus => $composableBuilder(
    column: $table.parseStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get parseQuality => $composableBuilder(
    column: $table.parseQuality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> chaptersRefs(
    Expression<bool> Function($$ChaptersTableFilterComposer f) f,
  ) {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableFilterComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> nodesRefs(
    Expression<bool> Function($$NodesTableFilterComposer f) f,
  ) {
    final $$NodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableFilterComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> errorRecordsRefs(
    Expression<bool> Function($$ErrorRecordsTableFilterComposer f) f,
  ) {
    final $$ErrorRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.errorRecords,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ErrorRecordsTableFilterComposer(
            $db: $db,
            $table: $db.errorRecords,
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
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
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

  ColumnOrderings<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileHash => $composableBuilder(
    column: $table.fileHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parseStatus => $composableBuilder(
    column: $table.parseStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get parseQuality => $composableBuilder(
    column: $table.parseQuality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get edition =>
      $composableBuilder(column: $table.edition, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BookFormatData, String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get fileHash =>
      $composableBuilder(column: $table.fileHash, builder: (column) => column);

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ParseStatusData, String> get parseStatus =>
      $composableBuilder(
        column: $table.parseStatus,
        builder: (column) => column,
      );

  GeneratedColumn<double> get parseQuality => $composableBuilder(
    column: $table.parseQuality,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> chaptersRefs<T extends Object>(
    Expression<T> Function($$ChaptersTableAnnotationComposer a) f,
  ) {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> nodesRefs<T extends Object>(
    Expression<T> Function($$NodesTableAnnotationComposer a) f,
  ) {
    final $$NodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableAnnotationComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> errorRecordsRefs<T extends Object>(
    Expression<T> Function($$ErrorRecordsTableAnnotationComposer a) f,
  ) {
    final $$ErrorRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.errorRecords,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ErrorRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.errorRecords,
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
          _$AppDatabase,
          $BooksTable,
          BookEntry,
          $$BooksTableFilterComposer,
          $$BooksTableOrderingComposer,
          $$BooksTableAnnotationComposer,
          $$BooksTableCreateCompanionBuilder,
          $$BooksTableUpdateCompanionBuilder,
          (BookEntry, $$BooksTableReferences),
          BookEntry,
          PrefetchHooks Function({
            bool chaptersRefs,
            bool nodesRefs,
            bool errorRecordsRefs,
          })
        > {
  $$BooksTableTableManager(_$AppDatabase db, $BooksTable table)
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
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> edition = const Value.absent(),
                Value<BookFormatData> format = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> fileHash = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
                Value<ParseStatusData> parseStatus = const Value.absent(),
                Value<double?> parseQuality = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BooksCompanion(
                id: id,
                title: title,
                author: author,
                edition: edition,
                format: format,
                filePath: filePath,
                fileHash: fileHash,
                pageCount: pageCount,
                parseStatus: parseStatus,
                parseQuality: parseQuality,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> author = const Value.absent(),
                Value<String?> edition = const Value.absent(),
                required BookFormatData format,
                required String filePath,
                required String fileHash,
                Value<int?> pageCount = const Value.absent(),
                Value<ParseStatusData> parseStatus = const Value.absent(),
                Value<double?> parseQuality = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BooksCompanion.insert(
                id: id,
                title: title,
                author: author,
                edition: edition,
                format: format,
                filePath: filePath,
                fileHash: fileHash,
                pageCount: pageCount,
                parseStatus: parseStatus,
                parseQuality: parseQuality,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BooksTable, BookEntry>(table),
                  $$BooksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                chaptersRefs = false,
                nodesRefs = false,
                errorRecordsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (chaptersRefs) db.chapters,
                    if (nodesRefs) db.nodes,
                    if (errorRecordsRefs) db.errorRecords,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (chaptersRefs)
                        await $_getPrefetchedDataByColumns<
                          BookEntry,
                          $BooksTable,
                          ChapterEntry,
                          $ChaptersTable
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._chaptersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).chaptersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'book_id',
                          typedResults: items,
                        ),
                      if (nodesRefs)
                        await $_getPrefetchedDataByColumns<
                          BookEntry,
                          $BooksTable,
                          NodeEntry,
                          $NodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._nodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(db, table, p0).nodesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'book_id',
                          typedResults: items,
                        ),
                      if (errorRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          BookEntry,
                          $BooksTable,
                          ErrorRecordEntry,
                          $ErrorRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._errorRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).errorRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'book_id',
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
      _$AppDatabase,
      $BooksTable,
      BookEntry,
      $$BooksTableFilterComposer,
      $$BooksTableOrderingComposer,
      $$BooksTableAnnotationComposer,
      $$BooksTableCreateCompanionBuilder,
      $$BooksTableUpdateCompanionBuilder,
      (BookEntry, $$BooksTableReferences),
      BookEntry,
      PrefetchHooks Function({
        bool chaptersRefs,
        bool nodesRefs,
        bool errorRecordsRefs,
      })
    >;
typedef $$ChaptersTableCreateCompanionBuilder = ChaptersCompanion Function({
  required String id,
  required String bookId,
  Value<String?> parentId,
  required int level,
  required int ordinal,
  required String title,
  Value<int?> startPage,
  Value<int?> endPage,
  required String path,
  Value<String> paragraphs,
  Value<int> rowid,
});
typedef $$ChaptersTableUpdateCompanionBuilder = ChaptersCompanion Function({
  Value<String> id,
  Value<String> bookId,
  Value<String?> parentId,
  Value<int> level,
  Value<int> ordinal,
  Value<String> title,
  Value<int?> startPage,
  Value<int?> endPage,
  Value<String> path,
  Value<String> paragraphs,
  Value<int> rowid,
});

final class $$ChaptersTableReferences
    extends BaseReferences<_$AppDatabase, $ChaptersTable, ChapterEntry> {
  $$ChaptersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('chapter__book_id__book__id');

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<String>('book_id')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ChaptersTable _parentIdTable(_$AppDatabase db) =>
      db.chapters.createAlias('chapter__parent_id__chapter__id');

  $$ChaptersTableProcessedTableManager? get parentId {
    final $_column = $_itemColumn<String>('parent_id');
    if ($_column == null) return null;
    final manager = $$ChaptersTableTableManager(
      $_db,
      $_db.chapters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$NodesTable, List<NodeEntry>> _nodesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.nodes,
    aliasName: 'chapter__id__node__chapter_id',
  );

  $$NodesTableProcessedTableManager get nodesRefs {
    final manager = $$NodesTableTableManager(
      $_db,
      $_db.nodes,
    ).filter((f) => f.chapterId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_nodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordinal => $composableBuilder(
    column: $table.ordinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startPage => $composableBuilder(
    column: $table.startPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endPage => $composableBuilder(
    column: $table.endPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paragraphs => $composableBuilder(
    column: $table.paragraphs,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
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

  $$ChaptersTableFilterComposer get parentId {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableFilterComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> nodesRefs(
    Expression<bool> Function($$NodesTableFilterComposer f) f,
  ) {
    final $$NodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.chapterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableFilterComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordinal => $composableBuilder(
    column: $table.ordinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startPage => $composableBuilder(
    column: $table.startPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endPage => $composableBuilder(
    column: $table.endPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paragraphs => $composableBuilder(
    column: $table.paragraphs,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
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

  $$ChaptersTableOrderingComposer get parentId {
    final $$ChaptersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableOrderingComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get startPage =>
      $composableBuilder(column: $table.startPage, builder: (column) => column);

  GeneratedColumn<int> get endPage =>
      $composableBuilder(column: $table.endPage, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get paragraphs => $composableBuilder(
    column: $table.paragraphs,
    builder: (column) => column,
  );

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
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

  $$ChaptersTableAnnotationComposer get parentId {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> nodesRefs<T extends Object>(
    Expression<T> Function($$NodesTableAnnotationComposer a) f,
  ) {
    final $$NodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.chapterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableAnnotationComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChaptersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChaptersTable,
          ChapterEntry,
          $$ChaptersTableFilterComposer,
          $$ChaptersTableOrderingComposer,
          $$ChaptersTableAnnotationComposer,
          $$ChaptersTableCreateCompanionBuilder,
          $$ChaptersTableUpdateCompanionBuilder,
          (ChapterEntry, $$ChaptersTableReferences),
          ChapterEntry,
          PrefetchHooks Function({bool bookId, bool parentId, bool nodesRefs})
        > {
  $$ChaptersTableTableManager(_$AppDatabase db, $ChaptersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> ordinal = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int?> startPage = const Value.absent(),
                Value<int?> endPage = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> paragraphs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChaptersCompanion(
                id: id,
                bookId: bookId,
                parentId: parentId,
                level: level,
                ordinal: ordinal,
                title: title,
                startPage: startPage,
                endPage: endPage,
                path: path,
                paragraphs: paragraphs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String bookId,
                Value<String?> parentId = const Value.absent(),
                required int level,
                required int ordinal,
                required String title,
                Value<int?> startPage = const Value.absent(),
                Value<int?> endPage = const Value.absent(),
                required String path,
                Value<String> paragraphs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChaptersCompanion.insert(
                id: id,
                bookId: bookId,
                parentId: parentId,
                level: level,
                ordinal: ordinal,
                title: title,
                startPage: startPage,
                endPage: endPage,
                path: path,
                paragraphs: paragraphs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChaptersTable, ChapterEntry>(table),
                  $$ChaptersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({bookId = false, parentId = false, nodesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (nodesRefs) db.nodes],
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
                        if (bookId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.bookId,
                            referencedTable: $$ChaptersTableReferences
                                ._bookIdTable(db),
                            referencedColumn: $$ChaptersTableReferences
                                ._bookIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (parentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parentId,
                            referencedTable: $$ChaptersTableReferences
                                ._parentIdTable(db),
                            referencedColumn: $$ChaptersTableReferences
                                ._parentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (nodesRefs)
                        await $_getPrefetchedDataByColumns<
                          ChapterEntry,
                          $ChaptersTable,
                          NodeEntry,
                          $NodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChaptersTableReferences
                              ._nodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChaptersTableReferences(
                                db,
                                table,
                                p0,
                              ).nodesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'chapter_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChaptersTable,
      ChapterEntry,
      $$ChaptersTableFilterComposer,
      $$ChaptersTableOrderingComposer,
      $$ChaptersTableAnnotationComposer,
      $$ChaptersTableCreateCompanionBuilder,
      $$ChaptersTableUpdateCompanionBuilder,
      (ChapterEntry, $$ChaptersTableReferences),
      ChapterEntry,
      PrefetchHooks Function({bool bookId, bool parentId, bool nodesRefs})
    >;
typedef $$NodesTableCreateCompanionBuilder = NodesCompanion Function({
  required String id,
  required String bookId,
  required String chapterId,
  Value<String?> parentId,
  required int level,
  required String title,
  Value<String?> summary,
  required String anchorPath,
  Value<String?> anchorText,
  Value<int?> anchorPage,
  Value<MasteryData> mastery,
  required NodeOriginData origin,
  Value<int> errorCount,
  Value<int?> lastErrorAt,
  Value<int> deleted,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$NodesTableUpdateCompanionBuilder = NodesCompanion Function({
  Value<String> id,
  Value<String> bookId,
  Value<String> chapterId,
  Value<String?> parentId,
  Value<int> level,
  Value<String> title,
  Value<String?> summary,
  Value<String> anchorPath,
  Value<String?> anchorText,
  Value<int?> anchorPage,
  Value<MasteryData> mastery,
  Value<NodeOriginData> origin,
  Value<int> errorCount,
  Value<int?> lastErrorAt,
  Value<int> deleted,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$NodesTableReferences
    extends BaseReferences<_$AppDatabase, $NodesTable, NodeEntry> {
  $$NodesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('node__book_id__book__id');

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<String>('book_id')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ChaptersTable _chapterIdTable(_$AppDatabase db) =>
      db.chapters.createAlias('node__chapter_id__chapter__id');

  $$ChaptersTableProcessedTableManager get chapterId {
    final $_column = $_itemColumn<String>('chapter_id')!;

    final manager = $$ChaptersTableTableManager(
      $_db,
      $_db.chapters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chapterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $NodesTable _parentIdTable(_$AppDatabase db) =>
      db.nodes.createAlias('node__parent_id__node__id');

  $$NodesTableProcessedTableManager? get parentId {
    final $_column = $_itemColumn<String>('parent_id');
    if ($_column == null) return null;
    final manager = $$NodesTableTableManager(
      $_db,
      $_db.nodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ErrorRecordsTable, List<ErrorRecordEntry>>
  _errorRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.errorRecords,
    aliasName: 'node__id__error_record__node_id',
  );

  $$ErrorRecordsTableProcessedTableManager get errorRecordsRefs {
    final manager = $$ErrorRecordsTableTableManager(
      $_db,
      $_db.errorRecords,
    ).filter((f) => f.nodeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_errorRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReviewLogsTable, List<ReviewLogEntry>>
  _reviewLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reviewLogs,
    aliasName: 'node__id__review_log__node_id',
  );

  $$ReviewLogsTableProcessedTableManager get reviewLogsRefs {
    final manager = $$ReviewLogsTableTableManager(
      $_db,
      $_db.reviewLogs,
    ).filter((f) => f.nodeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VariantsTable, List<VariantEntry>>
  _variantsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.variants,
    aliasName: 'node__id__variant__node_id',
  );

  $$VariantsTableProcessedTableManager get variantsRefs {
    final manager = $$VariantsTableTableManager(
      $_db,
      $_db.variants,
    ).filter((f) => f.nodeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_variantsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NodesTableFilterComposer extends Composer<_$AppDatabase, $NodesTable> {
  $$NodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchorPath => $composableBuilder(
    column: $table.anchorPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchorText => $composableBuilder(
    column: $table.anchorText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get anchorPage => $composableBuilder(
    column: $table.anchorPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MasteryData, MasteryData, String>
  get mastery => $composableBuilder(
    column: $table.mastery,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<NodeOriginData, NodeOriginData, String>
  get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get errorCount => $composableBuilder(
    column: $table.errorCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastErrorAt => $composableBuilder(
    column: $table.lastErrorAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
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

  $$ChaptersTableFilterComposer get chapterId {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableFilterComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$NodesTableFilterComposer get parentId {
    final $$NodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableFilterComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> errorRecordsRefs(
    Expression<bool> Function($$ErrorRecordsTableFilterComposer f) f,
  ) {
    final $$ErrorRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.errorRecords,
      getReferencedColumn: (t) => t.nodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ErrorRecordsTableFilterComposer(
            $db: $db,
            $table: $db.errorRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reviewLogsRefs(
    Expression<bool> Function($$ReviewLogsTableFilterComposer f) f,
  ) {
    final $$ReviewLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewLogs,
      getReferencedColumn: (t) => t.nodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewLogsTableFilterComposer(
            $db: $db,
            $table: $db.reviewLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> variantsRefs(
    Expression<bool> Function($$VariantsTableFilterComposer f) f,
  ) {
    final $$VariantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.variants,
      getReferencedColumn: (t) => t.nodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VariantsTableFilterComposer(
            $db: $db,
            $table: $db.variants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NodesTableOrderingComposer
    extends Composer<_$AppDatabase, $NodesTable> {
  $$NodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchorPath => $composableBuilder(
    column: $table.anchorPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchorText => $composableBuilder(
    column: $table.anchorText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anchorPage => $composableBuilder(
    column: $table.anchorPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mastery => $composableBuilder(
    column: $table.mastery,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get errorCount => $composableBuilder(
    column: $table.errorCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastErrorAt => $composableBuilder(
    column: $table.lastErrorAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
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

  $$ChaptersTableOrderingComposer get chapterId {
    final $$ChaptersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableOrderingComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$NodesTableOrderingComposer get parentId {
    final $$NodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableOrderingComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NodesTable> {
  $$NodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get anchorPath => $composableBuilder(
    column: $table.anchorPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get anchorText => $composableBuilder(
    column: $table.anchorText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get anchorPage => $composableBuilder(
    column: $table.anchorPage,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<MasteryData, String> get mastery =>
      $composableBuilder(column: $table.mastery, builder: (column) => column);

  GeneratedColumnWithTypeConverter<NodeOriginData, String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<int> get errorCount => $composableBuilder(
    column: $table.errorCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastErrorAt => $composableBuilder(
    column: $table.lastErrorAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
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

  $$ChaptersTableAnnotationComposer get chapterId {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$NodesTableAnnotationComposer get parentId {
    final $$NodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableAnnotationComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> errorRecordsRefs<T extends Object>(
    Expression<T> Function($$ErrorRecordsTableAnnotationComposer a) f,
  ) {
    final $$ErrorRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.errorRecords,
      getReferencedColumn: (t) => t.nodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ErrorRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.errorRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reviewLogsRefs<T extends Object>(
    Expression<T> Function($$ReviewLogsTableAnnotationComposer a) f,
  ) {
    final $$ReviewLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewLogs,
      getReferencedColumn: (t) => t.nodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> variantsRefs<T extends Object>(
    Expression<T> Function($$VariantsTableAnnotationComposer a) f,
  ) {
    final $$VariantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.variants,
      getReferencedColumn: (t) => t.nodeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VariantsTableAnnotationComposer(
            $db: $db,
            $table: $db.variants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NodesTable,
          NodeEntry,
          $$NodesTableFilterComposer,
          $$NodesTableOrderingComposer,
          $$NodesTableAnnotationComposer,
          $$NodesTableCreateCompanionBuilder,
          $$NodesTableUpdateCompanionBuilder,
          (NodeEntry, $$NodesTableReferences),
          NodeEntry,
          PrefetchHooks Function({
            bool bookId,
            bool chapterId,
            bool parentId,
            bool errorRecordsRefs,
            bool reviewLogsRefs,
            bool variantsRefs,
          })
        > {
  $$NodesTableTableManager(_$AppDatabase db, $NodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<String> chapterId = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> summary = const Value.absent(),
                Value<String> anchorPath = const Value.absent(),
                Value<String?> anchorText = const Value.absent(),
                Value<int?> anchorPage = const Value.absent(),
                Value<MasteryData> mastery = const Value.absent(),
                Value<NodeOriginData> origin = const Value.absent(),
                Value<int> errorCount = const Value.absent(),
                Value<int?> lastErrorAt = const Value.absent(),
                Value<int> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NodesCompanion(
                id: id,
                bookId: bookId,
                chapterId: chapterId,
                parentId: parentId,
                level: level,
                title: title,
                summary: summary,
                anchorPath: anchorPath,
                anchorText: anchorText,
                anchorPage: anchorPage,
                mastery: mastery,
                origin: origin,
                errorCount: errorCount,
                lastErrorAt: lastErrorAt,
                deleted: deleted,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String bookId,
                required String chapterId,
                Value<String?> parentId = const Value.absent(),
                required int level,
                required String title,
                Value<String?> summary = const Value.absent(),
                required String anchorPath,
                Value<String?> anchorText = const Value.absent(),
                Value<int?> anchorPage = const Value.absent(),
                Value<MasteryData> mastery = const Value.absent(),
                required NodeOriginData origin,
                Value<int> errorCount = const Value.absent(),
                Value<int?> lastErrorAt = const Value.absent(),
                Value<int> deleted = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => NodesCompanion.insert(
                id: id,
                bookId: bookId,
                chapterId: chapterId,
                parentId: parentId,
                level: level,
                title: title,
                summary: summary,
                anchorPath: anchorPath,
                anchorText: anchorText,
                anchorPage: anchorPage,
                mastery: mastery,
                origin: origin,
                errorCount: errorCount,
                lastErrorAt: lastErrorAt,
                deleted: deleted,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NodesTable, NodeEntry>(table),
                  $$NodesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                bookId = false,
                chapterId = false,
                parentId = false,
                errorRecordsRefs = false,
                reviewLogsRefs = false,
                variantsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (errorRecordsRefs) db.errorRecords,
                    if (reviewLogsRefs) db.reviewLogs,
                    if (variantsRefs) db.variants,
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
                        if (bookId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.bookId,
                            referencedTable: $$NodesTableReferences
                                ._bookIdTable(db),
                            referencedColumn: $$NodesTableReferences
                                ._bookIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (chapterId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.chapterId,
                            referencedTable: $$NodesTableReferences
                                ._chapterIdTable(db),
                            referencedColumn: $$NodesTableReferences
                                ._chapterIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (parentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parentId,
                            referencedTable: $$NodesTableReferences
                                ._parentIdTable(db),
                            referencedColumn: $$NodesTableReferences
                                ._parentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (errorRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          NodeEntry,
                          $NodesTable,
                          ErrorRecordEntry,
                          $ErrorRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$NodesTableReferences
                              ._errorRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NodesTableReferences(
                                db,
                                table,
                                p0,
                              ).errorRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'node_id',
                          typedResults: items,
                        ),
                      if (reviewLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          NodeEntry,
                          $NodesTable,
                          ReviewLogEntry,
                          $ReviewLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$NodesTableReferences
                              ._reviewLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NodesTableReferences(
                                db,
                                table,
                                p0,
                              ).reviewLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'node_id',
                          typedResults: items,
                        ),
                      if (variantsRefs)
                        await $_getPrefetchedDataByColumns<
                          NodeEntry,
                          $NodesTable,
                          VariantEntry,
                          $VariantsTable
                        >(
                          currentTable: table,
                          referencedTable: $$NodesTableReferences
                              ._variantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NodesTableReferences(
                                db,
                                table,
                                p0,
                              ).variantsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'node_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$NodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NodesTable,
      NodeEntry,
      $$NodesTableFilterComposer,
      $$NodesTableOrderingComposer,
      $$NodesTableAnnotationComposer,
      $$NodesTableCreateCompanionBuilder,
      $$NodesTableUpdateCompanionBuilder,
      (NodeEntry, $$NodesTableReferences),
      NodeEntry,
      PrefetchHooks Function({
        bool bookId,
        bool chapterId,
        bool parentId,
        bool errorRecordsRefs,
        bool reviewLogsRefs,
        bool variantsRefs,
      })
    >;
typedef $$ErrorRecordsTableCreateCompanionBuilder =
    ErrorRecordsCompanion Function({
      required String id,
      required String bookId,
      Value<String?> nodeId,
      required String question,
      Value<String?> userAnswer,
      Value<String?> correctAnswer,
      Value<String?> errorType,
      required InputMethodData inputMethod,
      Value<String?> originalImage,
      Value<double?> ocrConfidence,
      Value<int?> anchorPage,
      required int occurredAt,
      Value<int> reviewCount,
      Value<ReviewResultData?> lastResult,
      Value<int?> lastReviewedAt,
      Value<String?> aiAdvice,
      Value<String?> aiDiagnosis,
      Value<String?> aiAnchorQuote,
      Value<double?> aiConfidence,
      Value<int> diagnosisDoubt,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$ErrorRecordsTableUpdateCompanionBuilder =
    ErrorRecordsCompanion Function({
      Value<String> id,
      Value<String> bookId,
      Value<String?> nodeId,
      Value<String> question,
      Value<String?> userAnswer,
      Value<String?> correctAnswer,
      Value<String?> errorType,
      Value<InputMethodData> inputMethod,
      Value<String?> originalImage,
      Value<double?> ocrConfidence,
      Value<int?> anchorPage,
      Value<int> occurredAt,
      Value<int> reviewCount,
      Value<ReviewResultData?> lastResult,
      Value<int?> lastReviewedAt,
      Value<String?> aiAdvice,
      Value<String?> aiDiagnosis,
      Value<String?> aiAnchorQuote,
      Value<double?> aiConfidence,
      Value<int> diagnosisDoubt,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$ErrorRecordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ErrorRecordsTable, ErrorRecordEntry> {
  $$ErrorRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('error_record__book_id__book__id');

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<String>('book_id')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $NodesTable _nodeIdTable(_$AppDatabase db) =>
      db.nodes.createAlias('error_record__node_id__node__id');

  $$NodesTableProcessedTableManager? get nodeId {
    final $_column = $_itemColumn<String>('node_id');
    if ($_column == null) return null;
    final manager = $$NodesTableTableManager(
      $_db,
      $_db.nodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_nodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ReviewLogsTable, List<ReviewLogEntry>>
  _reviewLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reviewLogs,
    aliasName: 'error_record__id__review_log__error_id',
  );

  $$ReviewLogsTableProcessedTableManager get reviewLogsRefs {
    final manager = $$ReviewLogsTableTableManager(
      $_db,
      $_db.reviewLogs,
    ).filter((f) => f.errorId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ErrorRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ErrorRecordsTable> {
  $$ErrorRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorType => $composableBuilder(
    column: $table.errorType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<InputMethodData, InputMethodData, String>
  get inputMethod => $composableBuilder(
    column: $table.inputMethod,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get originalImage => $composableBuilder(
    column: $table.originalImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ocrConfidence => $composableBuilder(
    column: $table.ocrConfidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get anchorPage => $composableBuilder(
    column: $table.anchorPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ReviewResultData?, ReviewResultData, String>
  get lastResult => $composableBuilder(
    column: $table.lastResult,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiAdvice => $composableBuilder(
    column: $table.aiAdvice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiDiagnosis => $composableBuilder(
    column: $table.aiDiagnosis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiAnchorQuote => $composableBuilder(
    column: $table.aiAnchorQuote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get aiConfidence => $composableBuilder(
    column: $table.aiConfidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diagnosisDoubt => $composableBuilder(
    column: $table.diagnosisDoubt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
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

  $$NodesTableFilterComposer get nodeId {
    final $$NodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nodeId,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableFilterComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> reviewLogsRefs(
    Expression<bool> Function($$ReviewLogsTableFilterComposer f) f,
  ) {
    final $$ReviewLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewLogs,
      getReferencedColumn: (t) => t.errorId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewLogsTableFilterComposer(
            $db: $db,
            $table: $db.reviewLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ErrorRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ErrorRecordsTable> {
  $$ErrorRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorType => $composableBuilder(
    column: $table.errorType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputMethod => $composableBuilder(
    column: $table.inputMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalImage => $composableBuilder(
    column: $table.originalImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ocrConfidence => $composableBuilder(
    column: $table.ocrConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anchorPage => $composableBuilder(
    column: $table.anchorPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastResult => $composableBuilder(
    column: $table.lastResult,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiAdvice => $composableBuilder(
    column: $table.aiAdvice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiDiagnosis => $composableBuilder(
    column: $table.aiDiagnosis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiAnchorQuote => $composableBuilder(
    column: $table.aiAnchorQuote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get aiConfidence => $composableBuilder(
    column: $table.aiConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diagnosisDoubt => $composableBuilder(
    column: $table.diagnosisDoubt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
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

  $$NodesTableOrderingComposer get nodeId {
    final $$NodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nodeId,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableOrderingComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ErrorRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ErrorRecordsTable> {
  $$ErrorRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get question =>
      $composableBuilder(column: $table.question, builder: (column) => column);

  GeneratedColumn<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorType =>
      $composableBuilder(column: $table.errorType, builder: (column) => column);

  GeneratedColumnWithTypeConverter<InputMethodData, String> get inputMethod =>
      $composableBuilder(
        column: $table.inputMethod,
        builder: (column) => column,
      );

  GeneratedColumn<String> get originalImage => $composableBuilder(
    column: $table.originalImage,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ocrConfidence => $composableBuilder(
    column: $table.ocrConfidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get anchorPage => $composableBuilder(
    column: $table.anchorPage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ReviewResultData?, String> get lastResult =>
      $composableBuilder(
        column: $table.lastResult,
        builder: (column) => column,
      );

  GeneratedColumn<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiAdvice =>
      $composableBuilder(column: $table.aiAdvice, builder: (column) => column);

  GeneratedColumn<String> get aiDiagnosis => $composableBuilder(
    column: $table.aiDiagnosis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiAnchorQuote => $composableBuilder(
    column: $table.aiAnchorQuote,
    builder: (column) => column,
  );

  GeneratedColumn<double> get aiConfidence => $composableBuilder(
    column: $table.aiConfidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diagnosisDoubt => $composableBuilder(
    column: $table.diagnosisDoubt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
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

  $$NodesTableAnnotationComposer get nodeId {
    final $$NodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nodeId,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableAnnotationComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> reviewLogsRefs<T extends Object>(
    Expression<T> Function($$ReviewLogsTableAnnotationComposer a) f,
  ) {
    final $$ReviewLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewLogs,
      getReferencedColumn: (t) => t.errorId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ErrorRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ErrorRecordsTable,
          ErrorRecordEntry,
          $$ErrorRecordsTableFilterComposer,
          $$ErrorRecordsTableOrderingComposer,
          $$ErrorRecordsTableAnnotationComposer,
          $$ErrorRecordsTableCreateCompanionBuilder,
          $$ErrorRecordsTableUpdateCompanionBuilder,
          (ErrorRecordEntry, $$ErrorRecordsTableReferences),
          ErrorRecordEntry,
          PrefetchHooks Function({
            bool bookId,
            bool nodeId,
            bool reviewLogsRefs,
          })
        > {
  $$ErrorRecordsTableTableManager(_$AppDatabase db, $ErrorRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ErrorRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ErrorRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ErrorRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<String?> nodeId = const Value.absent(),
                Value<String> question = const Value.absent(),
                Value<String?> userAnswer = const Value.absent(),
                Value<String?> correctAnswer = const Value.absent(),
                Value<String?> errorType = const Value.absent(),
                Value<InputMethodData> inputMethod = const Value.absent(),
                Value<String?> originalImage = const Value.absent(),
                Value<double?> ocrConfidence = const Value.absent(),
                Value<int?> anchorPage = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<int> reviewCount = const Value.absent(),
                Value<ReviewResultData?> lastResult = const Value.absent(),
                Value<int?> lastReviewedAt = const Value.absent(),
                Value<String?> aiAdvice = const Value.absent(),
                Value<String?> aiDiagnosis = const Value.absent(),
                Value<String?> aiAnchorQuote = const Value.absent(),
                Value<double?> aiConfidence = const Value.absent(),
                Value<int> diagnosisDoubt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ErrorRecordsCompanion(
                id: id,
                bookId: bookId,
                nodeId: nodeId,
                question: question,
                userAnswer: userAnswer,
                correctAnswer: correctAnswer,
                errorType: errorType,
                inputMethod: inputMethod,
                originalImage: originalImage,
                ocrConfidence: ocrConfidence,
                anchorPage: anchorPage,
                occurredAt: occurredAt,
                reviewCount: reviewCount,
                lastResult: lastResult,
                lastReviewedAt: lastReviewedAt,
                aiAdvice: aiAdvice,
                aiDiagnosis: aiDiagnosis,
                aiAnchorQuote: aiAnchorQuote,
                aiConfidence: aiConfidence,
                diagnosisDoubt: diagnosisDoubt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String bookId,
                Value<String?> nodeId = const Value.absent(),
                required String question,
                Value<String?> userAnswer = const Value.absent(),
                Value<String?> correctAnswer = const Value.absent(),
                Value<String?> errorType = const Value.absent(),
                required InputMethodData inputMethod,
                Value<String?> originalImage = const Value.absent(),
                Value<double?> ocrConfidence = const Value.absent(),
                Value<int?> anchorPage = const Value.absent(),
                required int occurredAt,
                Value<int> reviewCount = const Value.absent(),
                Value<ReviewResultData?> lastResult = const Value.absent(),
                Value<int?> lastReviewedAt = const Value.absent(),
                Value<String?> aiAdvice = const Value.absent(),
                Value<String?> aiDiagnosis = const Value.absent(),
                Value<String?> aiAnchorQuote = const Value.absent(),
                Value<double?> aiConfidence = const Value.absent(),
                Value<int> diagnosisDoubt = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ErrorRecordsCompanion.insert(
                id: id,
                bookId: bookId,
                nodeId: nodeId,
                question: question,
                userAnswer: userAnswer,
                correctAnswer: correctAnswer,
                errorType: errorType,
                inputMethod: inputMethod,
                originalImage: originalImage,
                ocrConfidence: ocrConfidence,
                anchorPage: anchorPage,
                occurredAt: occurredAt,
                reviewCount: reviewCount,
                lastResult: lastResult,
                lastReviewedAt: lastReviewedAt,
                aiAdvice: aiAdvice,
                aiDiagnosis: aiDiagnosis,
                aiAnchorQuote: aiAnchorQuote,
                aiConfidence: aiConfidence,
                diagnosisDoubt: diagnosisDoubt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ErrorRecordsTable, ErrorRecordEntry>(table),
                  $$ErrorRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({bookId = false, nodeId = false, reviewLogsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (reviewLogsRefs) db.reviewLogs],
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
                        if (bookId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.bookId,
                            referencedTable: $$ErrorRecordsTableReferences
                                ._bookIdTable(db),
                            referencedColumn: $$ErrorRecordsTableReferences
                                ._bookIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (nodeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.nodeId,
                            referencedTable: $$ErrorRecordsTableReferences
                                ._nodeIdTable(db),
                            referencedColumn: $$ErrorRecordsTableReferences
                                ._nodeIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (reviewLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          ErrorRecordEntry,
                          $ErrorRecordsTable,
                          ReviewLogEntry,
                          $ReviewLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ErrorRecordsTableReferences
                              ._reviewLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ErrorRecordsTableReferences(
                                db,
                                table,
                                p0,
                              ).reviewLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'error_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ErrorRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ErrorRecordsTable,
      ErrorRecordEntry,
      $$ErrorRecordsTableFilterComposer,
      $$ErrorRecordsTableOrderingComposer,
      $$ErrorRecordsTableAnnotationComposer,
      $$ErrorRecordsTableCreateCompanionBuilder,
      $$ErrorRecordsTableUpdateCompanionBuilder,
      (ErrorRecordEntry, $$ErrorRecordsTableReferences),
      ErrorRecordEntry,
      PrefetchHooks Function({bool bookId, bool nodeId, bool reviewLogsRefs})
    >;
typedef $$ReviewLogsTableCreateCompanionBuilder = ReviewLogsCompanion Function({
  required String id,
  required String nodeId,
  Value<String?> errorId,
  required int round,
  required ReviewResultData result,
  required int reviewedAt,
  Value<int> rowid,
});
typedef $$ReviewLogsTableUpdateCompanionBuilder = ReviewLogsCompanion Function({
  Value<String> id,
  Value<String> nodeId,
  Value<String?> errorId,
  Value<int> round,
  Value<ReviewResultData> result,
  Value<int> reviewedAt,
  Value<int> rowid,
});

final class $$ReviewLogsTableReferences
    extends BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLogEntry> {
  $$ReviewLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NodesTable _nodeIdTable(_$AppDatabase db) =>
      db.nodes.createAlias('review_log__node_id__node__id');

  $$NodesTableProcessedTableManager get nodeId {
    final $_column = $_itemColumn<String>('node_id')!;

    final manager = $$NodesTableTableManager(
      $_db,
      $_db.nodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_nodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ErrorRecordsTable _errorIdTable(_$AppDatabase db) =>
      db.errorRecords.createAlias('review_log__error_id__error_record__id');

  $$ErrorRecordsTableProcessedTableManager? get errorId {
    final $_column = $_itemColumn<String>('error_id');
    if ($_column == null) return null;
    final manager = $$ErrorRecordsTableTableManager(
      $_db,
      $_db.errorRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_errorIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReviewLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get round => $composableBuilder(
    column: $table.round,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ReviewResultData, ReviewResultData, String>
  get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NodesTableFilterComposer get nodeId {
    final $$NodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nodeId,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableFilterComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ErrorRecordsTableFilterComposer get errorId {
    final $$ErrorRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.errorId,
      referencedTable: $db.errorRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ErrorRecordsTableFilterComposer(
            $db: $db,
            $table: $db.errorRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get round => $composableBuilder(
    column: $table.round,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NodesTableOrderingComposer get nodeId {
    final $$NodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nodeId,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableOrderingComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ErrorRecordsTableOrderingComposer get errorId {
    final $$ErrorRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.errorId,
      referencedTable: $db.errorRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ErrorRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.errorRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get round =>
      $composableBuilder(column: $table.round, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReviewResultData, String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  $$NodesTableAnnotationComposer get nodeId {
    final $$NodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nodeId,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableAnnotationComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ErrorRecordsTableAnnotationComposer get errorId {
    final $$ErrorRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.errorId,
      referencedTable: $db.errorRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ErrorRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.errorRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewLogsTable,
          ReviewLogEntry,
          $$ReviewLogsTableFilterComposer,
          $$ReviewLogsTableOrderingComposer,
          $$ReviewLogsTableAnnotationComposer,
          $$ReviewLogsTableCreateCompanionBuilder,
          $$ReviewLogsTableUpdateCompanionBuilder,
          (ReviewLogEntry, $$ReviewLogsTableReferences),
          ReviewLogEntry,
          PrefetchHooks Function({bool nodeId, bool errorId})
        > {
  $$ReviewLogsTableTableManager(_$AppDatabase db, $ReviewLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nodeId = const Value.absent(),
                Value<String?> errorId = const Value.absent(),
                Value<int> round = const Value.absent(),
                Value<ReviewResultData> result = const Value.absent(),
                Value<int> reviewedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewLogsCompanion(
                id: id,
                nodeId: nodeId,
                errorId: errorId,
                round: round,
                result: result,
                reviewedAt: reviewedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nodeId,
                Value<String?> errorId = const Value.absent(),
                required int round,
                required ReviewResultData result,
                required int reviewedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReviewLogsCompanion.insert(
                id: id,
                nodeId: nodeId,
                errorId: errorId,
                round: round,
                result: result,
                reviewedAt: reviewedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewLogsTable, ReviewLogEntry>(table),
                  $$ReviewLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({nodeId = false, errorId = false}) {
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
                    if (nodeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.nodeId,
                        referencedTable: $$ReviewLogsTableReferences
                            ._nodeIdTable(db),
                        referencedColumn: $$ReviewLogsTableReferences
                            ._nodeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (errorId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.errorId,
                        referencedTable: $$ReviewLogsTableReferences
                            ._errorIdTable(db),
                        referencedColumn: $$ReviewLogsTableReferences
                            ._errorIdTable(db)
                            .id,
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

typedef $$ReviewLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewLogsTable,
      ReviewLogEntry,
      $$ReviewLogsTableFilterComposer,
      $$ReviewLogsTableOrderingComposer,
      $$ReviewLogsTableAnnotationComposer,
      $$ReviewLogsTableCreateCompanionBuilder,
      $$ReviewLogsTableUpdateCompanionBuilder,
      (ReviewLogEntry, $$ReviewLogsTableReferences),
      ReviewLogEntry,
      PrefetchHooks Function({bool nodeId, bool errorId})
    >;
typedef $$VariantsTableCreateCompanionBuilder = VariantsCompanion Function({
  required String id,
  required String nodeId,
  Value<String?> sourceErrorId,
  required String question,
  required String answer,
  Value<String?> explanation,
  Value<int?> anchorPage,
  required int createdAt,
  Value<int> rowid,
});
typedef $$VariantsTableUpdateCompanionBuilder = VariantsCompanion Function({
  Value<String> id,
  Value<String> nodeId,
  Value<String?> sourceErrorId,
  Value<String> question,
  Value<String> answer,
  Value<String?> explanation,
  Value<int?> anchorPage,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$VariantsTableReferences
    extends BaseReferences<_$AppDatabase, $VariantsTable, VariantEntry> {
  $$VariantsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NodesTable _nodeIdTable(_$AppDatabase db) =>
      db.nodes.createAlias('variant__node_id__node__id');

  $$NodesTableProcessedTableManager get nodeId {
    final $_column = $_itemColumn<String>('node_id')!;

    final manager = $$NodesTableTableManager(
      $_db,
      $_db.nodes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_nodeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VariantsTableFilterComposer
    extends Composer<_$AppDatabase, $VariantsTable> {
  $$VariantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceErrorId => $composableBuilder(
    column: $table.sourceErrorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get anchorPage => $composableBuilder(
    column: $table.anchorPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NodesTableFilterComposer get nodeId {
    final $$NodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nodeId,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableFilterComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VariantsTableOrderingComposer
    extends Composer<_$AppDatabase, $VariantsTable> {
  $$VariantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceErrorId => $composableBuilder(
    column: $table.sourceErrorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anchorPage => $composableBuilder(
    column: $table.anchorPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NodesTableOrderingComposer get nodeId {
    final $$NodesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nodeId,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableOrderingComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VariantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VariantsTable> {
  $$VariantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceErrorId => $composableBuilder(
    column: $table.sourceErrorId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get question =>
      $composableBuilder(column: $table.question, builder: (column) => column);

  GeneratedColumn<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get anchorPage => $composableBuilder(
    column: $table.anchorPage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$NodesTableAnnotationComposer get nodeId {
    final $$NodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nodeId,
      referencedTable: $db.nodes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NodesTableAnnotationComposer(
            $db: $db,
            $table: $db.nodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VariantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VariantsTable,
          VariantEntry,
          $$VariantsTableFilterComposer,
          $$VariantsTableOrderingComposer,
          $$VariantsTableAnnotationComposer,
          $$VariantsTableCreateCompanionBuilder,
          $$VariantsTableUpdateCompanionBuilder,
          (VariantEntry, $$VariantsTableReferences),
          VariantEntry,
          PrefetchHooks Function({bool nodeId})
        > {
  $$VariantsTableTableManager(_$AppDatabase db, $VariantsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VariantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VariantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VariantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nodeId = const Value.absent(),
                Value<String?> sourceErrorId = const Value.absent(),
                Value<String> question = const Value.absent(),
                Value<String> answer = const Value.absent(),
                Value<String?> explanation = const Value.absent(),
                Value<int?> anchorPage = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VariantsCompanion(
                id: id,
                nodeId: nodeId,
                sourceErrorId: sourceErrorId,
                question: question,
                answer: answer,
                explanation: explanation,
                anchorPage: anchorPage,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nodeId,
                Value<String?> sourceErrorId = const Value.absent(),
                required String question,
                required String answer,
                Value<String?> explanation = const Value.absent(),
                Value<int?> anchorPage = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => VariantsCompanion.insert(
                id: id,
                nodeId: nodeId,
                sourceErrorId: sourceErrorId,
                question: question,
                answer: answer,
                explanation: explanation,
                anchorPage: anchorPage,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VariantsTable, VariantEntry>(table),
                  $$VariantsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({nodeId = false}) {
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
                    if (nodeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.nodeId,
                        referencedTable: $$VariantsTableReferences._nodeIdTable(
                          db,
                        ),
                        referencedColumn: $$VariantsTableReferences
                            ._nodeIdTable(db)
                            .id,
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

typedef $$VariantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VariantsTable,
      VariantEntry,
      $$VariantsTableFilterComposer,
      $$VariantsTableOrderingComposer,
      $$VariantsTableAnnotationComposer,
      $$VariantsTableCreateCompanionBuilder,
      $$VariantsTableUpdateCompanionBuilder,
      (VariantEntry, $$VariantsTableReferences),
      VariantEntry,
      PrefetchHooks Function({bool nodeId})
    >;
typedef $$SyncMetasTableCreateCompanionBuilder = SyncMetasCompanion Function({
  required String entity,
  required String entityId,
  Value<int> dirty,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$SyncMetasTableUpdateCompanionBuilder = SyncMetasCompanion Function({
  Value<String> entity,
  Value<String> entityId,
  Value<int> dirty,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$SyncMetasTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetasTable> {
  $$SyncMetasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetasTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetasTable> {
  $$SyncMetasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetasTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetasTable> {
  $$SyncMetasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<int> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SyncMetasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetasTable,
          SyncMetaEntry,
          $$SyncMetasTableFilterComposer,
          $$SyncMetasTableOrderingComposer,
          $$SyncMetasTableAnnotationComposer,
          $$SyncMetasTableCreateCompanionBuilder,
          $$SyncMetasTableUpdateCompanionBuilder,
          (
            SyncMetaEntry,
            BaseReferences<_$AppDatabase, $SyncMetasTable, SyncMetaEntry>,
          ),
          SyncMetaEntry,
          PrefetchHooks Function()
        > {
  $$SyncMetasTableTableManager(_$AppDatabase db, $SyncMetasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entity = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<int> dirty = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetasCompanion(
                entity: entity,
                entityId: entityId,
                dirty: dirty,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entity,
                required String entityId,
                Value<int> dirty = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncMetasCompanion.insert(
                entity: entity,
                entityId: entityId,
                dirty: dirty,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncMetasTable, SyncMetaEntry>(table),
                  BaseReferences<_$AppDatabase, $SyncMetasTable, SyncMetaEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetasTable,
      SyncMetaEntry,
      $$SyncMetasTableFilterComposer,
      $$SyncMetasTableOrderingComposer,
      $$SyncMetasTableAnnotationComposer,
      $$SyncMetasTableCreateCompanionBuilder,
      $$SyncMetasTableUpdateCompanionBuilder,
      (
        SyncMetaEntry,
        BaseReferences<_$AppDatabase, $SyncMetasTable, SyncMetaEntry>,
      ),
      SyncMetaEntry,
      PrefetchHooks Function()
    >;
typedef $$DraftsTableCreateCompanionBuilder = DraftsCompanion Function({
  required String id,
  Value<String?> bookId,
  Value<String> question,
  Value<String?> userAnswer,
  Value<String?> correctAnswer,
  Value<String?> errorType,
  Value<String?> nodeId,
  Value<String?> imagePath,
  Value<String?> inputMethod,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$DraftsTableUpdateCompanionBuilder = DraftsCompanion Function({
  Value<String> id,
  Value<String?> bookId,
  Value<String> question,
  Value<String?> userAnswer,
  Value<String?> correctAnswer,
  Value<String?> errorType,
  Value<String?> nodeId,
  Value<String?> imagePath,
  Value<String?> inputMethod,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$DraftsTableFilterComposer
    extends Composer<_$AppDatabase, $DraftsTable> {
  $$DraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorType => $composableBuilder(
    column: $table.errorType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nodeId => $composableBuilder(
    column: $table.nodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputMethod => $composableBuilder(
    column: $table.inputMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftsTable> {
  $$DraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorType => $composableBuilder(
    column: $table.errorType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nodeId => $composableBuilder(
    column: $table.nodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputMethod => $composableBuilder(
    column: $table.inputMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftsTable> {
  $$DraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get question =>
      $composableBuilder(column: $table.question, builder: (column) => column);

  GeneratedColumn<String> get userAnswer => $composableBuilder(
    column: $table.userAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorType =>
      $composableBuilder(column: $table.errorType, builder: (column) => column);

  GeneratedColumn<String> get nodeId =>
      $composableBuilder(column: $table.nodeId, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get inputMethod => $composableBuilder(
    column: $table.inputMethod,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftsTable,
          DraftEntry,
          $$DraftsTableFilterComposer,
          $$DraftsTableOrderingComposer,
          $$DraftsTableAnnotationComposer,
          $$DraftsTableCreateCompanionBuilder,
          $$DraftsTableUpdateCompanionBuilder,
          (DraftEntry, BaseReferences<_$AppDatabase, $DraftsTable, DraftEntry>),
          DraftEntry,
          PrefetchHooks Function()
        > {
  $$DraftsTableTableManager(_$AppDatabase db, $DraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> bookId = const Value.absent(),
                Value<String> question = const Value.absent(),
                Value<String?> userAnswer = const Value.absent(),
                Value<String?> correctAnswer = const Value.absent(),
                Value<String?> errorType = const Value.absent(),
                Value<String?> nodeId = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String?> inputMethod = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion(
                id: id,
                bookId: bookId,
                question: question,
                userAnswer: userAnswer,
                correctAnswer: correctAnswer,
                errorType: errorType,
                nodeId: nodeId,
                imagePath: imagePath,
                inputMethod: inputMethod,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> bookId = const Value.absent(),
                Value<String> question = const Value.absent(),
                Value<String?> userAnswer = const Value.absent(),
                Value<String?> correctAnswer = const Value.absent(),
                Value<String?> errorType = const Value.absent(),
                Value<String?> nodeId = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String?> inputMethod = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion.insert(
                id: id,
                bookId: bookId,
                question: question,
                userAnswer: userAnswer,
                correctAnswer: correctAnswer,
                errorType: errorType,
                nodeId: nodeId,
                imagePath: imagePath,
                inputMethod: inputMethod,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DraftsTable, DraftEntry>(table),
                  BaseReferences<_$AppDatabase, $DraftsTable, DraftEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftsTable,
      DraftEntry,
      $$DraftsTableFilterComposer,
      $$DraftsTableOrderingComposer,
      $$DraftsTableAnnotationComposer,
      $$DraftsTableCreateCompanionBuilder,
      $$DraftsTableUpdateCompanionBuilder,
      (DraftEntry, BaseReferences<_$AppDatabase, $DraftsTable, DraftEntry>),
      DraftEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BooksTableTableManager get books =>
      $$BooksTableTableManager(_db, _db.books);
  $$ChaptersTableTableManager get chapters =>
      $$ChaptersTableTableManager(_db, _db.chapters);
  $$NodesTableTableManager get nodes =>
      $$NodesTableTableManager(_db, _db.nodes);
  $$ErrorRecordsTableTableManager get errorRecords =>
      $$ErrorRecordsTableTableManager(_db, _db.errorRecords);
  $$ReviewLogsTableTableManager get reviewLogs =>
      $$ReviewLogsTableTableManager(_db, _db.reviewLogs);
  $$VariantsTableTableManager get variants =>
      $$VariantsTableTableManager(_db, _db.variants);
  $$SyncMetasTableTableManager get syncMetas =>
      $$SyncMetasTableTableManager(_db, _db.syncMetas);
  $$DraftsTableTableManager get drafts =>
      $$DraftsTableTableManager(_db, _db.drafts);
}
