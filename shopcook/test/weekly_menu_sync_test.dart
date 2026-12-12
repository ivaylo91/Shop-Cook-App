import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopcook/core/providers.dart';
import 'package:shopcook/core/settings.dart';
import 'package:shopcook/data/remote/weekly_menu_remote.dart';
import 'package:shopcook/features/plan/menu_catalog.dart';
import 'package:shopcook/features/plan/weekly_menu.dart';

/// One account's row of `weekly_menus`, kept in memory.
class FakeWeeklyMenuRemote implements WeeklyMenuRemote {
  Map<String, dynamic>? menu;
  int _version = 0;
  bool offline = false;
  int pushes = 0;

  @override
  Future<({Map<String, dynamic> menu, String version})?> fetch(
    String userId,
  ) async {
    if (offline) throw Exception('offline');
    final stored = menu;
    return stored == null ? null : (menu: stored, version: 'v$_version');
  }

  @override
  Future<String> push(String userId, Map<String, dynamic> menu) async {
    if (offline) throw Exception('offline');
    pushes++;
    this.menu = jsonDecode(jsonEncode(menu)) as Map<String, dynamic>;
    return 'v${++_version}';
  }
}

const _owner = 'sync-test-user';

WeeklyMenu _menu(int seed) => buildWeeklyMenu(
  const MenuChoices(
    budget: 6000,
    appliances: {MenuAppliance.hob},
    stores: {MenuStore.lidl},
  ),
  DateTime(2026, 12, 14),
  seed: seed,
).menu!;

Future<ProviderContainer> _phone(
  FakeWeeklyMenuRemote remote, {
  String owner = _owner,
}) async {
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        await SharedPreferences.getInstance(),
      ),
      currentUserIdProvider.overrideWithValue(owner),
      weeklyMenuRemoteProvider.overrideWithValue(remote),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a saved menu reaches the server and a new phone', () async {
    final remote = FakeWeeklyMenuRemote();
    final first = await _phone(remote);
    first.read(weeklyMenuProvider);
    await first.read(weeklyMenuProvider.notifier).save(_menu(1));
    await pumpEventQueue();
    expect(remote.menu, _menu(1).toJson());

    // A reinstall: the phone starts empty and takes the server's copy.
    SharedPreferences.setMockInitialValues({});
    final second = await _phone(remote);
    expect(second.read(weeklyMenuProvider), isNull);
    await pumpEventQueue();
    expect(second.read(weeklyMenuProvider)?.toJson(), _menu(1).toJson());
  });

  test('a change made offline is sent later and wins', () async {
    final remote = FakeWeeklyMenuRemote()..menu = _menu(1).toJson();
    final phone = await _phone(remote);
    remote.offline = true;
    phone.read(weeklyMenuProvider);
    await phone.read(weeklyMenuProvider.notifier).save(_menu(2));
    await pumpEventQueue();
    expect(remote.menu, _menu(1).toJson());

    remote.offline = false;
    final later = await _phone(remote);
    later.read(weeklyMenuProvider);
    await pumpEventQueue();
    expect(remote.menu, _menu(2).toJson());
    expect(later.read(weeklyMenuProvider)?.toJson(), _menu(2).toJson());
  });

  test('a newer server menu replaces the phone copy', () async {
    final remote = FakeWeeklyMenuRemote();
    final phone = await _phone(remote);
    phone.read(weeklyMenuProvider);
    await phone.read(weeklyMenuProvider.notifier).save(_menu(1));
    await pumpEventQueue();

    // Another phone saves a different week.
    await remote.push(_owner, _menu(3).toJson());
    final reopened = await _phone(remote);
    reopened.read(weeklyMenuProvider);
    await pumpEventQueue();
    expect(reopened.read(weeklyMenuProvider)?.toJson(), _menu(3).toJson());
  });

  test('the phone-only workspace never talks to the server', () async {
    final remote = FakeWeeklyMenuRemote();
    final phone = await _phone(remote, owner: deviceOnlyUserId);
    phone.read(weeklyMenuProvider);
    await phone.read(weeklyMenuProvider.notifier).save(_menu(1));
    await pumpEventQueue();
    expect(remote.pushes, 0);
    expect(remote.menu, isNull);
  });
}
