import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthChangeEvent, AuthState;

import 'core/design.dart';
import 'core/localization.dart';
import 'core/providers.dart';
import 'core/settings.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';
import 'data/local/database.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/reset_password_screen.dart';
import 'features/onboarding/intro.dart';
import 'features/cooking/cooking_mode_screen.dart';
import 'features/meals/meal_detail_screen.dart';
import 'features/pantry/pantry_screen.dart';
import 'features/spending/spending_screen.dart';
import 'features/plan/plan_screen.dart';
import 'features/plan/menu_shopping_screen.dart';
import 'features/plan/weekly_menu_screen.dart';
import 'features/recipes/library_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/shell/app_shell.dart';
import 'features/recipes/ingredient_recipes_screen.dart';
import 'features/recipes/recipe_search_screen.dart';
import 'features/recipes/recipe_view_screen.dart';
import 'features/shopping/shopping_mode_screen.dart';
import 'features/shopping_lists/list_detail_screen.dart';
import 'features/shopping_lists/lists_screen.dart';

const _authRoutes = {'/intro', '/login', '/register', '/reset-password'};

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  final refresh = GoRouterRefreshStream(auth.authStateChanges);
  ref.onDispose(refresh.dispose);
  ref.listen(deviceOnlyProvider, (_, _) => refresh.sessionChanged());

  return GoRouter(
    initialLocation: '/lists',
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final signedIn = auth.currentSession != null;
      final canUseApp = signedIn || ref.read(deviceOnlyProvider);
      final headingToAuth = _authRoutes.contains(path);
      if (signedIn && refresh.recoveringPassword) {
        return path == '/reset-password' ? null : '/reset-password';
      }
      if (!canUseApp) {
        if (headingToAuth && path != '/reset-password') return null;
        final seenIntro =
            ref.read(sharedPreferencesProvider).getBool(introSeenKey) ?? false;
        return seenIntro ? '/login' : '/intro';
      }
      if (headingToAuth || state.uri.scheme == 'shopcook') return '/lists';
      return null;
    },
    routes: [
      GoRoute(
        path: '/intro',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) =>
            ResetPasswordScreen(onSaved: refresh.passwordSaved),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      // The tabs. Each branch keeps its own navigator, so switching
      // tabs does not throw away where you were.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/lists',
                builder: (context, state) => const ListsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/plan',
                builder: (context, state) => const WeeklyMenuScreen(),
                routes: [
                  GoRoute(
                    path: 'overview',
                    builder: (context, state) => const WeeklyOverviewScreen(),
                  ),
                  GoRoute(
                    path: 'manual',
                    builder: (context, state) => const PlanScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/recipes',
                builder: (context, state) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/weekly-shopping',
                builder: (context, state) => const MenuShoppingScreen(),
                routes: [
                  GoRoute(
                    path: 'offers',
                    builder: (context, state) => const MenuOffersScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/list/:listId',
        builder: (context, state) =>
            ListDetailScreen(list: state.extra as ShoppingList),
      ),
      GoRoute(
        path: '/list/:listId/shop',
        builder: (context, state) =>
            ShoppingModeScreen(list: state.extra as ShoppingList),
      ),
      GoRoute(
        path: '/list/:listId/meal/:mealId',
        builder: (context, state) => MealDetailScreen(
          listId: state.pathParameters['listId']!,
          meal: state.extra as Meal,
        ),
      ),
      GoRoute(
        path: '/list/:listId/meal/:mealId/search',
        builder: (context, state) =>
            RecipeSearchScreen(meal: state.extra as Meal),
      ),
      GoRoute(
        path: '/ingredient-recipes',
        builder: (context, state) {
          final args =
              state.extra as ({String name, String? mealId, String? mealName});
          return IngredientRecipesScreen(
            name: args.name,
            mealId: args.mealId,
            mealName: args.mealName,
          );
        },
      ),
      GoRoute(
        path: '/cook',
        builder: (context, state) =>
            CookingModeScreen(recipe: state.extra as Recipe),
      ),
      GoRoute(
        path: '/spending',
        builder: (context, state) => const SpendingScreen(),
      ),
      GoRoute(
        path: '/pantry',
        builder: (context, state) => const PantryScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/recipe',
        builder: (context, state) =>
            RecipeViewScreen(recipe: state.extra as Recipe),
      ),
    ],
  );
});

/// Bridges a stream to the Listenable go_router wants, so navigation
/// re-evaluates the moment auth state changes.
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<AuthState> _subscription;
  bool recoveringPassword = false;

  GoRouterRefreshStream(Stream<AuthState> stream) {
    _subscription = stream.listen((state) {
      if (state.event == AuthChangeEvent.passwordRecovery) {
        recoveringPassword = true;
      }
      if (state.event == AuthChangeEvent.signedOut) recoveringPassword = false;
      notifyListeners();
    }, onError: (Object _) => notifyListeners());
  }

  void sessionChanged() => notifyListeners();

  void passwordSaved() {
    recoveringPassword = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class ShopCookApp extends ConsumerWidget {
  const ShopCookApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.l10n.appTitle,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      // Null follows the phone; Flutter then picks the closest supported
      // locale and falls back to the template (English) if there is none.
      locale: ref.watch(localeProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: supportedAppLocales,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) =>
          _PhoneWidth(router: ref.watch(routerProvider), child: child!),
    );
  }
}

/// Keeps the app to a phone's width on a tablet.
///
/// Every screen here is a single column — a list, a meal, a recipe's steps —
/// and a column stretched across 1600 pixels reads badly: one shopping item
/// alone on a line the width of the screen. Centred at phone width it looks
/// deliberate instead, and the layout is the one the app is designed for.
/// Applied around the router rather than per screen, so dialogs and sheets
/// sit inside the same column.
///
/// The one exception is the Lists tab, which on a wide screen shows the lists
/// and the open list side by side (see [twoPaneMinWidth]) and so gets the
/// width for two columns. The router is listened to so the cap follows the
/// page being shown.
class _PhoneWidth extends StatelessWidget {
  static const _maxWidth = 620.0;
  static const _twoPaneMaxWidth = 1240.0;

  final GoRouter router;
  final Widget child;

  const _PhoneWidth({required this.router, required this.child});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width <= _maxWidth) return child;

    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final path = router.routerDelegate.currentConfiguration.uri.path;
        final twoPane = path == '/lists' && width >= twoPaneMinWidth;

        return ColoredBox(
          // The ground around the column, which no Scaffold reaches.
          color: context.palette.sunken,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: twoPane ? _twoPaneMaxWidth : _maxWidth,
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
