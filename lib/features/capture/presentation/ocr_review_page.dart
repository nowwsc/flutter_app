import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../services/ocr/ocr_result.dart';
import '../../../services/ocr/ocr_service.dart';
import 'error_entry_page.dart';

/// P07 识别结果（占位）。展示逐行文本与整体置信度，
/// 置信度低于阈值的行标为「待核对」，可整段重识别或转手动输入。
/// 三字段录入表单在 [ErrorEntryPage] 中补全。
class OcrReviewPage extends ConsumerStatefulWidget {
  const OcrReviewPage({required this.imagePath, this.bookId, super.key});

  final String imagePath;
  final String? bookId;

  @override
  ConsumerState<OcrReviewPage> createState() => _OcrReviewPageState();
}

class _OcrReviewPageState extends ConsumerState<OcrReviewPage> {
  OcrResult? _result;
  OcrException? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_recognize);
  }

  Future<void> _recognize() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await ref.read(recognizeErrorProvider)(widget.imagePath);
      if (!mounted) {
        return;
      }
      setState(() {
        _result = result;
        _loading = false;
      });
    } on OcrException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _manualEntry() {
    // 手册 C04：转手打时不丢失已识别内容。若此前识别出过文字
    // （例如重新识别失败），把文本预填进表单，用户只需补充修正。
    final recognized = _result?.text.trim();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ErrorEntryPage(
          bookId: widget.bookId,
          initialQuestion: recognized == null || recognized.isEmpty
              ? null
              : recognized,
        ),
      ),
    );
  }

  void _next(OcrResult result) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ErrorEntryPage(
          bookId: widget.bookId,
          initialQuestion: result.text,
          imagePath: widget.imagePath,
          ocrConfidence: result.confidence,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('识别结果'),
        actions: [
          if (!_loading)
            IconButton(
              tooltip: '重新识别',
              onPressed: _recognize,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = _error;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                error.unavailable
                    ? Icons.cloud_off_outlined
                    : Icons.error_outline,
                size: 48,
                color: colors.error,
              ),
              const SizedBox(height: 16),
              Text(error.message, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _manualEntry,
                icon: const Icon(Icons.keyboard_outlined),
                label: const Text('手动输入'),
              ),
              if (!error.unavailable)
                TextButton(onPressed: _recognize, child: const Text('重新识别')),
            ],
          ),
        ),
      );
    }

    final result = _result!;
    if (result.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.text_fields, size: 48, color: colors.outline),
              const SizedBox(height: 16),
              const Text('没有识别到文字'),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _manualEntry,
                icon: const Icon(Icons.keyboard_outlined),
                label: const Text('手动输入'),
              ),
            ],
          ),
        ),
      );
    }

    final suspicious = result.lowConfidenceLines.length;
    return Column(
      children: [
        _ConfidenceHeader(
          confidence: result.confidence,
          suspiciousCount: suspicious,
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: result.lines.length,
            itemBuilder: (context, index) =>
                OcrLineTile(line: result.lines[index]),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _manualEntry,
                    icon: const Icon(Icons.keyboard_outlined),
                    label: const Text('手动输入'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _next(result),
                    child: const Text('下一步'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 顶部汇总：整体置信度与可疑行数量。
class _ConfidenceHeader extends StatelessWidget {
  const _ConfidenceHeader({
    required this.confidence,
    required this.suspiciousCount,
  });

  final double confidence;
  final int suspiciousCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final percent = (confidence * 100).round();
    final hasSuspicious = suspiciousCount > 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Icon(
            hasSuspicious ? Icons.error_outline : Icons.check_circle_outline,
            size: 18,
            color: hasSuspicious ? colors.error : colors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hasSuspicious
                  ? '整体置信度 $percent%，$suspiciousCount 行待核对'
                  : '整体置信度 $percent%，未发现可疑行',
              style: TextStyle(
                fontSize: 13,
                color: hasSuspicious ? colors.error : colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 单行识别结果，低置信度行加底色与「待核对」标记。
class OcrLineTile extends StatelessWidget {
  const OcrLineTile({required this.line, super.key});

  final OcrLine line;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final low = line.isLowConfidence;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: low ? colors.errorContainer.withValues(alpha: 0.45) : null,
        borderRadius: BorderRadius.circular(8),
        border: low
            ? Border.all(color: colors.error.withValues(alpha: 0.6))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(line.text, style: const TextStyle(height: 1.5)),
          ),
          if (low) ...[
            const SizedBox(width: 8),
            Text(
              '待核对',
              style: TextStyle(
                fontSize: 11,
                color: colors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
