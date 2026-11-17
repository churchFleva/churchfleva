import 'package:rxdart/rxdart.dart';

import 'auth_manager.dart';

class AuthUser {
  AuthUser({required this.loggedIn, this.uid});

  bool loggedIn;
  String? uid;
}

/// The current authenticated user, as a stream.
BehaviorSubject<AuthUser> authUserSubject =
    BehaviorSubject.seeded(AuthUser(loggedIn: false));

Stream<AuthUser> authUserStream() =>
    authUserSubject.asBroadcastStream().map((user) => currentUser = user);
