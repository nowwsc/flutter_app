import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ulid/ulid.dart';

import '../../../core/di/providers.dart';
import '../../library/domain/book.dart';
import '../../structure/domain/knowledge_node.dart';
import '../domain/draft.dart';
import '../domain/error_record.dart';

/// P07 录入确认。手册 5.3：只要求题干、我的答案、正确答案三个字段非空，
/// 知识点与错误类型折叠为可选，避免用户因选不出而放弃保存。
class ErrorEntryPage extends ConsumerStatefulWidget {
  const ErrorEntryPage({
    this.bookId,
    this.initialQuestion,
    this.imagePath,
    this.ocrConfidence,
    this.inputMethod,
    super.key,
  });

  /// 已知上下文时直接绑定教材；为 null 时由页面提供教材选择。
  final String? bookId;
  final String? initialQuestion;
  final String? imagePath;
  final double? ocrConfidence;

  /// 未指定时按是否带图片推断：有图视为 OCR，无图视为手打。
  final ErrorInputMethod? inputMethod;

  @override
  ConsumerState<ErrorEntryPage> createState() => _ErrorEntryPageState();
}

class _ErrorEntryPageState extends ConsumerState<ErrorEntryPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _questionController;
  final _userAnswerController = TextEditingController();
  final _correctAnswerController = TextEditingController();

  String? _bookId;
  String? _nodeId;
  ErrorType? _errorType;
  bool _saving = false;

  /// 草稿自动保存的防抖定时器。
  Timer? _debounce;

  /// 正在回填草稿时屏蔽监听器，避免把刚恢复的内容又写一遍。
  bool _restoring = false;

  /// 当前草稿 id：恢复时沿用旧 id，否则新建。
  String _draftId = Ulid().toString();

  @override
  void initState() {
    super.initState();
    _bookId = widget.bookId;
    final initial = widget.initialQuestion ?? '';
    _questionController = TextEditingController(text: initial);
    // 手册 7.3：光标默认落在题干末尾，因为用户最常补的是被截断的尾巴。
    _questionController.selection = TextSelection.collapsed(
      offset: initial.length,
    );
    // 任意字段变化都防抖写草稿，崩溃后重进可恢复。
    _questionController.addListener(_schedulePersist);
    _userAnswerController.addListener(_schedulePersist);
    _correctAnswerController.addListener(_schedulePersist);
    // 仅无预置内容时恢复旧草稿：拍照/分享带入的新内容不应被旧草稿覆盖。
    if (widget.initialQuestion == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _restoreDraft());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _questionController.dispose();
    _userAnswerController.dispose();
    _correctAnswerController.dispose();
    super.dispose();
  }

  Future<void> _restoreDraft() async {
    if (!mounted) {
      return;
    }
    final draft = await ref.read(draftRepositoryProvider).loadLatest();
    if (!mounted || draft == null) {
      return;
    }
    _restoring = true;
    _draftId = draft.id;
    _bookId = draft.bookId ?? _bookId;
    _nodeId = draft.nodeId;
    _errorType = draft.errorType;
    _questionController.text = draft.question;
    _userAnswerController.text = draft.userAnswer ?? '';
    _correctAnswerController.text = draft.correctAnswer ?? '';
    _questionController.selection = TextSelection.collapsed(
      offset: draft.question.length,
    );
    _restoring = false;
    if (mounted) {
      setState(() {});
    }
  }

  void _schedulePersist() {
    if (_restoring || !mounted) {
      return;
    }
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _persistDraft);
  }

  Future<void> _persistDraft() async {
    if (!mounted) {
      return;
    }
    await ref.read(draftRepositoryProvider).save(
          Draft(
            id: _draftId,
            question: _questionController.text,
            userAnswer: _userAnswerController.text.isEmpty
                ? null
                : _userAnswerController.text,
            correctAnswer: _correctAnswerController.text.isEmpty
                ? null
                : _correctAnswerController.text,
            errorType: _errorType,
            bookId: _bookId,
            nodeId: _nodeId,
            imagePath: widget.imagePath,
            inputMethod: widget.inputMethod ??
                (widget.imagePath == null
                    ? null
                    : ErrorInputMethod.ocr),
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<void> _save(String bookId) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(saveErrorProvider)(
        ErrorRecordDraft(
          bookId: bookId,
          question: _questionController.text,
          userAnswer: _userAnswerController.text,
          correctAnswer: _correctAnswerController.text,
          inputMethod:
              widget.inputMethod ??
              (widget.imagePath == null
                  ? ErrorInputMethod.manual
                  : ErrorInputMethod.ocr),
          nodeId: _nodeId,
          errorType: _errorType,
          originalImage: widget.imagePath,
          ocrConfidence: widget.ocrConfidence,
        ),
      );
      if (!mounted) {
        return;
      }
      // 保存成功：清掉自动保存的草稿，避免下次打开恢复到已落库的内容。
      _debounce?.cancel();
      await ref.read(draftRepositoryProvider).clear();
      if (!mounted) {
        return;
      }
      // 保存成功回来源页。
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('已保存')));
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on ErrorRecordValidationException catch (error) {
      if (mounted) {
        _showMessage(error.errors.values.first);
      }
    } on Object {
      if (mounted) {
        _showMessage('保存失败，草稿已保留，请重试');
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final books = ref.watch(bookSummariesProvider);
    final summaries = books.value ?? const [];
    final bookId = _bookId ?? (summaries.isEmpty ? null : summaries.first.id);

    return Scaffold(
      appBar: AppBar(title: const Text('确认错题')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            TextFormField(
              controller: _questionController,
              autofocus: true,
              minLines: 3,
              maxLines: 6,
              textInputAction: TextInputAction.newline,
              decoration: const InputDecoration(
                labelText: '题干',
                hintText: '粘贴或输入完整题干',
                alignLabelWithHint: true,
              ),
              validator: _required('请填写题干'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _userAnswerController,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(labelText: '我的答案'),
              validator: _required('请填写我的答案'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _correctAnswerController,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(labelText: '正确答案'),
              validator: _required('请填写正确答案'),
            ),
            const SizedBox(height: 8),
            _OptionalSection(
              bookId: bookId,
              showBookPicker: widget.bookId == null,
              books: summaries,
              selectedBookId: bookId,
              onBookChanged: (value) {
                setState(() {
                  _bookId = value;
                  _nodeId = null;
                });
                _schedulePersist();
              },
              nodeId: _nodeId,
              onNodeChanged: (value) {
                setState(() => _nodeId = value);
                _schedulePersist();
              },
              errorType: _errorType,
              onErrorTypeChanged: (value) {
                setState(() => _errorType = value);
                _schedulePersist();
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving || bookId == null
                  ? null
                  : () => _save(bookId),
              child: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('保存'),
            ),
            if (bookId == null) ...[
              const SizedBox(height: 10),
              Text(
                '请先在书架导入一本教材再录入错题',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  FormFieldValidator<String> _required(String message) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return message;
      }
      return null;
    };
  }
}

/// 可选项区：教材、知识点、错误类型。默认折叠，需要时再展开。
class _OptionalSection extends ConsumerWidget {
  const _OptionalSection({
    required this.bookId,
    required this.showBookPicker,
    required this.books,
    required this.selectedBookId,
    required this.onBookChanged,
    required this.nodeId,
    required this.onNodeChanged,
    required this.errorType,
    required this.onErrorTypeChanged,
  });

  final String? bookId;
  final bool showBookPicker;
  final List<BookSummary> books;
  final String? selectedBookId;
  final ValueChanged<String?> onBookChanged;
  final String? nodeId;
  final ValueChanged<String?> onNodeChanged;
  final ErrorType? errorType;
  final ValueChanged<ErrorType?> onErrorTypeChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nodes = bookId == null
        ? const <KnowledgeNode>[]
        : ref.watch(bookNodesProvider(bookId!)).value ?? const [];

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      title: Text(
        '更多信息（可选）',
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      children: [
        if (showBookPicker)
          DropdownButtonFormField<String>(
            initialValue: selectedBookId,
            decoration: const InputDecoration(labelText: '教材'),
            items: [
              for (final book in books)
                DropdownMenuItem(
                  value: book.id,
                  child: Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: onBookChanged,
          ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String?>(
          initialValue: nodeId,
          decoration: const InputDecoration(labelText: '知识点'),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('不指定（进入待归类）'),
            ),
            for (final node in nodes)
              DropdownMenuItem<String?>(
                value: node.id,
                child: Text(
                  node.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: onNodeChanged,
        ),
        const SizedBox(height: 14),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            '错误类型',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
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
                selected: errorType == type,
                onSelected: (selected) =>
                    onErrorTypeChanged(selected ? type : null),
              ),
          ],
        ),
      ],
    );
  }
}
