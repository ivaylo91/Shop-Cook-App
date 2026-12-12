import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/shopping/product_category.dart';
import 'providers.dart';

/// Overridden in `main()` with an instance loaded before the first frame, so
/// the app opens in the theme the user chose instead of rendering the default
/// and then snapping to it.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  );
});

const introSeenKey = 'introSeen';
const deviceOnlyUserId = 'shopcook-device-only';

final deviceOnlyProvider = NotifierProvider<DeviceOnlyController, bool>(
  DeviceOnlyController.new,
);

class DeviceOnlyController extends Notifier<bool> {
  static const _key = 'deviceOnly';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  Future<void> set(bool enabled) async {
    await ref.read(sharedPreferencesProvider).setBool(_key, enabled);
    state = enabled;
  }
}

const _themeModeKey = 'themeMode';

/// The chosen theme mode, read synchronously at startup and written back on
/// every change.
///
/// [ThemeMode.system] is the default rather than light: following the phone
/// is what a user who has set their phone to dark expects.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final stored = ref
        .watch(sharedPreferencesProvider)
        .getString(_themeModeKey);

    return ThemeMode.values.firstWhere(
      (mode) => mode.name == stored,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> set(ThemeMode mode) async {
    if (mode == state) return;
    state = mode;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_themeModeKey, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

const _localeKey = 'locale';

/// The app's default language, ignoring the phone's.
///
/// English rather than the phone's language: the store listing, the
/// screenshots and the app's own wording are written in English first, and
/// a reader who wants Bulgarian picks it — or "Follow the phone" — in
/// Settings.
const defaultLocale = Locale('en');

/// The chosen language: [defaultLocale] until someone chooses, or null to
/// follow the phone.
class LocaleController extends Notifier<Locale?> {
  /// Stored when the reader picks "Follow the phone", which is a real
  /// choice and not the same as never having chosen.
  static const _system = 'system';

  @override
  Locale? build() {
    final stored = ref.watch(sharedPreferencesProvider).getString(_localeKey);
    if (stored == _system) return null;
    if (stored == null || stored.isEmpty) return defaultLocale;
    return Locale(stored);
  }

  Future<void> set(Locale? locale) async {
    if (locale == state) return;
    state = locale;

    final preferences = ref.read(sharedPreferencesProvider);
    await preferences.setString(_localeKey, locale?.languageCode ?? _system);
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);

const _aisleOrderKey = 'aisleOrder';

/// The order aisles appear in while shopping.
///
/// Stored as enum names, not indices: a release that adds or reorders
/// [ProductCategory] would otherwise silently shuffle everyone's saved order.
/// Unknown names are dropped and missing ones appended, so a saved order
/// written by an older or newer build still resolves to something sensible
/// rather than losing aisles.
class AisleOrderController extends Notifier<List<ProductCategory>> {
  @override
  List<ProductCategory> build() {
    final stored = ref
        .watch(sharedPreferencesProvider)
        .getStringList(_aisleOrderKey);
    return _resolve(stored);
  }

  static List<ProductCategory> _resolve(List<String>? names) {
    if (names == null || names.isEmpty) return ProductCategory.values;

    final byName = {for (final c in ProductCategory.values) c.name: c};
    final ordered = [
      for (final name in names)
        if (byName[name] != null) byName[name]!,
    ];
    // Anything the saved order does not mention still has to appear.
    for (final category in ProductCategory.values) {
      if (!ordered.contains(category)) ordered.add(category);
    }
    return ordered;
  }

  Future<void> set(List<ProductCategory> order) async {
    state = _resolve([for (final c in order) c.name]);
    await ref.read(sharedPreferencesProvider).setStringList(_aisleOrderKey, [
      for (final c in state) c.name,
    ]);
  }

  Future<void> reset() async {
    state = ProductCategory.values;
    await ref.read(sharedPreferencesProvider).remove(_aisleOrderKey);
  }

  /// Moves one aisle.
  ///
  /// Takes `onReorderItem` semantics: [newIndex] is already the destination
  /// after the item has been lifted out, so there is no off-by-one to correct
  /// here. The deprecated `onReorder` needed that correction; doing it in both
  /// places would move the item one slot too far.
  Future<void> reorder(int oldIndex, int newIndex) {
    final next = [...state];
    next.insert(newIndex, next.removeAt(oldIndex));
    return set(next);
  }
}

final aisleOrderProvider =
    NotifierProvider<AisleOrderController, List<ProductCategory>>(
      AisleOrderController.new,
    );

/// The name this user shows under in shared lists ("by Anna"), or empty.
///
/// Kept per account, so two people signed in on one phone at different
/// times each keep their own. Never the email address: the people a list is
/// shared with are not meant to learn it.
class DisplayNameController extends Notifier<String> {
  String get _key => 'displayName.${ref.read(currentUserIdProvider)}';

  @override
  String build() {
    final owner = ref.watch(currentUserIdProvider);
    final stored = ref.watch(sharedPreferencesProvider).getString(_key);
    if (stored != null) return stored;
    if (owner == null || owner == deviceOnlyUserId) return '';
    final name = ref
        .watch(authRepositoryProvider)
        .currentUser
        ?.userMetadata?['display_name'];
    return name is String ? name.trim() : '';
  }

  Future<void> set(String name) async {
    final trimmed = name.trim();
    final capped = trimmed.length > 40 ? trimmed.substring(0, 40) : trimmed;
    if (capped == state) return;
    state = capped;
    await ref.read(sharedPreferencesProvider).setString(_key, capped);
  }
}

final displayNameProvider = NotifierProvider<DisplayNameController, String>(
  DisplayNameController.new,
);
