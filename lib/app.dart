import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'services/share/shared_payload.dart';

class CuotiWisdomTreeApp extends ConsumerStatefulWidget {
  const CuotiWisdomTreeApp({super.key});

  @override
  ConsumerState<CuotiWisdomTreeApp> createState() => _CuotiWisdomTreeAppState();
}

class _CuotiWisdomTreeAppState extends ConsumerState<CuotiWisdomTreeApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<SharedPayload>? _shareSubscription;

  @override
  void initState() {
    super.initState();
    // 手册表 8：文本直接入表单，图片走 OCR，无可用内容时提示并转手打。
    _shareSubscription = ref
        .read(shareInboxProvider)
        .watch()
        .listen(_onShared, onError: (Object _) {});
  }

  @override
  void dispose() {
    _shareSubscription?.cancel();
    super.dispose();
  }

  void _onShared(SharedPayload payload) {
    final router = ref.read(appRouterProvider);
    final value = payload.normalized();

    final text = value.text;
    if (text != null) {
      router.push(
        Uri(
          path: '/library/entry',
          queryParameters: {'text': text},
        ).toString(),
      );
      return;
    }

    final image = value.imagePath;
    if (image != null) {
      router.push(
        Uri(
          path: '/library/capture',
          queryParameters: {'image': image},
        ).toString(),
      );
      return;
    }

    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('分享内容为空，已转手动输入')));
    router.push('/library/entry');
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: '错题智慧树',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      scaffoldMessengerKey: _messengerKey,
      routerConfig: router,
    );
  }
}
