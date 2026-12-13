import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/repositories/base_repository.dart';
import '../../../core/db/tables.dart';
import '../../capture/domain/error_record.dart';
import '../../structure/domain/knowledge_node.dart';
import '../domain/error_search.dart';

class DriftErrorSearchRepository extends BaseRepository
    implements ErrorSearchRepository {
  const DriftErrorSearchRepository(super.db);

  /// 结果上限，避免一次拉回整库；全书检索要求在 2 秒内返回。
  static const _limit = 200;

  @override
  Future<List<SearchHit>> search(ErrorSearchQuery query) async {
    final normalized = query.normalized();
    if (normalized.isEmpty ||
        (normalized.keyword.isNotEmpty &&
            _sanitize(normalized.keyword).trim().isEmpty)) {
      // 空条件不发查询；关键词只有通配符时也不做匹配全部的兜底。
      return const [];
    }

    final joined = db.select(db.errorRecords).join([
      innerJoin(db.books, db.books.id.equalsExp(db.errorRecords.bookId)),
      leftOuterJoin(db.nodes, db.nodes.id.equalsExp(db.errorRecords.nodeId)),
      leftOuterJoin(db.chapters, db.chapters.id.equalsExp(db.nodes.chapterId)),
    ]);

    for (final condition in _conditions(normalized)) {
      joined.where(condition);
    }

    joined
      ..orderBy([OrderingTerm.desc(db.errorRecords.occurredAt)])
      ..limit(_limit);

    final rows = await joined.get();
    return [for (final row in rows) _toHit(row)];
  }

  List<Expression<bool>> _conditions(ErrorSearchQuery query) {
    final conditions = <Expression<bool>>[];

    if (query.keyword.isNotEmpty) {
      final pattern = '%${_sanitize(query.keyword)}%';
      final blank = const Constant('');
      conditions.add(
        db.errorRecords.question.like(pattern) |
            coalesce([db.errorRecords.userAnswer, blank]).like(pattern) |
            coalesce([db.errorRecords.correctAnswer, blank]).like(pattern) |
            coalesce([db.nodes.title, blank]).like(pattern) |
            coalesce([db.chapters.title, blank]).like(pattern),
      );
    }
    if (query.bookId != null) {
      conditions.add(db.errorRecords.bookId.equals(query.bookId!));
    }
    if (query.chapterId != null) {
      conditions.add(db.chapters.id.equals(query.chapterId!));
    }
    if (query.nodeId != null) {
      conditions.add(db.errorRecords.nodeId.equals(query.nodeId!));
    }
    if (query.errorType != null) {
      conditions.add(db.errorRecords.errorType.equals(query.errorType!.label));
    }
    if (query.from != null) {
      conditions.add(
        db.errorRecords.occurredAt.isBiggerOrEqualValue(
          query.from!.millisecondsSinceEpoch,
        ),
      );
    }
    if (query.to != null) {
      conditions.add(
        db.errorRecords.occurredAt.isSmallerOrEqualValue(
          query.to!.millisecondsSinceEpoch,
        ),
      );
    }
    return conditions;
  }

  /// LIKE 通配符按字面处理，避免用户输入 % 时匹配到全部记录。
  String _sanitize(String keyword) =>
      keyword.replaceAll('%', '').replaceAll('_', '');

  SearchHit _toHit(TypedResult row) {
    final recordRow = row.readTable(db.errorRecords);
    final bookRow = row.readTable(db.books);
    final nodeRow = row.readTableOrNull(db.nodes);
    final chapterRow = row.readTableOrNull(db.chapters);

    return SearchHit(
      record: ErrorRecord(
        id: recordRow.id,
        bookId: recordRow.bookId,
        question: recordRow.question,
        userAnswer: recordRow.userAnswer ?? '',
        correctAnswer: recordRow.correctAnswer ?? '',
        inputMethod: _inputMethod(recordRow.inputMethod),
        occurredAt: recordRow.occurredAt,
        nodeId: recordRow.nodeId,
        errorType: _errorType(recordRow.errorType),
        originalImage: recordRow.originalImage,
        ocrConfidence: recordRow.ocrConfidence,
      ),
      bookTitle: bookRow.title,
      chapterTitle: chapterRow?.title,
      node: nodeRow == null ? null : _toNode(nodeRow),
    );
  }

  KnowledgeNode _toNode(NodeEntry row) {
    return KnowledgeNode(
      id: row.id,
      bookId: row.bookId,
      chapterId: row.chapterId,
      parentId: row.parentId,
      level: row.level,
      title: row.title,
      summary: row.summary,
      anchorText: row.anchorText,
      anchorPath: row.anchorPath,
      origin: KnowledgeOrigin.values.byName(row.origin.name),
      mastery: KnowledgeMastery.values.byName(row.mastery.name),
      errorCount: row.errorCount,
    );
  }

  ErrorInputMethod _inputMethod(InputMethodData value) {
    return switch (value) {
      InputMethodData.ocr => ErrorInputMethod.ocr,
      InputMethodData.share => ErrorInputMethod.share,
      InputMethodData.manual => ErrorInputMethod.manual,
    };
  }

  ErrorType? _errorType(String? label) {
    if (label == null) {
      return null;
    }
    for (final type in ErrorType.values) {
      if (type.label == label) {
        return type;
      }
    }
    return null;
  }
}
