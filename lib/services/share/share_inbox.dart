import 'shared_payload.dart';

/// 系统分享收件箱。平台不支持时返回空流，调用方无需感知。
abstract interface class ShareInbox {
  Stream<SharedPayload> watch();
}

/// 无分享能力的平台（桌面端等）使用的空实现。
class NoopShareInbox implements ShareInbox {
  const NoopShareInbox();

  @override
  Stream<SharedPayload> watch() => const Stream.empty();
}
