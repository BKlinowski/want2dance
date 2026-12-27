import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/core/providers.dart';
import 'package:want2dance/core/router/app_router.dart';
import 'package:want2dance/features/ktt/state/ktt_providers.dart';
import 'package:want2dance/main.dart';

Future<AppDatabase> _pumpApp(WidgetTester tester) async {
  final db = AppDatabase(NativeDatabase.memory());

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        kttCurrentYearMonthProvider.overrideWithValue('2026-12'),
        appRouterProvider.overrideWith((ref) {
          final router = createAppRouter(
            navigatorKey: GlobalKey<NavigatorState>(debugLabel: 'testRoot'),
          );
          ref.onDispose(router.dispose);
          return router;
        }),
      ],
      child: const Want2DanceApp(),
    ),
  );
  await tester.pumpAndSettle();

  return db;
}

Future<void> _disposeApp(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(Duration.zero);
  await db.close();
}

void main() {
  testWidgets('renders bottom navigation with Choreo, Kroki, and KTT tabs', (
    tester,
  ) async {
    final db = await _pumpApp(tester);
    try {
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(3));
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Choreo'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Kroki'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('KTT'),
        ),
        findsOneWidget,
      );
      expect(find.text('Standard'), findsOneWidget);
      expect(find.text('Łacina'), findsOneWidget);
    } finally {
      await _disposeApp(tester, db);
    }
  });

  testWidgets('Choreo -> Łacina shows Latin dances (routing regression)', (
    tester,
  ) async {
    final db = await _pumpApp(tester);
    try {
      await tester.tap(find.text('Łacina'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Łacina')),
        findsOneWidget,
      );

      final listScrollable = find.byType(Scrollable).first;
      for (final style in DanceCategory.la.styles) {
        final styleFinder = find.text(style.displayName);
        await tester.scrollUntilVisible(
          styleFinder,
          200,
          scrollable: listScrollable,
        );
        expect(styleFinder, findsOneWidget);
      }

      expect(find.text(DanceStyle.waltzv.displayName), findsNothing);
      expect(find.text(DanceStyle.tango.displayName), findsNothing);
    } finally {
      await _disposeApp(tester, db);
    }
  });

  testWidgets('Kroki catalog filters by category and searches globally', (
    tester,
  ) async {
    final db = await _pumpApp(tester);
    try {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Kroki'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Katalog kroków'),
        ),
        findsOneWidget,
      );
      expect(find.byType(SegmentedButton<DanceCategory?>), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(SegmentedButton<DanceCategory?>),
          matching: find.text('Standard'),
        ),
      );
      await tester.pumpAndSettle();

      final listScrollable = find.byType(Scrollable).first;
      for (final style in DanceCategory.st.styles) {
        final styleFinder = find.text(style.displayName);
        await tester.scrollUntilVisible(
          styleFinder,
          200,
          scrollable: listScrollable,
        );
        expect(styleFinder, findsOneWidget);
      }

      expect(find.text(DanceStyle.samba.displayName), findsNothing);
      expect(find.text(DanceStyle.chaCha.displayName), findsNothing);

      // Switch back to all categories and verify global live search.
      await tester.tap(
        find.descendant(
          of: find.byType(SegmentedButton<DanceCategory?>),
          matching: find.text('Wszystkie'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Alemana');
      await tester.pumpAndSettle();

      expect(find.text('Alemana'), findsWidgets);
    } finally {
      await _disposeApp(tester, db);
    }
  });

  testWidgets(
    'KTT updates payable amount on check-in and locks edits when marked paid',
    (tester) async {
      final db = await _pumpApp(tester);
      try {
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('KTT'),
          ),
        );
        // Allow post-frame ensureMonth('2026-12') and Drift stream emission.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();

        expect(find.text('Grudzień 2026'), findsWidgets);

        final summaryBar = find
            .ancestor(of: find.text('Do zapłaty:'), matching: find.byType(Row))
            .first;
        expect(
          find.descendant(of: summaryBar, matching: find.text('200 zł')),
          findsOneWidget,
        );

        final decrementButton = find.byWidgetPredicate(
          (w) => w is IconButton && w.tooltip == 'Usuń wejście',
        );
        final incrementButton = find.byWidgetPredicate(
          (w) => w is IconButton && w.tooltip == 'Dodaj wejście',
        );
        expect(tester.widget<IconButton>(decrementButton).onPressed, isNull);
        expect(tester.widget<IconButton>(incrementButton).onPressed, isNotNull);

        await tester.tap(incrementButton);
        await tester.pumpAndSettle();

        expect(
          find.descendant(of: summaryBar, matching: find.text('190 zł')),
          findsOneWidget,
        );
        expect(find.text('Rabat: -10 zł'), findsOneWidget);
        expect(tester.widget<IconButton>(decrementButton).onPressed, isNotNull);

        final markPaidButton = find.text('Oznacz jako opłacone');
        await tester.scrollUntilVisible(
          markPaidButton,
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(markPaidButton);
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: summaryBar,
            matching: find.text('0 zł (Opłacone)'),
          ),
          findsOneWidget,
        );

        await tester.scrollUntilVisible(
          find.text('Miesiąc opłacony — edycja zablokowana'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.text('Miesiąc opłacony — edycja zablokowana'),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          incrementButton,
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.widget<IconButton>(incrementButton).onPressed, isNull);
        expect(tester.widget<IconButton>(decrementButton).onPressed, isNull);
      } finally {
        await _disposeApp(tester, db);
      }
    },
  );
}
