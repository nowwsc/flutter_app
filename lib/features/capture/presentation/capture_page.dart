import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../domain/capture_session.dart';
import '../domain/error_record.dart';
import 'crop_editor.dart';
import 'error_entry_page.dart';
import 'ocr_review_page.dart';

/// P06 拍照录入：相机预览、裁剪框、重拍、确认。
/// 无相机设备降级为相册选择；识别失败可转手打（手打表单在 T14 接入）。
class CapturePage extends ConsumerStatefulWidget {
  const CapturePage({this.bookId, this.initialImagePath, super.key});

  /// 从某本书进入录入时携带，表单可据此直接绑定教材。
  final String? bookId;

  /// 分享导入的图片：跳过相机直接进入裁剪与识别。
  final String? initialImagePath;

  @override
  ConsumerState<CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends ConsumerState<CapturePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final session = ref.read(captureSessionProvider);
      final shared = widget.initialImagePath;
      if (shared != null) {
        session.usePickedImage(shared);
      } else {
        session.initialize();
      }
    });
  }

  Future<void> _pickFromGallery() async {
    final path = await ref.read(galleryImagePickerProvider).pickImage();
    if (path != null) {
      await ref.read(captureSessionProvider).usePickedImage(path);
    }
  }

  Future<void> _confirm() async {
    final session = ref.read(captureSessionProvider);
    try {
      final cropped = await session.confirm();
      if (!mounted) {
        return;
      }
      // 手册 P06 出口：识别完成进 P07。
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) =>
              OcrReviewPage(imagePath: cropped, bookId: widget.bookId),
        ),
      );
      // 从识别页返回后回到已拍状态，便于继续调整裁剪或重拍。
      if (mounted) {
        session.reopenCaptured();
      }
    } on Object {
      // 会话已记录错误并回到可重试状态，无需额外处理。
    }
  }

  /// 手打兜底：纯文本输入，支持粘贴，走同一套三字段校验与保存。
  void _manualEntry() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ErrorEntryPage(
          bookId: widget.bookId,
          inputMethod: ErrorInputMethod.manual,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(captureSessionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('录入错题')),
      body: switch (session.status) {
        CaptureStatus.initializing ||
        CaptureStatus.capturing ||
        CaptureStatus.cropping => const Center(
          child: CircularProgressIndicator(),
        ),
        CaptureStatus.unavailable => _UnavailableView(
          onPick: _pickFromGallery,
          onManual: _manualEntry,
        ),
        CaptureStatus.failure => _FailureView(
          message: session.errorMessage ?? '操作失败，请重试',
          onRetry: session.retake,
          onManual: _manualEntry,
        ),
        CaptureStatus.preview => _PreviewView(
          session: session,
          onManual: _manualEntry,
        ),
        CaptureStatus.captured => _CapturedView(
          session: session,
          onConfirm: _confirm,
        ),
        CaptureStatus.confirmed => const Center(
          child: CircularProgressIndicator(),
        ),
      },
    );
  }
}

class _PreviewView extends StatelessWidget {
  const _PreviewView({required this.session, required this.onManual});

  final CaptureSession session;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                color: Colors.black,
                child: session.buildPreview() ??
                    Center(
                      child: Text(
                        '正在启动相机…',
                        style: TextStyle(color: colors.onInverseSurface),
                      ),
                    ),
              ),
              // 取景参考框，默认对准整页。
              IgnorePointer(
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white70, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(onPressed: onManual, child: const Text('手动输入')),
                _ShutterButton(
                  key: const ValueKey('capture-shutter'),
                  onTap: session.capture,
                ),
                const SizedBox(width: 72),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '拍照',
      button: true,
      child: InkResponse(
        onTap: onTap,
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Theme.of(context).colorScheme.primary, width: 4),
          ),
          child: Center(
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CapturedView extends StatelessWidget {
  const _CapturedView({required this.session, required this.onConfirm});

  final CaptureSession session;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final aspectRatio = session.imageAspectRatio;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: aspectRatio == null
                ? Image.file(File(session.imagePath!), fit: BoxFit.contain)
                : AspectRatio(
                    aspectRatio: aspectRatio,
                    child: CropEditor(
                      imagePath: session.imagePath!,
                      crop: session.crop,
                      onChanged: session.updateCrop,
                    ),
                  ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: session.retake,
                    icon: const Icon(Icons.refresh),
                    label: const Text('重拍'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onConfirm,
                    icon: const Icon(Icons.check),
                    label: const Text('确认'),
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

class _UnavailableView extends StatelessWidget {
  const _UnavailableView({required this.onPick, required this.onManual});

  final VoidCallback onPick;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.photo_camera_outlined, size: 56, color: colors.primary),
            const SizedBox(height: 16),
            const Text('此设备没有可用相机'),
            const SizedBox(height: 8),
            Text(
              '可以从相册选择题目照片，或直接手动输入。',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('从相册选择'),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: onManual, child: const Text('手动输入')),
          ],
        ),
      ),
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({
    required this.message,
    required this.onRetry,
    required this.onManual,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            const SizedBox(height: 20),
            FilledButton(onPressed: onRetry, child: const Text('重试')),
            TextButton(onPressed: onManual, child: const Text('手动输入')),
          ],
        ),
      ),
    );
  }
}
