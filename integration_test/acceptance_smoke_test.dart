import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:cuoti_wisdom_tree/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 真机启动冒烟：在真实设备/emulator 上拉起应用，确认首帧渲染无异常。
/// 这一条用来兜底「单测全过但真机一启动就崩溃」的盲区。
/// 运行：`flutter test integration_test/acceptance_smoke_test.dart -d <deviceId>`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('真机启动不崩溃并完成首帧渲染', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: CuotiWisdomTreeApp()),
    );
    // 等待路由与首屏异步初始化完成；10 秒足够，超时即视为异常。
    await tester.pumpAndSettle(const Duration(seconds: 10));

    expect(find.byType(CuotiWisdomTreeApp), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
