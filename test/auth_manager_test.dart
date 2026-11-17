import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:church_f_leva/auth/auth_manager.dart';
import 'package:church_f_leva/auth/auth_user.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('starts signed out with nothing stored', () async {
    await AuthManager().initialize();
    expect(authUserSubject.value.loggedIn, isFalse);
  });

  test('a sign in survives a restart', () async {
    final manager = AuthManager();
    await manager.initialize();
    await manager.signIn(
      authenticationToken: 'token',
      refreshToken: 'refresh',
      tokenExpiration: DateTime.now().add(const Duration(hours: 1)),
      authUid: 'user-1',
    );

    final restarted = AuthManager();
    await restarted.initialize();
    expect(authUserSubject.value.loggedIn, isTrue);
    expect(authUserSubject.value.uid, 'user-1');
    expect(restarted.refreshToken, 'refresh');
  });

  test('an expired session is not restored', () async {
    final manager = AuthManager();
    await manager.initialize();
    await manager.signIn(
      authenticationToken: 'token',
      tokenExpiration: DateTime.now().subtract(const Duration(minutes: 1)),
      authUid: 'user-1',
    );

    await AuthManager().initialize();
    expect(authUserSubject.value.loggedIn, isFalse);
  });

  test('a sign out survives a restart', () async {
    final manager = AuthManager();
    await manager.initialize();
    await manager.signIn(authenticationToken: 'token', authUid: 'user-1');
    await manager.signOut();
    expect(authUserSubject.value.loggedIn, isFalse);

    final restarted = AuthManager();
    await restarted.initialize();
    expect(authUserSubject.value.loggedIn, isFalse);
    expect(restarted.authenticationToken, isNull);
  });
}
