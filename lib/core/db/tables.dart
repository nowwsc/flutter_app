import 'package:drift/drift.dart';

enum BookFormatData { epub, pdf, txt, docx }

enum ParseStatusData { pending, parsing, ready, failed }

enum MasteryData { unlearned, learning, fragile, mastered }

// ignore: constant_identifier_names
enum NodeOriginData { toc, extract, user_kept }

enum InputMethodData { ocr, share, manual }

enum ReviewResultData { right, wrong }

@DataClassName('BookEntry')
@TableIndex(name: 'idx_book_hash', columns: {#fileHash}, unique: true)
class Books extends Table {
  @override
  String get tableName => 'book';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get author => text().nullable()();
  TextColumn get edition => text().nullable()();
  TextColumn get format => textEnum<BookFormatData>()();
  TextColumn get filePath => text()();
  TextColumn get fileHash => text()();
  IntColumn get pageCount => integer().nullable()();
  TextColumn get parseStatus =>
      textEnum<ParseStatusData>().withDefault(const Constant('pending'))();
  RealColumn get parseQuality => real().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ChapterEntry')
@TableIndex(name: 'idx_chapter_book', columns: {#bookId, #ordinal})
class Chapters extends Table {
  @override
  String get tableName => 'chapter';

  TextColumn get id => text()();
  TextColumn get bookId =>
      text().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get parentId => text().nullable().references(
    Chapters,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get level => integer()();
  IntColumn get ordinal => integer()();
  TextColumn get title => text()();
  IntColumn get startPage => integer().nullable()();
  IntColumn get endPage => integer().nullable()();
  TextColumn get path => text()();

  /// 本章原文段落，JSON 数组。原文锚点按段落文本指纹匹配。
  TextColumn get paragraphs =>
      text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('NodeEntry')
@TableIndex(name: 'idx_node_book', columns: {#bookId, #chapterId})
@TableIndex(name: 'idx_node_mastery', columns: {#mastery})
class Nodes extends Table {
  @override
  String get tableName => 'node';

  TextColumn get id => text()();
  TextColumn get bookId =>
      text().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get chapterId =>
      text().references(Chapters, #id, onDelete: KeyAction.cascade)();
  TextColumn get parentId =>
      text().nullable().references(Nodes, #id, onDelete: KeyAction.cascade)();
  IntColumn get level =>
      integer().check(const CustomExpression<bool>('level BETWEEN 1 AND 3'))();
  TextColumn get title => text()();
  TextColumn get summary => text().nullable()();
  TextColumn get anchorPath => text()();
  TextColumn get anchorText => text().nullable()();
  IntColumn get anchorPage => integer().nullable()();
  TextColumn get mastery =>
      textEnum<MasteryData>().withDefault(const Constant('unlearned'))();
  TextColumn get origin => textEnum<NodeOriginData>()();
  IntColumn get errorCount => integer().withDefault(const Constant(0))();
  IntColumn get lastErrorAt => integer().nullable()();
  // 软删除标记：1 表示用户已删除，查询时过滤，重新抽取时不再重建。
  IntColumn get deleted =>
      integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ErrorRecordEntry')
@TableIndex(name: 'idx_error_node', columns: {#nodeId, #occurredAt})
@TableIndex(name: 'idx_error_book', columns: {#bookId, #occurredAt})
class ErrorRecords extends Table {
  @override
  String get tableName => 'error_record';

  TextColumn get id => text()();
  TextColumn get bookId =>
      text().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get nodeId =>
      text().nullable().references(Nodes, #id, onDelete: KeyAction.setNull)();
  TextColumn get question => text()();
  TextColumn get userAnswer => text().nullable()();
  TextColumn get correctAnswer => text().nullable()();
  TextColumn get errorType => text().nullable()();
  TextColumn get inputMethod => textEnum<InputMethodData>()();
  TextColumn get originalImage => text().nullable()();
  RealColumn get ocrConfidence => real().nullable()();
  IntColumn get anchorPage => integer().nullable()();
  IntColumn get occurredAt => integer()();
  IntColumn get reviewCount => integer().withDefault(const Constant(0))();
  TextColumn get lastResult => textEnum<ReviewResultData>().nullable()();
  IntColumn get lastReviewedAt => integer().nullable()();
  TextColumn get aiAdvice => text().nullable()();

  /// T21 错题诊断：结构化诊断结果，随错题持久化，避免重复调用 AI。
  TextColumn get aiDiagnosis => text().nullable()();
  TextColumn get aiAnchorQuote => text().nullable()();
  RealColumn get aiConfidence => real().nullable()();

  /// 用户标记该诊断存疑，1 为存疑。
  IntColumn get diagnosisDoubt =>
      integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ReviewLogEntry')
@TableIndex(name: 'idx_review_node', columns: {#nodeId, #reviewedAt})
class ReviewLogs extends Table {
  @override
  String get tableName => 'review_log';

  TextColumn get id => text()();
  TextColumn get nodeId =>
      text().references(Nodes, #id, onDelete: KeyAction.cascade)();
  TextColumn get errorId => text().nullable().references(
    ErrorRecords,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get round => integer()();
  TextColumn get result => textEnum<ReviewResultData>()();
  IntColumn get reviewedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('VariantEntry')
class Variants extends Table {
  @override
  String get tableName => 'variant';

  TextColumn get id => text()();
  TextColumn get nodeId =>
      text().references(Nodes, #id, onDelete: KeyAction.cascade)();
  TextColumn get sourceErrorId => text().nullable()();
  TextColumn get question => text()();
  TextColumn get answer => text()();
  TextColumn get explanation => text().nullable()();
  IntColumn get anchorPage => integer().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SyncMetaEntry')
class SyncMetas extends Table {
  @override
  String get tableName => 'sync_meta';

  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  IntColumn get dirty => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {entity, entityId};
}

/// 录入确认页的未保存草稿。崩溃或杀进程后重进，能恢复上次写到一半的错题。
/// 全局只保留一份最近草稿，保存成功或主动清空时删除。
@DataClassName('DraftEntry')
@TableIndex(name: 'idx_draft_updated', columns: {#updatedAt})
class Drafts extends Table {
  @override
  String get tableName => 'draft';

  TextColumn get id => text()();
  TextColumn get bookId => text().nullable()();
  TextColumn get question =>
      text().withDefault(const Constant(''))();
  TextColumn get userAnswer => text().nullable()();
  TextColumn get correctAnswer => text().nullable()();
  TextColumn get errorType => text().nullable()();
  TextColumn get nodeId => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  TextColumn get inputMethod => text().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
