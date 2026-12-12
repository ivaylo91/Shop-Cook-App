import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopcook/core/providers.dart';
import 'package:shopcook/core/settings.dart';
import 'package:shopcook/core/theme.dart';
import 'package:shopcook/features/plan/menu_catalog.dart';
import 'package:shopcook/features/plan/menu_shopping_screen.dart';
import 'package:shopcook/features/plan/weekly_menu.dart';
import 'package:shopcook/features/plan/weekly_menu_screen.dart';
import 'package:shopcook/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final fonts = FontLoader('Onest');
    for (final weight in [400, 500, 600, 700]) {
      fonts.addFont(rootBundle.load('assets/fonts/Onest-$weight.ttf'));
    }
    await fonts.load();
  });

  testWidgets(
    'builds a week and persists a grocery check from the shopping tab',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          currentUserIdProvider.overrideWithValue('weekly-menu-test'),
          weeklyMenuRemoteProvider.overrideWithValue(null),
        ],
      );
      addTearDown(container.dispose);
      final router = GoRouter(
        initialLocation: '/plan',
        routes: [
          GoRoute(path: '/plan', builder: (_, _) => const WeeklyMenuScreen()),
          GoRoute(
            path: '/weekly-shopping',
            builder: (_, _) => const MenuShoppingScreen(),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: buildAppTheme(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Start planning'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start planning'));
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 6'), findsOneWidget);

      Future<void> next() async {
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }

      await next();
      await tester.tap(find.text('Bulgarian'));
      await next();
      await tester.tap(find.text('Eggs'));
      await next();
      await next();
      await tester.tap(find.text('Lidl'));
      await next();
      expect(find.text('Step 6 of 6'), findsOneWidget);
      await tester.tap(find.text('Build my week'));
      await tester.pump();
      expect(find.text('Building your week'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Your week'), findsOneWidget);

      final menu = container.read(weeklyMenuProvider)!;
      expect(menu.meals, hasLength(21));
      expect(
        menu.groceries.map((item) => item.product),
        isNot(contains(MenuProduct.egg)),
      );
      await tester.tap(find.byTooltip('Shopping list'));
      await tester.pumpAndSettle();
      final firstGrocery = menu.groceries
          .map((item) => item.product)
          .firstWhere(
            (product) =>
                find.text(product.en).hitTestable().evaluate().isNotEmpty,
          );
      await tester.tap(find.text(firstGrocery.en));
      await tester.pumpAndSettle();
      expect(
        container.read(weeklyMenuProvider)!.checked,
        contains(firstGrocery),
      );
      expect(
        preferences.getString(weeklyMenuStorageKey('weekly-menu-test')),
        contains(firstGrocery.name),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
