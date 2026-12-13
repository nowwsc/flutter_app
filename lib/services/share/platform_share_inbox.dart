import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import 'share_inbox.dart';
import 'shared_payload.dart';

/// 基于 receive_sharing_intent 的移动端实现。
/// 桌面端没有系统分享菜单，直接返回空流。
class PlatformShareInbox implements ShareInbox {
  const PlatformShareInbox();

  @override
  Stream<SharedPayload> watch() async* {
    final initial = await _safeInitial();
    if (initial != null && initial.isNotEmpty) {
      // 先解析再 reset：插件实现会原地清空初始列表。
      final payload = _toPayload(initial);
      await ReceiveSharingIntent.instance.reset();
      if (payload != null && !payload.isEmpty) {
        yield payload;
      }
    }

    yield* ReceiveSharingIntent.instance
        .getMediaStream()
        .map(_toPayload)
        .where((payload) => payload != null && !payload.isEmpty)
        .cast<SharedPayload>();
  }

  /// 首次启动时应用可能由分享拉起，需要主动取一次初始内容。
  Future<List<SharedMediaFile>?> _safeInitial() async {
    try {
      return await ReceiveSharingIntent.instance.getInitialMedia();
    } on Object {
      // 平台未实现或无分享入口，视为没有内容。
      return null;
    }
  }

  /// 只取第一条可用内容：文本直接入表单，图片走 OCR。
  SharedPayload? _toPayload(List<SharedMediaFile> files) {
    for (final file in files) {
      switch (file.type) {
        case SharedMediaType.text:
        case SharedMediaType.url:
          return SharedPayload(text: file.path).normalized();
        case SharedMediaType.image:
          return SharedPayload(imagePath: file.path).normalized();
        case SharedMediaType.video:
        case SharedMediaType.file:
          break;
      }
    }
    return null;
  }
}
