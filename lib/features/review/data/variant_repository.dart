import 'package:drift/drift.dart';
import 'package:ulid/ulid.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/repositories/base_repository.dart';
import '../../../../core/db/sync_entities.dart';
import '../domain/variant_question.dart';
import '../domain/variant_repository.dart';

class DriftVariantRepository extends BaseRepository
    implements VariantRepository {
  const DriftVariantRepository(super.db);

  @override
  Future<GeneratedVariant> create({
    required String nodeId,
    String? sourceErrorId,
    required String question,
    required String answer,
    String? explanation,
    int? anchorPage,
  }) async {
    final id = Ulid().toString();
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await db
          .into(db.variants)
          .insert(
            VariantsCompanion.insert(
              id: id,
              nodeId: nodeId,
              sourceErrorId: Value(sourceErrorId),
              question: question,
              answer: answer,
              explanation: Value(explanation),
              anchorPage: Value(anchorPage),
              createdAt: now,
            ),
          );
      await syncMeta.markDirty(SyncEntities.variant, id, at: now);
    });
    return GeneratedVariant(
      id: id,
      question: question,
      answer: answer,
      explanation: explanation,
    );
  }

  @override
  Future<GeneratedVariant?> latestForError(String errorId) async {
    final row =
        await (db.select(db.variants)
              ..where((row) => row.sourceErrorId.equals(errorId))
              ..orderBy([(row) => OrderingTerm.desc(row.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) {
      return null;
    }
    return GeneratedVariant(
      id: row.id,
      question: row.question,
      answer: row.answer,
      explanation: row.explanation,
    );
  }
}
