import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/repositories/base_repository.dart';
import '../domain/draft.dart';
import '../domain/error_record.dart';

class DriftDraftRepository extends BaseRepository implements DraftRepository {
  DriftDraftRepository(super.db);

  @override
  Future<Draft?> loadLatest() async {
    final query = db.select(db.drafts)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
      ..limit(1);
    final rows = await query.get();
    if (rows.isEmpty) {
      return null;
    }
    return _toDraft(rows.single);
  }

  @override
  Future<void> save(Draft draft) async {
    // 全局只保留一份最近草稿：先清空再写入，避免草稿越积越多。
    await db.transaction(() async {
      await db.delete(db.drafts).go();
      await db.into(db.drafts).insert(
            DraftsCompanion.insert(
              id: draft.id,
              question: Value(draft.question),
              bookId: Value(draft.bookId),
              userAnswer: Value(draft.userAnswer),
              correctAnswer: Value(draft.correctAnswer),
              errorType: Value(draft.errorType?.name),
              nodeId: Value(draft.nodeId),
              imagePath: Value(draft.imagePath),
              inputMethod: Value(draft.inputMethod?.name),
              updatedAt: draft.updatedAt,
            ),
          );
    });
  }

  @override
  Future<void> clear() async {
    await db.delete(db.drafts).go();
  }

  Draft _toDraft(DraftEntry entry) {
    return Draft(
      id: entry.id,
      bookId: entry.bookId,
      question: entry.question,
      userAnswer: entry.userAnswer,
      correctAnswer: entry.correctAnswer,
      errorType: entry.errorType == null
          ? null
          : ErrorType.values.byName(entry.errorType!),
      nodeId: entry.nodeId,
      imagePath: entry.imagePath,
      inputMethod: entry.inputMethod == null
          ? null
          : ErrorInputMethod.values.byName(entry.inputMethod!),
      updatedAt: entry.updatedAt,
    );
  }
}
