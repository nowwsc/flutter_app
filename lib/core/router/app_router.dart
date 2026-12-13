import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/capture/domain/error_record.dart';
import '../../features/capture/presentation/capture_page.dart';
import '../../features/capture/presentation/error_entry_page.dart';
import '../../features/library/presentation/library_page.dart';
import '../../features/search/presentation/search_page.dart';
import '../../features/review/presentation/review_page.dart';
import '../../features/settings/presentation/ai_settings_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/structure/domain/knowledge_node.dart';
import '../../features/structure/presentation/chapter_list_page.dart';
import '../../features/structure/presentation/node_detail_page.dart';
import '../../features/structure/presentation/reading_page.dart';
import '../../features/sync/presentation/sync_settings_page.dart';
import '../widgets/app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/library',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/library',
                builder: (context, state) => const LibraryPage(),
                routes: [
                  GoRoute(
                    path: 'capture',
                    builder: (context, state) => CapturePage(
                      bookId: state.uri.queryParameters['bookId'],
                      initialImagePath: state.uri.queryParameters['image'],
                    ),
                  ),
                  GoRoute(
                    // 分享导入的文本直接入表单，来源记为 share。
                    path: 'entry',
                    builder: (context, state) => ErrorEntryPage(
                      bookId: state.uri.queryParameters['bookId'],
                      initialQuestion: state.uri.queryParameters['text'],
                      inputMethod: ErrorInputMethod.share,
                    ),
                  ),
                  GoRoute(
                    path: 'search',
                    builder: (context, state) => const SearchPage(),
                  ),
                  GoRoute(
                    path: 'books/:bookId',
                    builder: (context, state) => ChapterListPage(
                      bookId: state.pathParameters['bookId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'nodes/:nodeId',
                        builder: (context, state) => NodeDetailPage(
                          node: state.extra! as KnowledgeNode,
                        ),
                      ),
                      GoRoute(
                        // 原文定位：从错题跳回原文并高亮锚点段落。
                        path: 'reading',
                        builder: (context, state) => ReadingPage(
                          target: state.extra! as ReadingTarget,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/review',
                builder: (context, state) => const ReviewPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsPage(),
                routes: [
                  GoRoute(
                    path: 'ai',
                    builder: (context, state) => const AiSettingsPage(),
                  ),
                  GoRoute(
                    path: 'sync',
                    builder: (context, state) => const SyncSettingsPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
