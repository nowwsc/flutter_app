import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../domain/review_log.dart';

/// P10 复习卡片：展示题干，查看答案后自评「会 / 不会」，
/// 结果写入 review_log 并回写错题的复习字段（T22、T24 共用）。
class ReviewCardPage extends ConsumerStatefulWidget {
  const ReviewCardPage({
    required this.question,
    required this.correctAnswer,
    this.myAnswer,
    this.explanation,
    this.anchorQuote,
    this.nodeId,
    this.errorId,
    super.key,
  });

  final String question;
  final String correctAnswer;
  final String? myAnswer;
  final String? explanation;
  final String? anchorQuote;
  final String? nodeId;
  final String? errorId;

  @override
  ConsumerState<ReviewCardPage> createState() => _ReviewCardPageState();
}

class _ReviewCardPageState extends ConsumerState<ReviewCardPage> {
  bool _revealed = false;
  bool _saving = false;

  Future<void> _rate(ReviewResult result) async {
    setState(() => _saving = true);
    try {
      await ref
          .read(reviewLogRepositoryProvider)
          .record(
            nodeId: widget.nodeId,
            errorId: widget.errorId,
            result: result,
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('已记入复习记录')));
      Navigator.of(context).pop(result);
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('记录失败，请重试')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('复习卡片')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              widget.question,
              style: const TextStyle(fontSize: 15, height: 1.6),
            ),
          ),
          if (widget.myAnswer != null && widget.myAnswer!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _row('我的答案', widget.myAnswer!, colors),
          ],
          const SizedBox(height: 20),
          if (!_revealed)
            FilledButton(
              onPressed: () => setState(() => _revealed = true),
              child: const Text('查看答案'),
            )
          else ...[
            _row('正确答案', widget.correctAnswer, colors),
            if (widget.explanation != null &&
                widget.explanation!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _row('解析', widget.explanation!, colors),
            ],
            if (widget.anchorQuote != null &&
                widget.anchorQuote!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _row('原文出处', widget.anchorQuote!, colors),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => _rate(ReviewResult.wrong),
                    child: const Text('不会'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : () => _rate(ReviewResult.right),
                    child: const Text('会'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value, ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, height: 1.5)),
      ],
    );
  }
}
