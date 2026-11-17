import 'auth_manager.dart';

export 'auth_manager.dart';
export 'auth_user.dart';

final _authManager = AuthManager();
AuthManager get authManager => _authManager;

String get currentUserUid => currentUser?.uid ?? '';
String? get currentAuthenticationToken => authManager.authenticationToken;
String? get currentAuthRefreshToken => authManager.refreshToken;
DateTime? get currentAuthTokenExpiration => authManager.tokenExpiration;
