import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../core/di/providers.dart';
import '../domain/book.dart';
import '../domain/book_import.dart';

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  bool _isImporting = false;

  /// 启动恢复只做一次，避免重建或流刷新时重复解析。
  bool _resumeStarted = false;

  @override
  void initState() {
    super.initState();
    // 手册 6.1 与发布清单：解析被中断后重进应能接着做。
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _resumeInterruptedParses(),
    );
  }

  /// 上次会话被杀掉时，书籍可能停在 pending/parsing。
  /// 启动后对这些书各重试一次解析，失败则保持原状态、不打扰用户。
  Future<void> _resumeInterruptedParses() async {
    if (_resumeStarted) {
      return;
    }
    _resumeStarted = true;

    final List<BookSummary> books;
    try {
      books = await ref.read(bookSummariesProvider.future);
    } on Object {
      return;
    }

    for (final book in books) {
      if (book.parseStatus != BookParseStatus.pending &&
          book.parseStatus != BookParseStatus.parsing) {
        continue;
      }
      if (!mounted) {
        return;
      }
      try {
        await ref.read(parseBookProvider)(book.id);
      } on Object {
        // 文件损坏等原因再次失败：保留 failed/原状态，不弹提示。
      }
    }
  }

  Future<void> _importBook() async {
    if (_isImporting) {
      return;
    }

    final picked = await ref.read(bookFilePickerProvider).pick();
    if (picked == null || !mounted) {
      return;
    }

    setState(() => _isImporting = true);
    try {
      final outcome = await ref.read(importBookProvider)(
        picked.path,
        displayName: picked.name,
      );
      if (!mounted) {
        return;
      }

      switch (outcome) {
        case AlreadyImportedBook(:final bookId):
          _showMessage('这本教材已在书架中');
          context.push('/library/books/$bookId');
        case ImportedBook(:final bookId):
          await _parseQuietly(bookId);
          if (!mounted) {
            return;
          }
          _showMessage('已导入「${p.basenameWithoutExtension(picked.name)}」');
          context.push('/library/books/$bookId');
      }
    } on BookImportException catch (error) {
      if (mounted) {
        _showMessage(error.message);
      }
    } catch (_) {
      if (mounted) {
        _showMessage('导入失败，请重试');
      }
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  Future<void> _parseQuietly(String bookId) async {
    try {
      await ref.read(parseBookProvider)(bookId);
    } on Object {
      if (mounted) {
        _showMessage('已导入，但章节解析失败');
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

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '错题智慧树',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: '检索错题',
            onPressed: () => context.push('/library/search'),
            icon: const Icon(Icons.search),
          ),
          if (_isImporting)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(
              tooltip: '导入书籍',
              onPressed: _importBook,
              icon: const Icon(Icons.add_outlined),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: books.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('书架加载失败'),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: () => ref.invalidate(bookSummariesProvider),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
        data: (items) => items.isEmpty
            ? _EmptyLibrary(onImport: _importBook)
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: items.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) => _BookCard(book: items[index]),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/library/capture'),
        icon: const Icon(Icons.photo_camera_outlined),
        label: const Text('录入错题'),
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({required this.onImport});

  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 42,
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              child: const Icon(Icons.account_tree_outlined, size: 42),
            ),
            const SizedBox(height: 24),
            Text(
              '从第一本教材开始',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              '导入电子书，自动生成章节与知识点，\n让每一道错题都能回到原文。',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant, height: 1.6),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onImport,
              icon: const Icon(Icons.upload_file_outlined),
              label: const Text('导入书籍'),
            ),
            const SizedBox(height: 12),
            Text(
              '支持 EPUB、PDF、TXT、DOCX',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({required this.book});

  final BookSummary book;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: colors.surface,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: const Icon(Icons.menu_book_outlined),
        ),
        title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${book.format.name.toUpperCase()} · ${_statusLabel(book.parseStatus)} · ${book.errorCount} 道错题',
              ),
              if (book.progressFraction != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: book.progressFraction,
                          minHeight: 5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '已掌握 ${book.masteredCount}/${book.nodeCount}',
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/library/books/${book.id}'),
      ),
    );
  }

  String _statusLabel(BookParseStatus status) {
    return switch (status) {
      BookParseStatus.pending => '等待解析',
      BookParseStatus.parsing => '解析中',
      BookParseStatus.ready => '可学习',
      BookParseStatus.failed => '解析失败',
    };
  }
}
