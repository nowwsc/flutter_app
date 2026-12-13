/// T20 书籍问答的结构化输出，对应手册 6.3.4 契约。
class QaCitation {
  const QaCitation({required this.sentence, required this.chapter});

  /// 逐字出自原文的引用句。
  final String sentence;

  /// 该句所在章节（路径或标题）。
  final String chapter;
}

class QaAnswer {
  const QaAnswer({
    required this.answer,
    required this.citations,
    required this.inScope,
  });

  final String answer;
  final List<QaCitation> citations;
  final bool inScope;
}

/// 超范围时的固定回答，前后端必须逐字一致。
const String kOutOfScopeAnswer = '本书未涉及该内容';

/// 问答降级时展示的关键词命中（手册 6.4：问答失败退化为关键词检索原文）。
class KeywordHit {
  const KeywordHit({
    required this.chapterTitle,
    required this.chapterId,
    required this.paragraph,
  });

  final String chapterTitle;
  final String? chapterId;
  final String paragraph;
}

/// 问答结果：成功返回 AI 回答，失败降级为关键词命中。
sealed class QaResult {
  const QaResult();
}

class QaAiAnswer extends QaResult {
  const QaAiAnswer(this.answer);

  final QaAnswer answer;
}

class QaKeywordFallback extends QaResult {
  const QaKeywordFallback(this.hits);

  final List<KeywordHit> hits;
}
