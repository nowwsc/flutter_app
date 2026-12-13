import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../services/ai/ai_client.dart';
import '../../diagnosis/domain/error_diagnosis.dart';
import '../../review/domain/variant_question.dart';
import '../../review/presentation/review_card_page.dart';
import '../../structure/domain/knowledge_node.dart';
import '../../structure/presentation/reading_page.dart';
import '../domain/error_record.dart';

/// P08 返回给 P05 的意图。删除需要 P05 在撤销期结束后才落库。
enum ErrorDetailAction { delete }

/// P08 错题详情。可编辑三字段与错误类型、可删除、可跳回原文出处。
class ErrorDetailPage extends ConsumerStatefulWidget {
  const ErrorDetailPage({required this.record, this.node, super.key});

  final ErrorRecord record;
  final KnowledgeNode? node;

  @override
  ConsumerState<ErrorDetailPage> createState() => _ErrorDetailPageState();
}

class _ErrorDetailPageState extends ConsumerState<ErrorDetailPage> {
  final _formKey = GlobalKey<FormState>();
  late ErrorRecord _record;
  late final TextEditingController _question;
  late final TextEditingController _userAnswer;
  late final TextEditingController _correctAnswer;
  ErrorType? _errorType;

  bool _editing = false;
  bool _saving = false;
  bool _diagnosing = false;
  String? _diagnosisError;
  bool _generatingVariant = false;
  String? _variantError;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
    _question = TextEditingController(text: _record.question);
    _userAnswer = TextEditingController(text: _record.userAnswer);
    _correctAnswer = TextEditingController(text: _record.correctAnswer);
    _errorType = _record.errorType;
  }

  @override
  void dispose() {
    _question.dispose();
    _userAnswer.dispose();
    _correctAnswer.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(updateErrorProvider)(
        _record.id,
        ErrorRecordDraft(
          bookId: _record.bookId,
          question: _question.text,
          userAnswer: _userAnswer.text,
          correctAnswer: _correctAnswer.text,
          inputMethod: _record.inputMethod,
          nodeId: _record.nodeId,
          errorType: _errorType,
          originalImage: _record.originalImage,
          ocrConfidence: _record.ocrConfidence,
        ),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _record = _record.copyWith(
          question: _question.text.trim(),
          userAnswer: _userAnswer.text.trim(),
          correctAnswer: _correctAnswer.text.trim(),
          errorType: _errorType,
        );
        _editing = false;
      });
      _message('已保存');
    } on ErrorRecordValidationException catch (error) {
      _message(error.errors.values.first);
    } on Object {
      _message('保存失败，请重试');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _toggleEditing() {
    if (_editing) {
      // 取消编辑时回到已保存内容。
      _question.text = _record.question;
      _userAnswer.text = _record.userAnswer;
      _correctAnswer.text = _record.correctAnswer;
      _errorType = _record.errorType;
    }
    setState(() => _editing = !_editing);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('错题详情'),
        actions: [
          IconButton(
            tooltip: _editing ? '取消编辑' : '编辑',
            onPressed: _saving ? null : _toggleEditing,
            icon: Icon(_editing ? Icons.close : Icons.edit_outlined),
          ),
          IconButton(
            tooltip: '删除错题',
            onPressed: _saving
                ? null
                : () => Navigator.of(context).pop(ErrorDetailAction.delete),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          children: [
            _field(
              controller: _question,
              label: '题干',
              minLines: 3,
              maxLines: 8,
            ),
            const SizedBox(height: 14),
            _field(controller: _userAnswer, label: '我的答案', minLines: 1),
            const SizedBox(height: 14),
            _field(controller: _correctAnswer, label: '正确答案', minLines: 1),
            const SizedBox(height: 18),
            Text(
              '错误类型',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final type in ErrorType.values)
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _errorType == type,
                    onSelected: _editing
                        ? (selected) => setState(
                            () => _errorType = selected ? type : null,
                          )
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (_editing)
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('保存修改'),
              ),
            const SizedBox(height: 24),
            _buildDiagnosis(),
            const SizedBox(height: 16),
            _buildVariant(),
            const SizedBox(height: 16),
            // P08 的手动复习入口：自评结果写入 review_log 并更新节点状态。
            FilledButton.icon(
              onPressed: _practiceOriginal,
              icon: const Icon(Icons.repeat, size: 18),
              label: const Text('加入复习'),
            ),
            const SizedBox(height: 16),
            if (widget.node != null) _SourceEntry(node: widget.node!),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required int minLines,
    int maxLines = 3,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: !_editing,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '请填写$label';
        }
        return null;
      },
    );
  }

  // ---- T21 错题诊断 ----
  Widget _buildDiagnosis() {
    final colors = Theme.of(context).colorScheme;
    if (_diagnosing) {
      return _card(
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_outlined, size: 16, color: colors.primary),
              const SizedBox(width: 6),
              Text('AI 诊断', style: Theme.of(context).textTheme.labelLarge),
              const Spacer(),
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '正在分析错题…',
            style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
          ),
        ],
      );
    }

    if (_record.hasDiagnosis) {
      final confidence = _record.aiConfidence;
      return _card(
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_outlined, size: 16, color: colors.primary),
              const SizedBox(width: 6),
              Text('AI 诊断', style: Theme.of(context).textTheme.labelLarge),
              const Spacer(),
              if (_record.errorType != null)
                Chip(
                  label: Text(
                    _record.errorType!.label,
                    style: const TextStyle(fontSize: 11),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 8),
          _diagnosisRow('诊断', _record.aiDiagnosis!),
          if (_record.aiAdvice != null) ...[
            const SizedBox(height: 6),
            _diagnosisRow('改进建议', _record.aiAdvice!),
          ],
          if (_record.aiAnchorQuote != null) ...[
            const SizedBox(height: 6),
            _diagnosisRow('原文引用', _record.aiAnchorQuote!),
          ],
          if (confidence != null) ...[
            const SizedBox(height: 6),
            Text(
              '置信度 ${(confidence * 100).round()}%',
              style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
            ),
          ],
          const Divider(height: 18),
          // 卡片容器带背景色，ListTile 需在最近的 Material 上绘制水墨效果，
          // 否则会触发「ListTile 背景不可见」断言并在测试中失败。
          Material(
            color: Colors.transparent,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                '标记诊断存疑',
                style: TextStyle(fontSize: 13),
              ),
              value: _record.diagnosisDoubt,
              onChanged: _toggleDoubt,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _runDiagnosis,
              child: const Text('重新诊断'),
            ),
          ),
        ],
      );
    }

    return _card(
      children: [
        Row(
          children: [
            Icon(Icons.auto_awesome_outlined, size: 16, color: colors.primary),
            const SizedBox(width: 6),
            Text('AI 诊断', style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _diagnosisError ?? '点击下方按钮获取 AI 诊断与原文引用',
          style: TextStyle(
            fontSize: 13,
            color: _diagnosisError != null
                ? colors.error
                : colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.tonal(
          onPressed: _runDiagnosis,
          child: const Text('获取 AI 诊断'),
        ),
      ],
    );
  }

  // ---- T22 变式训练 ----
  Widget _buildVariant() {
    final colors = Theme.of(context).colorScheme;
    return _card(
      children: [
        Row(
          children: [
            Icon(Icons.edit_note_outlined, size: 16, color: colors.primary),
            const SizedBox(width: 6),
            Text('变式训练', style: Theme.of(context).textTheme.labelLarge),
            const Spacer(),
            if (_generatingVariant)
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _variantError ?? '生成一道考查同一知识点、情境不同的变式题，作答结果记入复习记录。',
          style: TextStyle(
            fontSize: 13,
            color: _variantError != null
                ? colors.error
                : colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            FilledButton.tonal(
              onPressed: _generatingVariant ? null : _generateVariant,
              child: const Text('生成变式题'),
            ),
            // 生成失败时按手册 6.4 降级：复习卡片退回原题重做。
            if (_variantError != null)
              OutlinedButton(
                onPressed: _generatingVariant ? null : _practiceOriginal,
                child: const Text('重做原题'),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _generateVariant() async {
    setState(() {
      _generatingVariant = true;
      _variantError = null;
    });
    try {
      final variant = await ref.read(generateVariantProvider)(
        _record,
        node: widget.node,
      );
      if (!mounted) {
        return;
      }
      await _openReviewCard(
        question: variant.question,
        correctAnswer: variant.answer,
        explanation: variant.explanation,
        anchorQuote: variant.anchorQuote,
      );
    } on VariantGenerationException catch (error) {
      if (mounted) {
        setState(() => _variantError = error.message);
      }
    } on VariantOutOfScopeException {
      if (mounted) {
        setState(() => _variantError = '变式题超出教材范围，已退回原题重做');
      }
    } on AiException catch (error) {
      if (mounted) {
        setState(() => _variantError = '变式题生成失败：${error.message}');
      }
    } on Object {
      if (mounted) {
        setState(() => _variantError = '变式题生成失败，请稍后重试');
      }
    } finally {
      if (mounted) {
        setState(() => _generatingVariant = false);
      }
    }
  }

  void _practiceOriginal() {
    _openReviewCard(
      question: _record.question,
      correctAnswer: _record.correctAnswer,
      myAnswer: _record.userAnswer,
      anchorQuote: _record.aiAnchorQuote,
    );
  }

  Future<void> _openReviewCard({
    required String question,
    required String correctAnswer,
    String? myAnswer,
    String? explanation,
    String? anchorQuote,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ReviewCardPage(
          question: question,
          correctAnswer: correctAnswer,
          myAnswer: myAnswer,
          explanation: explanation,
          anchorQuote: anchorQuote,
          nodeId: widget.node?.id ?? _record.nodeId,
          errorId: _record.id,
        ),
      ),
    );
  }

  Widget _card({required List<Widget> children}) {    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _diagnosisRow(String label, String value) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, height: 1.5)),
      ],
    );
  }

  Future<void> _runDiagnosis() async {
    setState(() {
      _diagnosing = true;
      _diagnosisError = null;
    });
    try {
      final result = await ref.read(diagnoseErrorProvider)(
        _record,
        node: widget.node,
      );
      await ref.read(errorRecordRepositoryProvider).saveDiagnosis(
        _record.id,
        errorType: result.errorType,
        diagnosis: result.diagnosis,
        advice: result.advice,
        anchorQuote: result.anchorQuote,
        confidence: result.confidence,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _record = _record.copyWith(
          errorType: result.errorType,
          aiDiagnosis: result.diagnosis,
          aiAdvice: result.advice,
          aiAnchorQuote: result.anchorQuote,
          aiConfidence: result.confidence,
          diagnosisDoubt: false,
        );
      });
    } on ErrorDiagnosisException catch (error) {
      if (mounted) {
        setState(() => _diagnosisError = error.message);
      }
    } on AiException catch (error) {
      if (mounted) {
        setState(() => _diagnosisError = '诊断失败：${error.message}');
      }
    } on Object {
      if (mounted) {
        setState(() => _diagnosisError = '诊断失败，请稍后重试');
      }
    } finally {
      if (mounted) {
        setState(() => _diagnosing = false);
      }
    }
  }

  Future<void> _toggleDoubt(bool doubt) async {
    try {
      await ref
          .read(errorRecordRepositoryProvider)
          .setDiagnosisDoubt(_record.id, doubt);
      if (mounted) {
        setState(() => _record = _record.copyWith(diagnosisDoubt: doubt));
      }
    } on Object {
      _message('存疑标记失败，请重试');
    }
  }
}

/// 原文出处，点击回到该知识点在原文中的位置。
class _SourceEntry extends StatelessWidget {
  const _SourceEntry({required this.node});

  final KnowledgeNode node;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.menu_book_outlined, color: colors.primary),
      title: const Text('原文出处'),
      subtitle: Text(
        node.anchorPath,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(
        '/library/books/${node.bookId}/reading',
        extra: ReadingTarget(
          bookId: node.bookId,
          chapterId: node.chapterId,
          node: node,
        ),
      ),
    );
  }
}
