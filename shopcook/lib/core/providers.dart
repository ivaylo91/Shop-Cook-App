import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/local/database.dart';
import '../data/remote/recipe_import_api.dart';
import '../data/remote/recipe_search_api.dart';
import '../data/remote/shared_list_remote.dart';
import '../data/remote/weekly_menu_remote.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/recipe_repository.dart';
import '../data/repositories/shopping_list_repository.dart';
import '../data/sync/list_sync.dart';
import 'settings.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(Supabase.instance.client);
});

/// Re-emits whenever Supabase reports a sign-in, sign-out or token refresh.
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// The account used for features that require a Supabase session.
final accountUserIdProvider = Provider<String?>((ref) {
  // Watched only to rebuild when auth changes; the id itself is read from the
  // client, which is the authority and is already restored at startup.
  ref.watch(authStateProvider);
  return ref.watch(authRepositoryProvider).currentUser?.id;
});

/// The storage owner for this session, including the phone-only workspace.
final currentUserIdProvider = Provider<String?>((ref) {
  final account = ref.watch(accountUserIdProvider);
  final local = ref.watch(deviceOnlyProvider);
  return account ?? (local ? deviceOnlyUserId : null);
});

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final shoppingListRepositoryProvider = Provider<ShoppingListRepository>((ref) {
  return ShoppingListRepository(ref.watch(databaseProvider));
});

final recipeSearchApiProvider = Provider<RecipeSearchApi>((ref) {
  return RecipeSearchApi(Supabase.instance.client);
});

final recipeImportApiProvider = Provider<RecipeImportApi>((ref) {
  return RecipeImportApi(
    Supabase.instance.client,
    // The language chosen in settings, else the phone's.
    language: () =>
        (ref.read(localeProvider) ?? PlatformDispatcher.instance.locale)
            .languageCode,
  );
});

final recipeRepositoryProvider = Provider<RecipeRepository>((ref) {
  return RecipeRepository(
    ref.watch(databaseProvider),
    ref.watch(recipeSearchApiProvider),
    importApi: ref.watch(recipeImportApiProvider),
  );
});

/// Where an account's weekly menu is kept on the server. Null keeps the
/// menu on this phone only, as tests without Supabase do.
final weeklyMenuRemoteProvider = Provider<WeeklyMenuRemote?>((ref) {
  return SupabaseWeeklyMenuRemote(Supabase.instance.client);
});

final listSyncProvider = Provider<ListSync>((ref) {
  return ListSync(
    ref.watch(databaseProvider),
    SupabaseSharedListRemote(Supabase.instance.client),
  );
});

/// Which lists are shared, and whether this user shared each one.
final sharedListsProvider = StreamProvider<Map<String, bool>>((ref) {
  return ref
      .watch(databaseProvider)
      .watchSharedLists()
      .map((marks) => {for (final m in marks) m.listId: m.isOwner});
});

/// Member names of a shared list, by account id.
final memberNamesProvider = StreamProvider.family<Map<String, String>, String>((
  ref,
  listId,
) {
  return ref.watch(databaseProvider).watchMemberNames(listId);
});
