import 'dart:async';

import 'package:cuoti_wisdom_tree/services/share/platform_share_inbox.dart';
import 'package:cuoti_wisdom_tree/services/share/shared_payload.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

void main() {
  void mockShare({
    List<SharedMediaFile> initial = const [],
    Stream<List<SharedMediaFile>> events = const Stream.empty(),
  }) {
    ReceiveSharingIntent.setMockValues(
      initialMedia: initial,
      mediaStream: events,
    );
  }

  test('冷启动携带文本时产出文本内容', () async {
    mockShare(
      initial: [
        SharedMediaFile(path: '  分享来的题干  ', type: SharedMediaType.text),
      ],
    );

    final payloads = await const PlatformShareInbox().watch().toList();

    expect(payloads, hasLength(1));
    expect(payloads.single.text, '分享来的题干');
    expect(payloads.single.imagePath, isNull);
  });

  test('分享图片时产出图片路径', () async {
    mockShare(
      initial: [
        SharedMediaFile(path: '/tmp/shared.jpg', type: SharedMediaType.image),
      ],
    );

    final payloads = await const PlatformShareInbox().watch().toList();

    expect(payloads.single.imagePath, '/tmp/shared.jpg');
    expect(payloads.single.text, isNull);
  });

  test('运行中通过分享菜单进入的内容也会被接收', () async {
    final controller = StreamController<List<SharedMediaFile>>();
    addTearDown(controller.close);
    mockShare(events: controller.stream);

    final payloads = <SharedPayload>[];
    final subscription = const PlatformShareInbox().watch().listen(payloads.add);

    controller.add([
      SharedMediaFile(path: '运行中分享', type: SharedMediaType.text),
    ]);
    await Future<void>.delayed(Duration.zero);

    expect(payloads.single.text, '运行中分享');
    await subscription.cancel();
  });

  test('没有可用内容时不产出事件', () async {
    mockShare(
      initial: [
        SharedMediaFile(path: '/tmp/video.mp4', type: SharedMediaType.video),
      ],
    );

    final payloads = await const PlatformShareInbox().watch().toList();
    expect(payloads, isEmpty);
  });
}
