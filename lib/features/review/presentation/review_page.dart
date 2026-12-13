import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../domain/review_log.dart';
import '../domain/review_queue.dart';
import 'review_card_page.dart';

/// P09 复习队列：每天一次、最多十条，按错误次数与最近复习时间排序。
/// 开始复习后逐条进入 P10，答错的节点回插队尾，当日最多出现两次。
class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key});

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  bool _loading = true;
  String? _error;
  ReviewSession? _session;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final entries = await ref.read(reviewQueueRepositoryProvider).loadDaily();
      if (!mounted) {
        return;
      }
      setState(() {
        _session = ReviewSession(entries);
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = '$error';
        _loading = false;
      });
    }
  }

  Future<void> _startOrResume() async {
    final session = _session;
    if (session == null || session.isFinished || _starting) {
      return;
    }
    setState(() => _starting = true);

    while (true) {
      final entry = session.current;
      if (entry == null) {
        break;
      }
      final result = await Navigator.of(context).push<ReviewResult>(
        MaterialPageRoute(
          builder: (_) => ReviewCardPage(
            question: entry.question ?? entry.nodeTitle,
            myAnswer: entry.myAnswer,
            correctAnswer: entry.correctAnswer ?? '',
            anchorQuote: entry.anchorQuote,
            nodeId: entry.nodeId,
            errorId: entry.errorId,
          ),
        ),
      );
      if (!mounted) {
        return;
      }
      // 用户中途返回，保留当前进度，可继续复习。
      if (result == null) {
        break;
      }
      session.rate(result);
      setState(() {});
    }

    if (!mounted) {
      return;
    }
    setState(() => _starting = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('今日复习')),
      body: _buildBody(colors),
    );
  }

  Widget _buildBody(ColorScheme colors) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '队列生成失败：$_error',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.error),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _load, child: const Text('重试')),
            ],
          ),
        ),
      );
    }

    final session = _session;
    if (session == null || (session.isFinished && session.reviewed == 0)) {
      return _EmptyQueue(colors: colors);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        _QueueHeader(session: session),
        const SizedBox(height: 16),
        if (session.isFinished)
          _SummaryCard(session: session)
        else ...[
          for (var i = 0; i < session.pending.length; i++)
            _QueueTile(index: i + 1, entry: session.pending[i]),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _starting ? null : _startOrResume,
            icon: const Icon(Icons.play_arrow, size: 20),
            label: Text(
              session.reviewed > 0 ? '继续复习（${session.remaining} 条）' : '开始复习',
            ),
          ),
        ],
      ],
    );
  }
}

class _QueueHeader extends StatelessWidget {
  const _QueueHeader({required this.session});

  final ReviewSession session;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.event_repeat_outlined,
                size: 18,
                color: colors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                session.isFinished ? '今日队列已完成' : '今日队列',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            session.isFinished
                ? '复习 ${session.reviewed} 条 · 答对 ${session.rightCount} · 答错 ${session.wrongCount}'
                : '待复习 ${session.remaining} 条 · 已复习 ${session.reviewed} 条',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            '按错误次数降序、最近复习时间升序排列，每天最多十条',
            style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _QueueTile extends StatelessWidget {
  const _QueueTile({required this.index, required this.entry});

  final int index;
  final ReviewQueueEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$index',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.nodeTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.lastReviewedAt == null
                      ? '尚未复习'
                      : '上次复习 ${_formatDate(entry.lastReviewedAt!)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: colors.errorContainer,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '错误 ${entry.errorCount} 次',
              style: TextStyle(fontSize: 11, color: colors.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(int millis) {
    final date = DateTime.fromMillisecondsSinceEpoch(millis);
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$month-$day';
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.session});

  final ReviewSession session;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.task_alt, size: 40, color: colors.onPrimaryContainer),
          const SizedBox(height: 12),
          Text(
            '今日复习完成',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '共复习 ${session.reviewed} 条，答对 ${session.rightCount} 条，答错 ${session.wrongCount} 条',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '明天将按最新的错误次数与复习时间重新生成队列',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: colors.onPrimaryContainer.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyQueue extends StatelessWidget {
  const _EmptyQueue({required this.colors});

  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.task_alt_outlined, size: 56, color: colors.primary),
            const SizedBox(height: 20),
            Text(
              '今日暂无可复习的错题',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              '录入错题后，将按错误次数与复习时间\n生成每天最多 10 条的复习队列。',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}
