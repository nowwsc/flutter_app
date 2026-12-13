/// 参与同步的实体名，与表名保持一致，便于直接拼 SQL。
abstract final class SyncEntities {
  static const book = 'book';
  static const chapter = 'chapter';
  static const node = 'node';
  static const errorRecord = 'error_record';
  static const reviewLog = 'review_log';
  static const variant = 'variant';

  /// 写入顺序：父表在前；删除时反向执行，避免外键约束。
  static const order = [
    book,
    chapter,
    node,
    errorRecord,
    reviewLog,
    variant,
  ];

  static const tableNames = {
    book: 'book',
    chapter: 'chapter',
    node: 'node',
    errorRecord: 'error_record',
    reviewLog: 'review_log',
    variant: 'variant',
  };

  static bool isKnown(String entity) => tableNames.containsKey(entity);

  /// 书籍、章节与节点构成结构树，按手册风险条款只在一端编辑。
  static bool isStructure(String entity) =>
      entity == book || entity == chapter || entity == node;

  static int orderOf(String entity) {
    final index = order.indexOf(entity);
    return index < 0 ? order.length : index;
  }

  static String label(String entity) {
    return switch (entity) {
      book => '书籍',
      chapter => '章节',
      node => '知识点',
      errorRecord => '错题',
      reviewLog => '复习记录',
      variant => '变式题',
      _ => '数据',
    };
  }
}
