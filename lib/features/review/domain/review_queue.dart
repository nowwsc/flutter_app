import 'review_log.dart';

/// 每日复习队列上限，手册 5.5：每天生成一次，上限十条。
const int reviewQueueDailyLimit = 10;

/// 同一节点当日最多出现次数，含答错后的回插。
const int reviewQueueMaxAppearances = 2;

/// 一条复习队列项：节点信息加当天出卡用的代表错题。
class ReviewQueueEntry {
  const ReviewQueueEntry({
    required this.nodeId,
    required this.nodeTitle,
    required this.errorCount,
    this.lastReviewedAt,
    this.errorId,
    this.question,
    this.myAnswer,
    this.correctAnswer,
    this.anchorQuote,
  });

  final String nodeId;
  final String nodeTitle;

  /// 该节点挂载的错题数，来自 error_record 实时聚合。
  final int errorCount;

  /// 该节点最近一次复习时间，从未复习为 null。
  final int? lastReviewedAt;

  final String? errorId;
  final String? question;
  final String? myAnswer;
  final String? correctAnswer;

  /// 原文出处，优先取诊断引用，缺省回落到节点锚点文本。
  final String? anchorQuote;
}

/// 复习队列仓储：按手册 4.4 口径聚合节点、错题与复习记录。
abstract interface class ReviewQueueRepository {
  Future<List<ReviewQueueEntry>> loadDaily({int limit = reviewQueueDailyLimit});
}

/// 一次复习会话。队列生成后固定，答错的节点回插队尾，
/// 同一节点当日出现不超过 [reviewQueueMaxAppearances] 次。
class ReviewSession {
  ReviewSession(Iterable<ReviewQueueEntry> entries)
    : _pending = List.of(entries),
      _appearances = {for (final entry in entries) entry.nodeId: 1};

  final List<ReviewQueueEntry> _pending;
  final Map<String, int> _appearances;
  int _right = 0;
  int _wrong = 0;

  bool get isFinished => _pending.isEmpty;

  ReviewQueueEntry? get current => _pending.isEmpty ? null : _pending.first;

  List<ReviewQueueEntry> get pending => List.unmodifiable(_pending);

  int get reviewed => _right + _wrong;

  int get remaining => _pending.length;

  int get rightCount => _right;

  int get wrongCount => _wrong;

  /// 记录一次自评。答对直接出队；答错出队后，
  /// 若该节点当日出现次数未达上限则回插队尾。
  /// 返回是否发生了回插。
  bool rate(ReviewResult result) {
    if (_pending.isEmpty) {
      return false;
    }
    final entry = _pending.removeAt(0);
    if (result == ReviewResult.right) {
      _right++;
      return false;
    }

    _wrong++;
    final appearances = _appearances[entry.nodeId] ?? 1;
    if (appearances >= reviewQueueMaxAppearances) {
      return false;
    }
    _appearances[entry.nodeId] = appearances + 1;
    _pending.add(entry);
    return true;
  }
}
