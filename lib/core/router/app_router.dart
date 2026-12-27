import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/core/widgets/main_shell.dart';
import 'package:want2dance/features/backup/presentation/backup_screen.dart';
import 'package:want2dance/features/choreo/presentation/choreo_category_screen.dart';
import 'package:want2dance/features/choreo/presentation/choreo_editor_screen.dart';
import 'package:want2dance/features/choreo/presentation/choreo_list_screen.dart';
import 'package:want2dance/features/choreo/presentation/choreo_style_list_screen.dart';
import 'package:want2dance/features/ktt/presentation/ktt_screen.dart';
import 'package:want2dance/features/steps/presentation/step_detail_screen.dart';
import 'package:want2dance/features/steps/presentation/steps_catalog_screen.dart';
import 'package:want2dance/features/steps/presentation/steps_category_screen.dart';
import 'package:want2dance/features/steps/presentation/steps_style_list_screen.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter();
  ref.onDispose(router.dispose);
  return router;
});

GoRouter createAppRouter({GlobalKey<NavigatorState>? navigatorKey}) {
  final effectiveRootKey = navigatorKey ?? rootNavigatorKey;
  final choreoBranchKey = GlobalKey<NavigatorState>(debugLabel: 'choreoBranch');
  final stepsBranchKey = GlobalKey<NavigatorState>(debugLabel: 'stepsBranch');
  final kttBranchKey = GlobalKey<NavigatorState>(debugLabel: 'kttBranch');

  return GoRouter(
    navigatorKey: effectiveRootKey,
    initialLocation: '/choreo',
    debugLogDiagnostics: false,
    errorBuilder: (context, state) => _RouterErrorScreen(
      message: 'Nie udało się otworzyć adresu: ${state.uri.path}',
    ),
    routes: [
      GoRoute(
        path: '/settings',
        parentNavigatorKey: effectiveRootKey,
        builder: (context, state) => const BackupScreen(),
      ),
      // Open step detail on the root navigator so Quill toolbar and video get
      // full screen height above the bottom navigation bar.
      GoRoute(
        path: '/steps/detail/:stepId',
        parentNavigatorKey: effectiveRootKey,
        redirect: (context, state) {
          final id = _parsePositiveId(state.pathParameters['stepId']);
          return id == null ? '/steps' : null;
        },
        builder: (context, state) {
          final id = _parsePositiveId(state.pathParameters['stepId']);
          if (id == null) {
            return const _RouterErrorScreen(
              message: 'Nieprawidłowy identyfikator kroku.',
            );
          }
          return StepDetailScreen(stepId: id);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: choreoBranchKey,
            routes: [
              GoRoute(
                path: '/choreo',
                builder: (context, state) => const ChoreoCategoryScreen(),
                routes: [
                  // Declared before :category so "edit" is never parsed as a category.
                  GoRoute(
                    path: 'edit/:choreoId',
                    redirect: (context, state) {
                      final id = _parsePositiveId(
                        state.pathParameters['choreoId'],
                      );
                      return id == null ? '/choreo' : null;
                    },
                    builder: (context, state) {
                      final id = _parsePositiveId(
                        state.pathParameters['choreoId'],
                      );
                      if (id == null) {
                        return const _RouterErrorScreen(
                          message: 'Nieprawidłowy identyfikator choreografii.',
                        );
                      }
                      return ChoreoEditorScreen(choreographyId: id);
                    },
                  ),
                  GoRoute(
                    path: ':category',
                    redirect: (context, state) {
                      final category = DanceCategory.tryParse(
                        state.pathParameters['category'],
                      );
                      return category == null ? '/choreo' : null;
                    },
                    builder: (context, state) {
                      final category = DanceCategory.tryParse(
                        state.pathParameters['category'],
                      );
                      if (category == null) {
                        return const _RouterErrorScreen(
                          message: 'Nie znaleziono wybranej kategorii tańca.',
                        );
                      }
                      return ChoreoStyleListScreen(category: category);
                    },
                    routes: [
                      GoRoute(
                        path: ':style',
                        redirect: (context, state) {
                          final category = DanceCategory.tryParse(
                            state.pathParameters['category'],
                          );
                          final style = DanceStyle.tryParse(
                            state.pathParameters['style'],
                          );
                          if (category == null) return '/choreo';
                          if (style == null ||
                              style.danceCategory != category) {
                            return '/choreo/${category.name}';
                          }
                          return null;
                        },
                        builder: (context, state) {
                          final style = DanceStyle.tryParse(
                            state.pathParameters['style'],
                          );
                          if (style == null) {
                            return const _RouterErrorScreen(
                              message: 'Nie znaleziono wybranego tańca.',
                            );
                          }
                          return ChoreoListScreen(danceStyle: style);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: stepsBranchKey,
            routes: [
              GoRoute(
                path: '/steps',
                builder: (context, state) => const StepsCategoryScreen(),
                routes: [
                  GoRoute(
                    path: ':category',
                    redirect: (context, state) {
                      final raw = state.pathParameters['category'];
                      if (raw == 'detail') return '/steps';
                      final category = DanceCategory.tryParse(raw);
                      return category == null ? '/steps' : null;
                    },
                    builder: (context, state) {
                      final category = DanceCategory.tryParse(
                        state.pathParameters['category'],
                      );
                      if (category == null) {
                        return const _RouterErrorScreen(
                          message: 'Nie znaleziono wybranej kategorii tańca.',
                        );
                      }
                      return StepsStyleListScreen(category: category);
                    },
                    routes: [
                      GoRoute(
                        path: ':style',
                        redirect: (context, state) {
                          final category = DanceCategory.tryParse(
                            state.pathParameters['category'],
                          );
                          final style = DanceStyle.tryParse(
                            state.pathParameters['style'],
                          );
                          if (category == null) return '/steps';
                          if (style == null ||
                              style.danceCategory != category) {
                            return '/steps/${category.name}';
                          }
                          return null;
                        },
                        builder: (context, state) {
                          final style = DanceStyle.tryParse(
                            state.pathParameters['style'],
                          );
                          if (style == null) {
                            return const _RouterErrorScreen(
                              message: 'Nie znaleziono wybranego tańca.',
                            );
                          }
                          return StepsCatalogScreen(danceStyle: style);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: kttBranchKey,
            routes: [
              GoRoute(
                path: '/ktt',
                builder: (context, state) => const KttScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

int? _parsePositiveId(String? raw) {
  if (raw == null) return null;
  final parsed = int.tryParse(raw);
  if (parsed == null || parsed <= 0) return null;
  return parsed;
}

class _RouterErrorScreen extends StatelessWidget {
  const _RouterErrorScreen({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Błąd nawigacji')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 52, color: colorScheme.error),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.go('/choreo'),
                icon: const Icon(Icons.home_outlined),
                label: const Text('Wróć do Choreo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
