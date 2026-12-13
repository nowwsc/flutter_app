import '../../structure/domain/anchor_match.dart';
import '../../structure/domain/chapter.dart';
import 'book_qa.dart';

/// 检索到的原文片段，供 AI 回答与引用校验使用。
class ContextSnippet {
  const ContextSnippet({
    required this.chapterId,
    required this.chapterTitle,
    required this.chapterPath,
    required this.text,
  });

  final String chapterId;
  final String chapterTitle;
  final String chapterPath;
  final String text;
}

class BookContext {
  const BookContext({required this.text, required this.snippets});

  /// 发给 AI 的拼接文本，每段前缀章节路径，便于 AI 标注引用章节。
  final String text;

  /// 参与拼接的片段，用于引用校验。
  final List<ContextSnippet> snippets;

  bool get isEmpty => text.isEmpty;
}

/// T20 上下文检索：按问题关键词在全书段落中打分，取最相关片段；
/// 同时负责问答失败时的关键词降级检索（手册 6.4）。
class BookContextRetriever {
  const BookContextRetriever({
    required this.chapters,
    this.charLimit = 4000,
    this.maxSnippets = 10,
  });

  final ChapterRepository chapters;
  final int charLimit;
  final int maxSnippets;

  /// 取与问题最相关的原文片段，拼成上下文。
  ///
  /// 关键词无命中时回退为按章节顺序取代表性片段，保证 AI 仍有原文可判断
  /// 问题是否超范围（T20 验收：超范围需返回固定文案）；仅当全书无任何
  /// 可提取段落时才返回空上下文，由调用方按「无原文」降级。
  Future<BookContext> retrieve(String bookId, String question) async {
    var scored = await _score(bookId, question);
    if (scored.isEmpty) {
      scored = await _fallbackSample(bookId);
    }
    return _buildContext(scored);
  }

  BookContext _buildContext(List<_ScoredParagraph> scored) {
    final snippets = <ContextSnippet>[];
    final buffer = StringBuffer();

    for (final item in scored.take(maxSnippets)) {
      final prefix = '[${item.chapter.path}] ';
      final entry = '$prefix${item.paragraph}';
      final needsSeparator = buffer.isNotEmpty;
      final extra = (needsSeparator ? 1 : 0) + entry.length;
      if (snippets.isNotEmpty && buffer.length + extra > charLimit) {
        break;
      }
      if (needsSeparator) {
        buffer.write('\n');
      }
      buffer.write(entry);
      snippets.add(
        ContextSnippet(
          chapterId: item.chapter.id,
          chapterTitle: item.chapter.title,
          chapterPath: item.chapter.path,
          text: item.paragraph,
        ),
      );
    }

    return BookContext(text: buffer.toString(), snippets: snippets);
  }

  /// 全书无关键词命中时，按章节顺序取前若干段落作为代表性样本。
  Future<List<_ScoredParagraph>> _fallbackSample(String bookId) async {
    final all = await chapters.watchByBook(bookId).first;
    final sample = <_ScoredParagraph>[];
    for (final chapter in all) {
      for (final paragraph in chapter.paragraphs) {
        final text = paragraph.trim();
        if (text.isEmpty) {
          continue;
        }
        sample.add(_ScoredParagraph(chapter, text, 0));
      }
    }
    return sample;
  }

  /// 关键词降级检索：返回命中的段落，不限字符数。
  Future<List<KeywordHit>> search(String bookId, String question) async {
    final scored = await _score(bookId, question);
    return [
      for (final item in scored.take(maxSnippets))
        KeywordHit(
          chapterTitle: item.chapter.title,
          chapterId: item.chapter.id,
          paragraph: item.paragraph,
        ),
    ];
  }

  Future<List<_ScoredParagraph>> _score(String bookId, String question) async {
    final terms = _termsOf(question);
    if (terms.isEmpty) {
      return const [];
    }
    final all = await chapters.watchByBook(bookId).first;
    final scored = <_ScoredParagraph>[];
    for (final chapter in all) {
      for (final paragraph in chapter.paragraphs) {
        final text = paragraph.trim();
        if (text.isEmpty) {
          continue;
        }
        final normalized = normalizeAnchor(text);
        var score = 0;
        for (final term in terms) {
          if (normalized.contains(term)) {
            score++;
          }
        }
        if (score > 0) {
          scored.add(_ScoredParagraph(chapter, text, score));
        }
      }
    }
    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) {
        return byScore;
      }
      return a.chapter.ordinal.compareTo(b.chapter.ordinal);
    });
    return scored;
  }

  Set<String> _termsOf(String question) {
    final normalized = normalizeAnchor(question);
    if (normalized.isEmpty) {
      return const {};
    }
    final ascii = RegExp(r'[a-z0-9]+');
    final terms = <String>{};
    for (final match in ascii.allMatches(normalized)) {
      terms.add(match.group(0)!);
    }
    for (final char in normalized.split('')) {
      if (!ascii.hasMatch(char)) {
        terms.add(char);
      }
    }
    return terms.take(30).toSet();
  }
}

class _ScoredParagraph {
  const _ScoredParagraph(this.chapter, this.paragraph, this.score);

  final ChapterSummary chapter;
  final String paragraph;
  final int score;
}
