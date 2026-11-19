import 'package:flutter/material.dart';

import '/shared/app_image.dart';

// pubspec.yaml additions:
//   flutter_animate: ^4.5.0
//   google_sign_in: ^7.2.0
//   cached_network_image: ^3.3.1
//   supabase_flutter: ^2.12.4

import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum _AuthScreen {
  language,
  login,
  register,
  otpVerify,
  forgotIdentifier,
  forgotOtp,
  newPassword,
}

enum _OtpContext { signup, reset }

const _primaryDark = Color(0xFF062E3A);
const _primary = Color(0xFF094859);
const _primaryMid = Color(0xFF0D5A70);
const _primaryLight = Color(0xFF1A7A96);
const _primarySoft = Color(0xFFEDF7FA);
const _accent = Color(0xFF0A841F);
const _accentSoft = Color(0xFFEDFAEF);
const _surface = Color(0xFFFFFFFF);
const _bg = Color(0xFFF6FAFB);
const _border = Color(0xFFE2E8F0);
const _muted = Color(0xFF64748B);
const _text = Color(0xFF0F172A);
const _danger = Color(0xFFDC2626);
const _dangerSoft = Color(0xFFFEE2E2);
const _darkBg = Color(0xFF0F1419);
const _darkSurface = Color(0xFF1A2632);
const _darkBorder = Color(0xFF334155);
const _darkInput = Color(0xFF0F1419);

bool _isEmail(String value) =>
    RegExp(r'^[\w.+\-]+@[\w\-]+\.[a-zA-Z]{2,}$').hasMatch(value.trim());

bool _isPhone(String value) {
  final trimmed = value.trim();
  return RegExp(r'^(\+?255\d{9}|0\d{9}|\d{9})$').hasMatch(trimmed);
}

String _normalizeIdentifier(String value) {
  if (!_isPhone(value)) return value.trim();
  final digits = value.trim().replaceAll(RegExp(r'[^\d]'), '');
  if (digits.startsWith('255') && digits.length == 12) return '+$digits';
  if (digits.startsWith('0') && digits.length == 10) {
    return '+255${digits.substring(1)}';
  }
  if (digits.length == 9) return '+255$digits';
  return '+$digits';
}

String _cleanName(String value) {
  final words = value
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.trim().isNotEmpty)
      .map((part) {
    final lower = part.toLowerCase();
    return lower.isEmpty ? lower : lower[0].toUpperCase() + lower.substring(1);
  }).toList();
  return words.join(' ');
}

String _buildOfficialName(String first, String middle, String surname) {
  return [
    _cleanName(first),
    if (_cleanName(middle).isNotEmpty) _cleanName(middle),
    _cleanName(surname),
  ].where((part) => part.isNotEmpty).join(' ');
}

String _slugUsername(String value) {
  final slug = value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  return slug.isEmpty ? 'user' : slug;
}

String _friendlyError(dynamic error, _L l) {
  final raw = error.toString().toLowerCase();
  if (raw.contains('invalid login') ||
      raw.contains('invalid credentials') ||
      raw.contains('email not confirmed') ||
      raw.contains('invalid password')) {
    return l.errInvalidCredentials;
  }
  if (raw.contains('already registered') ||
      raw.contains('already exists') ||
      raw.contains('user already')) {
    return l.errUserAlreadyExists;
  }
  if (raw.contains('rate limit') ||
      raw.contains('too many') ||
      raw.contains('429')) {
    return l.errTooManyRequests;
  }
  if (raw.contains('network') ||
      raw.contains('socket') ||
      raw.contains('connection') ||
      raw.contains('timeout')) {
    return l.errNetwork;
  }
  if (raw.contains('otp') ||
      raw.contains('token') ||
      raw.contains('expired') ||
      raw.contains('invalid otp')) {
    return l.errOtpInvalid;
  }
  if (raw.contains('weak password') || raw.contains('password should')) {
    return l.errPasswordWeak;
  }
  return l.errGeneric;
}

class _L {
  const _L(this.lang);
  final String lang;

  bool get isEn => lang != 'sw';
  String t(String en, String sw) => isEn ? en : sw;

  String get appName => 'ChurchFleva';
  String get languageTitle => t('Choose language', 'Chagua lugha');
  String get languageSubtitle => t(
      'Continue in the language you prefer.', 'Endelea kwa lugha unayopenda.');
  String get continueText => t('Continue', 'Endelea');
  String get loginTitle => t('Welcome back', 'Karibu tena');
  String get loginSubtitle =>
      t('Sign in to your ChurchFleva account.', 'Ingia kwenye akaunti yako.');
  String get registerTitle => t('Create account', 'Fungua akaunti');
  String get registerSubtitle => t(
        'Add your official identity, then verify your phone or email.',
        'Weka utambulisho wako rasmi, kisha thibitisha simu au barua pepe.',
      );
  String get firstName => t('First official name', 'Jina rasmi la kwanza');
  String get middleName =>
      t('Middle name (optional)', 'Jina la kati (si lazima)');
  String get surname => t('Surname', 'Jina la ukoo');
  String get preferredUsername =>
      t('Preferred username', 'Jina la mtumiaji unalopenda');
  String get identifierHint => t('Phone or email', 'Simu au barua pepe');
  String get password => t('Password', 'Nenosiri');
  String get confirmPassword => t('Confirm password', 'Thibitisha nenosiri');
  String get displayOfficial => t(
        'Use my official names as my display name',
        'Tumia majina yangu rasmi kama jina la kuonekana',
      );
  String get displayHelp => t(
        'You can change this later in profile settings.',
        'Unaweza kubadilisha baadaye kwenye mipangilio ya wasifu.',
      );
  String get sendCode =>
      t('Send verification code', 'Tuma nambari ya uthibitisho');
  String get signIn => t('Sign in', 'Ingia');
  String get createAccount => t('Create account', 'Fungua akaunti');
  String get continueGoogle => t('Continue with Google', 'Endelea na Google');
  String get continueApple => t('Continue with Apple', 'Endelea na Apple');
  String get registeringChurch =>
      t('Registering your church? ', 'Unasajili kanisa lako? ');
  String get startHere => t('Start here', 'Anza hapa');
  String get orContinueWith => t('or continue with', 'au endelea na');
  String get stepPersonal => t('Personal info', 'Taarifa binafsi');
  String get stepAccount => t('Account', 'Akaunti');
  String stepOf(int step, int total) =>
      t('Step $step of $total', 'Hatua $step kati ya $total');
  String get personalSubtitle => t(
        'Your official names, as your church knows you.',
        'Majina yako rasmi, kama kanisa lako linavyokujua.',
      );
  String get accountSubtitle => t(
        'How you will sign in. We send a code once to verify your phone or email.',
        'Jinsi utakavyoingia. Tutatuma msimbo mara moja kuthibitisha simu au barua pepe.',
      );
  String get next => t('Next', 'Endelea');
  String get testAccount =>
      t('Use a test account', 'Tumia akaunti ya majaribio');
  String get testAccountSub => t(
        'Test builds only. Skips sign-up, nothing is saved.',
        'Kwa majaribio tu. Inaruka usajili, hakuna kinachohifadhiwa.',
      );
  String get browseGuest => t('Browse as guest', 'Tembelea bila akaunti');
  String get guestSub => t('View public content. Sign in anytime.',
      'Ona maudhui ya umma. Ingia wakati wowote.');
  String get noAccount => t("Don't have an account? ", 'Huna akaunti? ');
  String get haveAccount =>
      t('Already have an account? ', 'Una akaunti tayari? ');
  String get forgotPassword => t('Forgot password?', 'Umesahau nenosiri?');
  String get resetTitle => t('Reset password', 'Weka upya nenosiri');
  String get resetSubtitle => t('Enter your phone or email to receive a code.',
      'Weka simu au barua pepe upokee nambari.');
  String get newPasswordTitle => t('New password', 'Nenosiri jipya');
  String get newPasswordSubtitle =>
      t('Choose a stronger password.', 'Chagua nenosiri imara.');
  String get setPassword => t('Set password', 'Weka nenosiri');
  String get otpTitle =>
      t('Enter verification code', 'Weka nambari ya uthibitisho');
  String get otpResetTitle =>
      t('Verify reset code', 'Thibitisha nambari ya kuweka upya');
  String get otpSentTo => t('Sent to', 'Imetumwa kwa');
  String get verify => t('Verify', 'Thibitisha');
  String resendIn(int sec) =>
      t('Resend in ${sec}s', 'Tuma tena baada ya ${sec}s');
  String get resendCode => t('Resend code', 'Tuma tena');
  String get codeSafety => t('Do not share this code with anyone.',
      'Usishirikishe nambari hii na mtu yeyote.');
  String get requiredFirst =>
      t('First name is required.', 'Jina la kwanza linahitajika.');
  String get requiredSurname =>
      t('Surname is required.', 'Jina la ukoo linahitajika.');
  String get requiredUsername => t('Username must be at least 2 characters.',
      'Jina la mtumiaji liwe herufi 2 au zaidi.');
  String get requiredIdentifier =>
      t('Enter phone or email.', 'Weka simu au barua pepe.');
  String get invalidIdentifier =>
      t('Enter a valid phone or email.', 'Weka simu au barua pepe sahihi.');
  String get passwordShort => t('Password must be at least 6 characters.',
      'Nenosiri liwe herufi 6 au zaidi.');
  String get passwordsMismatch =>
      t('Passwords do not match.', 'Nenosiri halifanani.');
  String get errInvalidCredentials =>
      t('Incorrect credentials.', 'Taarifa si sahihi.');
  String get errUserAlreadyExists => t(
      'Account already exists. Sign in instead.',
      'Akaunti ipo tayari. Ingia badala yake.');
  String get errTooManyRequests =>
      t('Too many attempts. Wait a moment.', 'Majaribio mengi. Subiri kidogo.');
  String get errNetwork => t('Network error. Check your connection.',
      'Hitilafu ya mtandao. Angalia muunganisho.');
  String get errOtpInvalid =>
      t('Invalid or expired code.', 'Nambari si sahihi au muda umeisha.');
  String get errPasswordWeak =>
      t('Password is too weak.', 'Nenosiri ni dhaifu.');
  String get errGeneric => t(
      'Something went wrong. Please try again.', 'Kuna hitilafu. Jaribu tena.');
}

class _SupabaseAuth {
  SupabaseClient get _client => Supabase.instance.client;

  Future<void> phoneSignup(String phone, String password) async {
    final response =
        await _client.auth.signUp(phone: phone, password: password);
    if (response.user == null) throw 'Phone signup failed.';
  }

  Future<void> emailSignup(String email, String password) async {
    final response =
        await _client.auth.signUp(email: email, password: password);
    if (response.user == null) throw 'Email signup failed.';
  }

  Future<AuthResponse> phoneSignin(String phone, String password) {
    return _client.auth.signInWithPassword(phone: phone, password: password);
  }

  Future<AuthResponse> emailSignin(String email, String password) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> sendPhoneOtp(String phone) async {
    await _client.auth.signInWithOtp(phone: phone);
  }

  Future<void> sendEmailOtp(String email) async {
    await _client.auth.signInWithOtp(email: email);
  }

  Future<AuthResponse> verifyPhoneOtp(String phone, String token) {
    return _client.auth
        .verifyOTP(type: OtpType.sms, phone: phone, token: token);
  }

  Future<AuthResponse> verifyEmailOtp(String email, String token) {
    return _client.auth
        .verifyOTP(type: OtpType.email, email: email, token: token);
  }

  Future<void> setNewPassword(String newPassword) async {
    final response = await _client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
    if (response.user == null) throw 'Password update failed.';
  }

  Future<AuthResponse> googleIdTokenSignIn(String idToken, String accessToken) {
    return _client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );
  }

  /// Native Apple sign-in (iOS/macOS). [rawNonce] is the unhashed nonce whose
  /// SHA-256 was sent to Apple; Supabase checks the two match.
  Future<AuthResponse> appleIdTokenSignIn(String idToken, String rawNonce) {
    return _client.auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: idToken,
      nonce: rawNonce,
    );
  }

  /// Apple sign-in through the browser (Android and web). The session comes
  /// back through the redirect, and the `fn_on_auth_user_created` trigger
  /// creates the public user row.
  Future<bool> appleOAuthSignIn(String? redirectTo) {
    return _client.auth.signInWithOAuth(
      OAuthProvider.apple,
      redirectTo: redirectTo,
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
  }

  String generateRawNonce() => _client.auth.generateRawNonce();

  Future<bool> phoneUserExists(String phone) async {
    try {
      final response = await _client
          .from('users')
          .select('id')
          .eq('phone', phone)
          .maybeSingle();
      return response != null;
    } catch (_) {
      return false;
    }
  }

  Future<bool> emailUserExists(String email) async {
    try {
      final response = await _client
          .from('users')
          .select('id')
          .eq('email', email)
          .maybeSingle();
      return response != null;
    } catch (_) {
      return false;
    }
  }

  Future<void> upsertPublicUser({
    required String userId,
    required String authProvider,
    required String firstName,
    required String surname,
    required String preferredUsername,
    required bool useOfficialNameAsDisplayName,
    String? middleName,
    String? phone,
    String? email,
    String? googleDisplayName,
  }) async {
    final officialFullName = _buildOfficialName(
      firstName,
      middleName ?? '',
      surname,
    );
    final username = _slugUsername(preferredUsername);
    final displayName =
        useOfficialNameAsDisplayName ? officialFullName : username;

    await _client.from('users').upsert({
      'id': userId,
      'first_name': _cleanName(firstName),
      'middle_name': _cleanName(middleName ?? ''),
      'surname': _cleanName(surname),
      'last_name': _cleanName(surname),
      'official_full_name': officialFullName,
      'preferred_username': username,
      'username': username,
      'display_name': displayName,
      'use_official_name_as_display_name': useOfficialNameAsDisplayName,
      'display_name_source':
          useOfficialNameAsDisplayName ? 'official_name' : 'username',
      'phone': phone,
      'email': email,
      'auth_provider': authProvider,
      'google_display_name': googleDisplayName,
      'role': 'member',
      'church_id': null,
      'church_membership_status': 'not_connected',
      'profile_complete': false,
      'member_since': DateTime.now().toIso8601String().substring(0, 10),
      'updated_at': DateTime.now().toIso8601String(),
    }, onConflict: 'id');
  }

  static Map<String, dynamic> sessionToMap(AuthResponse response) {
    final session = response.session;
    final user = response.user;
    if (session == null || user == null) {
      throw 'Authentication failed. No session returned.';
    }
    return {
      'access_token': session.accessToken,
      'refresh_token': session.refreshToken,
      'expires_at': session.expiresAt,
      'expires_in': session.expiresIn,
      'user_id': user.id,
      'email': user.email,
      'phone': user.phone,
    };
  }
}

class Authentication extends StatefulWidget {
  const Authentication({
    super.key,
    this.width,
    this.height,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    this.logoDarkMode,
    this.logoLightMode,
    this.googleLogo,
    this.iosClientId,
    this.webClientId,
    this.onSigninSuccess,
    this.onSignupSuccess,
    this.onGoogleSignInSuccess,
    this.onAppleSignInSuccess,
    this.onRegisterChurch,
    this.onSignupNames,
    this.onTestAccount,
    this.languageChosen = false,
    this.onGuestContinue,
    this.onEnglish,
    this.onKiswahili,
    this.onDarkMode,
    this.onLightMode,
    this.onClickTermsAndCondition,
  });

  final double? width;
  final double? height;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final String? logoDarkMode;
  final String? logoLightMode;
  final String? googleLogo;
  final String? iosClientId;
  final String? webClientId;
  final Future Function(String accessToken, String refreshToken, int expiresAt,
      int expiresIn, String userId)? onSigninSuccess;
  final Future Function(
    String accessToken,
    String refreshToken,
    int expiresAt,
    int expiresIn,
    String userId,
    String? phone,
    String? email,
    String username,
    String authProvider,
  )? onSignupSuccess;
  final Future Function(
    String? accessToken,
    String? refreshToken,
    String? userId,
    String? email,
    String? displayName,
    int? expiresIn,
    int? expiresAt,
  )? onGoogleSignInSuccess;

  /// Called after a native (iOS/macOS) Apple sign-in. On Android and web the
  /// browser redirect finishes sign-in, and the app picks it up from the auth
  /// state stream instead.
  final Future Function(
    String? accessToken,
    String? refreshToken,
    String? userId,
    String? email,
    String? displayName,
    int? expiresIn,
    int? expiresAt,
  )? onAppleSignInSuccess;

  /// A Senior Pastor (or someone they authorised) starting with an account
  /// to register their church. Called before the Create account screen
  /// opens, so the app can route to church registration after sign-up.
  final Future Function()? onRegisterChurch;

  /// The official names entered on Create account, handed on right before
  /// [onSignupSuccess] so the next step does not ask for them again.
  final Future Function(String firstName, String middleName, String surname)?
      onSignupNames;

  /// Test builds only: continue as a test account without signing up.
  /// The button is hidden when this is null.
  final Future Function()? onTestAccount;

  /// True once the user has picked a language; the language screen is then
  /// skipped (it stays reachable from the globe button on sign-in).
  final bool languageChosen;
  final Future Function()? onGuestContinue;
  final Future Function()? onEnglish;
  final Future Function()? onKiswahili;
  final Future Function()? onDarkMode;
  final Future Function()? onLightMode;
  final Future Function()? onClickTermsAndCondition;

  @override
  State<Authentication> createState() => _AuthenticationState();
}

class _AuthenticationState extends State<Authentication> {
  _SupabaseAuth? _api;
  _AuthScreen _screen = _AuthScreen.language;
  _OtpContext _otpContext = _OtpContext.signup;

  bool _ready = false;
  bool _googleLoading = false;
  bool _appleLoading = false;

  String _langOverride = 'en';
  String get _lang {
    try {
      final locale = Localizations.localeOf(context);
      return locale.languageCode == 'sw' ? 'sw' : _langOverride;
    } catch (_) {
      return _langOverride;
    }
  }

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  String _pendingFirstName = '';
  String _pendingMiddleName = '';
  String _pendingSurname = '';
  String _pendingUsername = '';
  String _pendingIdentifier = '';
  String _pendingPassword = '';
  bool _pendingIsEmail = false;
  bool _pendingUseOfficialName = true;

  ImageProvider? _logo;
  ImageProvider? _googleLogo;
  bool _logoLoading = false;
  bool _googleLogoLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.languageChosen) _screen = _AuthScreen.login;
    _initSupabase();
    _applyUiPreview();
  }

  /// Design preview only: with `--dart-define=UI_PREVIEW=true`, open the
  /// screen named in `?screen=` (e.g. otpVerify) without calling Supabase.
  void _applyUiPreview() {
    if (!const bool.fromEnvironment('UI_PREVIEW')) return;
    final name = Uri.base.queryParameters['screen'];
    final screen = _AuthScreen.values.where((s) => s.name == name).firstOrNull;
    if (screen == null) return;
    _screen = screen;
    _pendingIdentifier = '0712345678';
    _otpContext = screen == _AuthScreen.otpVerify
        ? _OtpContext.signup
        : _OtpContext.reset;
  }

  Future<void> _initSupabase() async {
    try {
      Supabase.instance.client;
    } catch (_) {
      await Supabase.initialize(
        url: widget.supabaseUrl,
        anonKey: widget.supabaseAnonKey,
      );
    }
    if (!mounted) return;
    setState(() {
      _api = _SupabaseAuth();
      _ready = true;
    });
    _preloadImages();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _preloadImages();
  }

  void _preloadImages() {
    final logoUrl = _isDark ? widget.logoDarkMode : widget.logoLightMode;
    if (logoUrl != null && logoUrl.isNotEmpty) {
      _logoLoading = true;
      _logo = appImageProvider(logoUrl);
      _logo!.resolve(const ImageConfiguration()).addListener(
            ImageStreamListener(
              (_, __) {
                if (mounted) setState(() => _logoLoading = false);
              },
              onError: (_, __) {
                if (mounted) setState(() => _logoLoading = false);
              },
            ),
          );
    }
    final googleUrl = widget.googleLogo;
    if (googleUrl != null && googleUrl.isNotEmpty) {
      _googleLogoLoading = true;
      _googleLogo = appImageProvider(googleUrl);
      _googleLogo!.resolve(const ImageConfiguration()).addListener(
            ImageStreamListener(
              (_, __) {
                if (mounted) setState(() => _googleLogoLoading = false);
              },
              onError: (_, __) {
                if (mounted) setState(() => _googleLogoLoading = false);
              },
            ),
          );
    }
  }

  void _go(_AuthScreen screen) {
    setState(() => _screen = screen);
  }

  void _selectLanguage(String lang) {
    _langOverride = lang;
    if (lang == 'sw') {
      widget.onKiswahili?.call();
    } else {
      widget.onEnglish?.call();
    }
    _go(_AuthScreen.login);
  }

  Future<void> _handleSignin(String identifier, String password) async {
    final id = _normalizeIdentifier(identifier);
    final AuthResponse response;
    if (_isEmail(id)) {
      response = await _api!.emailSignin(id, password);
    } else {
      response = await _api!.phoneSignin(id, password);
    }
    final session = _SupabaseAuth.sessionToMap(response);
    await widget.onSigninSuccess?.call(
      session['access_token'] as String,
      session['refresh_token'] as String,
      (session['expires_at'] as int?) ?? 0,
      (session['expires_in'] as int?) ?? 0,
      session['user_id'] as String,
    );
  }

  Future<void> _handleRegisterSendOtp({
    required String firstName,
    required String middleName,
    required String surname,
    required String preferredUsername,
    required String identifier,
    required String password,
    required bool useOfficialName,
  }) async {
    final id = _normalizeIdentifier(identifier);
    final isEmail = _isEmail(id);

    if (isEmail && await _api!.emailUserExists(id)) {
      throw _L(_lang).errUserAlreadyExists;
    }
    if (!isEmail && await _api!.phoneUserExists(id)) {
      throw _L(_lang).errUserAlreadyExists;
    }

    try {
      if (isEmail) {
        await _api!.emailSignup(id, password);
      } else {
        await _api!.phoneSignup(id, password);
      }
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (!(msg.contains('rate limit') ||
          msg.contains('too many') ||
          e.statusCode == '429')) {
        rethrow;
      }
    }

    _pendingFirstName = firstName;
    _pendingMiddleName = middleName;
    _pendingSurname = surname;
    _pendingUsername = _slugUsername(preferredUsername);
    _pendingIdentifier = id;
    _pendingPassword = password;
    _pendingIsEmail = isEmail;
    _pendingUseOfficialName = useOfficialName;
    _otpContext = _OtpContext.signup;
    _go(_AuthScreen.otpVerify);
  }

  Future<void> _handleSignupOtpVerify(String token) async {
    if (_pendingIsEmail) {
      await _api!.verifyEmailOtp(_pendingIdentifier, token);
    } else {
      await _api!.verifyPhoneOtp(_pendingIdentifier, token);
    }

    final AuthResponse signinResponse;
    if (_pendingIsEmail) {
      signinResponse =
          await _api!.emailSignin(_pendingIdentifier, _pendingPassword);
    } else {
      signinResponse =
          await _api!.phoneSignin(_pendingIdentifier, _pendingPassword);
    }

    final session = _SupabaseAuth.sessionToMap(signinResponse);
    await _api!.upsertPublicUser(
      userId: session['user_id'] as String,
      authProvider: _pendingIsEmail ? 'email' : 'phone',
      firstName: _pendingFirstName,
      middleName: _pendingMiddleName,
      surname: _pendingSurname,
      preferredUsername: _pendingUsername,
      useOfficialNameAsDisplayName: _pendingUseOfficialName,
      phone: _pendingIsEmail ? null : _pendingIdentifier,
      email: _pendingIsEmail ? _pendingIdentifier : null,
    );

    await widget.onSignupNames?.call(
      _pendingFirstName,
      _pendingMiddleName,
      _pendingSurname,
    );
    await widget.onSignupSuccess?.call(
      session['access_token'] as String,
      session['refresh_token'] as String,
      (session['expires_at'] as int?) ?? 0,
      (session['expires_in'] as int?) ?? 0,
      session['user_id'] as String,
      _pendingIsEmail ? null : _pendingIdentifier,
      _pendingIsEmail ? _pendingIdentifier : null,
      _pendingUsername,
      _pendingIsEmail ? 'email' : 'phone',
    );
  }

  Future<void> _handleForgotSend(String identifier) async {
    final id = _normalizeIdentifier(identifier);
    _pendingIdentifier = id;
    _pendingIsEmail = _isEmail(id);
    _otpContext = _OtpContext.reset;
    if (_pendingIsEmail) {
      await _api!.sendEmailOtp(id);
    } else {
      await _api!.sendPhoneOtp(id);
    }
    _go(_AuthScreen.forgotOtp);
  }

  Future<void> _handleResetOtpVerify(String token) async {
    if (_pendingIsEmail) {
      await _api!.verifyEmailOtp(_pendingIdentifier, token);
    } else {
      await _api!.verifyPhoneOtp(_pendingIdentifier, token);
    }
    _go(_AuthScreen.newPassword);
  }

  Future<void> _handleResendOtp() async {
    if (_pendingIsEmail) {
      await _api!.sendEmailOtp(_pendingIdentifier);
    } else {
      await _api!.sendPhoneOtp(_pendingIdentifier);
    }
  }

  Future<void> _handleSetPassword(String password) async {
    await _api!.setNewPassword(password);
    _go(_AuthScreen.login);
  }

  Future<void> _handleGoogle() async {
    final l = _L(_lang);
    setState(() => _googleLoading = true);
    try {
      final signIn = GoogleSignIn.instance;
      await signIn.initialize(
        clientId: widget.iosClientId,
        serverClientId: widget.webClientId,
      );
      final account = await signIn.authenticate();
      final authorization = await account.authorizationClient
              .authorizationForScopes(['email', 'profile']) ??
          await account.authorizationClient
              .authorizeScopes(['email', 'profile']);
      final idToken = account.authentication.idToken;
      final accessToken = authorization.accessToken;
      if (idToken == null) throw 'No Google ID token returned.';
      if (accessToken == null) throw 'No Google access token returned.';

      final response = await _api!.googleIdTokenSignIn(idToken, accessToken);
      final session = _SupabaseAuth.sessionToMap(response);
      final email = response.user?.email ?? account.email;
      final displayName = account.displayName ?? email.split('@').first;
      final username = _slugUsername(email.split('@').first);
      final nameParts =
          (account.displayName ?? username).trim().split(RegExp(r'\s+'));
      final firstName = nameParts.isNotEmpty ? nameParts.first : username;
      final surname = nameParts.length > 1 ? nameParts.last : username;
      final middleName = nameParts.length > 2
          ? nameParts.sublist(1, nameParts.length - 1).join(' ')
          : '';

      await _api!.upsertPublicUser(
        userId: session['user_id'] as String,
        authProvider: 'google',
        firstName: firstName,
        middleName: middleName,
        surname: surname,
        preferredUsername: username,
        useOfficialNameAsDisplayName: false,
        email: email,
        googleDisplayName: displayName,
      );

      await widget.onGoogleSignInSuccess?.call(
        session['access_token'] as String?,
        session['refresh_token'] as String?,
        session['user_id'] as String?,
        email,
        displayName,
        session['expires_in'] as int?,
        session['expires_at'] as int?,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_friendlyError(e, l))),
        );
      }
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  // Apple's own sheet on iOS/macOS; the web OAuth flow everywhere else.
  bool get _nativeApple =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> _handleApple() async {
    final l = _L(_lang);
    setState(() => _appleLoading = true);
    try {
      if (!_nativeApple) {
        await _api!.appleOAuthSignIn(
          kIsWeb
              ? Uri.base.origin
              : 'churchfleva://churchfleva.com/login-callback',
        );
        return;
      }

      final rawNonce = _api!.generateRawNonce();
      final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );
      final idToken = credential.identityToken;
      if (idToken == null) throw 'No Apple ID token returned.';

      final response = await _api!.appleIdTokenSignIn(idToken, rawNonce);
      final session = _SupabaseAuth.sessionToMap(response);
      final email = response.user?.email ?? credential.email ?? '';
      // Apple only shares the name on the very first sign-in.
      final firstName = (credential.givenName ?? '').trim();
      final surname = (credential.familyName ?? '').trim();
      final fallback = email.isNotEmpty ? email.split('@').first : 'member';
      final username = _slugUsername(fallback);
      final displayName =
          [firstName, surname].where((part) => part.isNotEmpty).join(' ');

      if (firstName.isNotEmpty || surname.isNotEmpty) {
        await _api!.upsertPublicUser(
          userId: session['user_id'] as String,
          authProvider: 'apple',
          firstName: firstName.isNotEmpty ? firstName : username,
          surname: surname.isNotEmpty ? surname : username,
          preferredUsername: username,
          useOfficialNameAsDisplayName: true,
          email: email.isNotEmpty ? email : null,
        );
      }

      await widget.onAppleSignInSuccess?.call(
        session['access_token'] as String?,
        session['refresh_token'] as String?,
        session['user_id'] as String?,
        email,
        displayName.isNotEmpty ? displayName : username,
        session['expires_in'] as int?,
        session['expires_at'] as int?,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      // Closing Apple's sheet is not an error worth showing.
      if (e.code != AuthorizationErrorCode.canceled && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_friendlyError(e, l))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_friendlyError(e, l))),
        );
      }
    } finally {
      if (mounted) setState(() => _appleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = _L(_lang);
    final bg = _isDark ? _darkBg : _bg;

    if (!_ready) {
      return SizedBox(
        width: widget.width ?? double.infinity,
        height: widget.height ?? double.infinity,
        child: ColoredBox(
          color: bg,
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    Widget screen;
    switch (_screen) {
      case _AuthScreen.language:
        screen = _LanguageScreen(
          l: l,
          onEnglish: () => _selectLanguage('en'),
          onKiswahili: () => _selectLanguage('sw'),
        );
        break;
      case _AuthScreen.login:
        screen = _LoginScreen(
          l: l,
          isDark: _isDark,
          logo: _logo,
          logoLoading: _logoLoading,
          googleLogo: _googleLogo,
          googleLogoLoading: _googleLogoLoading,
          googleLoading: _googleLoading,
          appleLoading: _appleLoading,
          onSignin: _handleSignin,
          onRegister: () => _go(_AuthScreen.register),
          onRegisterChurch: widget.onRegisterChurch == null
              ? null
              : () {
                  widget.onRegisterChurch!.call();
                  _go(_AuthScreen.register);
                },
          onForgot: () => _go(_AuthScreen.forgotIdentifier),
          onGoogle: _handleGoogle,
          onApple: _handleApple,
          onGuest: widget.onGuestContinue,
          onTestAccount: widget.onTestAccount,
          onLanguage: () => _go(_AuthScreen.language),
        );
        break;
      case _AuthScreen.register:
        screen = _RegisterScreen(
          l: l,
          isDark: _isDark,
          logo: _logo,
          logoLoading: _logoLoading,
          onBack: () => _go(_AuthScreen.login),
          onSubmit: _handleRegisterSendOtp,
          onTerms: widget.onClickTermsAndCondition,
        );
        break;
      case _AuthScreen.otpVerify:
        screen = _OtpScreen(
          l: l,
          isDark: _isDark,
          title: l.otpTitle,
          destination: _pendingIdentifier,
          onBack: () => _go(_AuthScreen.register),
          onVerify: _handleSignupOtpVerify,
          onVerified: () async {},
          onResend: _handleResendOtp,
        );
        break;
      case _AuthScreen.forgotIdentifier:
        screen = _ForgotScreen(
          l: l,
          isDark: _isDark,
          onBack: () => _go(_AuthScreen.login),
          onSubmit: _handleForgotSend,
        );
        break;
      case _AuthScreen.forgotOtp:
        screen = _OtpScreen(
          l: l,
          isDark: _isDark,
          title: l.otpResetTitle,
          destination: _pendingIdentifier,
          onBack: () => _go(_AuthScreen.forgotIdentifier),
          onVerify: _handleResetOtpVerify,
          onVerified: () async {},
          onResend: _handleResendOtp,
        );
        break;
      case _AuthScreen.newPassword:
        screen = _NewPasswordScreen(
          l: l,
          isDark: _isDark,
          onSubmit: _handleSetPassword,
        );
        break;
    }

    return SizedBox(
      width: widget.width ?? double.infinity,
      height: widget.height ?? double.infinity,
      child: Material(
        color: bg,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: KeyedSubtree(key: ValueKey(_screen), child: screen),
        ),
      ),
    );
  }
}

class _LanguageScreen extends StatelessWidget {
  const _LanguageScreen({
    required this.l,
    required this.onEnglish,
    required this.onKiswahili,
  });

  final _L l;
  final VoidCallback onEnglish;
  final VoidCallback onKiswahili;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_primaryDark, _primary],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const _BrandMark(size: 74),
              const SizedBox(height: 24),
              Text(
                l.appName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l.languageSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withAlpha(210),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 34),
              Row(
                children: [
                  Expanded(
                    child: _LanguageButton(
                      title: 'English',
                      subtitle: 'EN',
                      onTap: onEnglish,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _LanguageButton(
                      title: 'Kiswahili',
                      subtitle: 'SW',
                      onTap: onKiswahili,
                    ),
                  ),
                ],
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginScreen extends StatefulWidget {
  const _LoginScreen({
    required this.l,
    required this.isDark,
    required this.onSignin,
    required this.onRegister,
    required this.onForgot,
    required this.onGoogle,
    required this.onApple,
    required this.onLanguage,
    this.onGuest,
    this.onRegisterChurch,
    this.onTestAccount,
    this.logo,
    this.logoLoading = false,
    this.googleLogo,
    this.googleLogoLoading = false,
    this.googleLoading = false,
    this.appleLoading = false,
  });

  final _L l;
  final bool isDark;
  final Future<void> Function(String identifier, String password) onSignin;
  final VoidCallback onRegister;
  final VoidCallback onForgot;
  final VoidCallback onGoogle;
  final VoidCallback onApple;
  final VoidCallback onLanguage;
  final Future Function()? onGuest;
  final VoidCallback? onRegisterChurch;
  final Future Function()? onTestAccount;
  final ImageProvider? logo;
  final bool logoLoading;
  final ImageProvider? googleLogo;
  final bool googleLogoLoading;
  final bool googleLoading;
  final bool appleLoading;

  @override
  State<_LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<_LoginScreen> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _identifierErr;
  String? _passwordErr;
  String? _globalErr;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _identifierErr = null;
      _passwordErr = null;
      _globalErr = null;
    });
    final id = _identifier.text.trim();
    if (id.isEmpty) _identifierErr = widget.l.requiredIdentifier;
    if (_password.text.isEmpty) _passwordErr = widget.l.passwordShort;
    if (_identifierErr != null || _passwordErr != null) {
      setState(() {});
      return;
    }
    setState(() => _loading = true);
    try {
      await widget.onSignin(id, _password.text);
    } catch (e) {
      if (mounted) setState(() => _globalErr = _friendlyError(e, widget.l));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthLayout(
      isDark: widget.isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _AppLogo(
                  isDark: widget.isDark,
                  logo: widget.logo,
                  logoLoading: widget.logoLoading,
                ),
              ),
              _IconPill(
                isDark: widget.isDark,
                icon: Icons.language_rounded,
                onTap: widget.onLanguage,
              ),
            ],
          ),
          const SizedBox(height: 28),
          _Heading(
            isDark: widget.isDark,
            title: widget.l.loginTitle,
            subtitle: widget.l.loginSubtitle,
          ),
          const SizedBox(height: 24),
          if (_globalErr != null) _ErrorBanner(message: _globalErr!),
          _AppTextField(
            controller: _identifier,
            isDark: widget.isDark,
            label: widget.l.identifierHint,
            icon: Icons.alternate_email_rounded,
            keyboardType: TextInputType.emailAddress,
            error: _identifierErr,
          ),
          const SizedBox(height: 14),
          _AppTextField(
            controller: _password,
            isDark: widget.isDark,
            label: widget.l.password,
            icon: Icons.lock_outline_rounded,
            obscure: _obscure,
            error: _passwordErr,
            suffix: IconButton(
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(
                _obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: widget.onForgot,
              child: Text(widget.l.forgotPassword),
            ),
          ),
          const SizedBox(height: 8),
          _PrimaryButton(
            label: widget.l.signIn,
            loading: _loading,
            onTap: _submit,
          ),
          const SizedBox(height: 16),
          _OrDivider(isDark: widget.isDark, text: widget.l.orContinueWith),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SocialLogoButton(
                  semanticLabel: widget.l.continueGoogle,
                  isDark: widget.isDark,
                  loading: widget.googleLoading,
                  onTap: widget.onGoogle,
                  child: widget.googleLogo != null && !widget.googleLogoLoading
                      ? Image(image: widget.googleLogo!, width: 24, height: 24)
                      : const Icon(Icons.g_mobiledata_rounded, size: 32),
                ),
              ),
              // Sign in with Apple is for Apple devices (and the web);
              // Android users get Google only.
              if (kIsWeb ||
                  defaultTargetPlatform != TargetPlatform.android) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: _SocialLogoButton(
                    semanticLabel: widget.l.continueApple,
                    isDark: widget.isDark,
                    loading: widget.appleLoading,
                    onTap: widget.onApple,
                    child: Icon(
                      Icons.apple,
                      size: 28,
                      color: widget.isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (widget.onGuest != null) ...[
            const SizedBox(height: 14),
            _GuestButton(
              isDark: widget.isDark,
              title: widget.l.browseGuest,
              subtitle: widget.l.guestSub,
              onTap: () => widget.onGuest?.call(),
            ),
          ],
          if (widget.onTestAccount != null) ...[
            const SizedBox(height: 10),
            _GuestButton(
              isDark: widget.isDark,
              icon: Icons.science_outlined,
              title: widget.l.testAccount,
              subtitle: widget.l.testAccountSub,
              onTap: () => widget.onTestAccount?.call(),
            ),
          ],
          const SizedBox(height: 24),
          _LinkRow(
            isDark: widget.isDark,
            text: widget.l.noAccount,
            linkText: widget.l.createAccount,
            onTap: widget.onRegister,
          ),
          if (widget.onRegisterChurch != null) ...[
            const SizedBox(height: 12),
            _LinkRow(
              isDark: widget.isDark,
              text: widget.l.registeringChurch,
              linkText: widget.l.startHere,
              onTap: widget.onRegisterChurch!,
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 260.ms);
  }
}

class _RegisterScreen extends StatefulWidget {
  const _RegisterScreen({
    required this.l,
    required this.isDark,
    required this.onBack,
    required this.onSubmit,
    this.onTerms,
    this.logo,
    this.logoLoading = false,
  });

  final _L l;
  final bool isDark;
  final VoidCallback onBack;
  final Future<void> Function({
    required String firstName,
    required String middleName,
    required String surname,
    required String preferredUsername,
    required String identifier,
    required String password,
    required bool useOfficialName,
  }) onSubmit;
  final Future Function()? onTerms;
  final ImageProvider? logo;
  final bool logoLoading;

  @override
  State<_RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<_RegisterScreen> {
  final _firstName = TextEditingController();
  final _middleName = TextEditingController();
  final _surname = TextEditingController();
  final _username = TextEditingController();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  // 0 = personal info (names), 1 = account (username, phone/email,
  // password). Splitting the form keeps each step short on a phone.
  int _step = 0;
  bool _useOfficialName = true;
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  String? _firstErr;
  String? _surnameErr;
  String? _usernameErr;
  String? _identifierErr;
  String? _passwordErr;
  String? _confirmErr;
  String? _globalErr;

  @override
  void dispose() {
    _firstName.dispose();
    _middleName.dispose();
    _surname.dispose();
    _username.dispose();
    _identifier.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _next() {
    setState(() {
      _firstErr =
          _firstName.text.trim().isEmpty ? widget.l.requiredFirst : null;
      _surnameErr =
          _surname.text.trim().isEmpty ? widget.l.requiredSurname : null;
      if (_firstErr == null && _surnameErr == null) _step = 1;
    });
  }

  Future<void> _submit() async {
    setState(() {
      _firstErr = null;
      _surnameErr = null;
      _usernameErr = null;
      _identifierErr = null;
      _passwordErr = null;
      _confirmErr = null;
      _globalErr = null;
    });

    final id = _identifier.text.trim();
    if (_firstName.text.trim().isEmpty) _firstErr = widget.l.requiredFirst;
    if (_surname.text.trim().isEmpty) _surnameErr = widget.l.requiredSurname;
    if (_username.text.trim().length < 2) {
      _usernameErr = widget.l.requiredUsername;
    }
    if (id.isEmpty) {
      _identifierErr = widget.l.requiredIdentifier;
    } else if (!_isEmail(id) && !_isPhone(id)) {
      _identifierErr = widget.l.invalidIdentifier;
    }
    if (_password.text.length < 6) _passwordErr = widget.l.passwordShort;
    if (_password.text != _confirm.text) {
      _confirmErr = widget.l.passwordsMismatch;
    }
    if ([
      _firstErr,
      _surnameErr,
      _usernameErr,
      _identifierErr,
      _passwordErr,
      _confirmErr,
    ].any((err) => err != null)) {
      setState(() {
        if (_firstErr != null || _surnameErr != null) _step = 0;
      });
      return;
    }

    setState(() => _loading = true);
    try {
      await widget.onSubmit(
        firstName: _firstName.text.trim(),
        middleName: _middleName.text.trim(),
        surname: _surname.text.trim(),
        preferredUsername: _username.text.trim(),
        identifier: id,
        password: _password.text,
        useOfficialName: _useOfficialName,
      );
    } catch (e) {
      if (mounted) setState(() => _globalErr = _friendlyError(e, widget.l));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthLayout(
      isDark: widget.isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _BackButton(
                isDark: widget.isDark,
                onTap: _step == 1
                    ? () => setState(() => _step = 0)
                    : widget.onBack,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _AppLogo(
                  isDark: widget.isDark,
                  logo: widget.logo,
                  logoLoading: widget.logoLoading,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _StepLabel(
            isDark: widget.isDark,
            text:
                '${widget.l.stepOf(_step + 1, 2)} · ${_step == 0 ? widget.l.stepPersonal : widget.l.stepAccount}',
            step: _step,
          ),
          const SizedBox(height: 14),
          _Heading(
            isDark: widget.isDark,
            title: _step == 0 ? widget.l.registerTitle : widget.l.stepAccount,
            subtitle: _step == 0
                ? widget.l.personalSubtitle
                : widget.l.accountSubtitle,
          ),
          const SizedBox(height: 24),
          if (_globalErr != null) _ErrorBanner(message: _globalErr!),
          if (_step == 0) ...[
            // Full-width fields in official-name order (first, middle,
            // surname): side by side, the labels and long Tanzanian
            // surnames were cut off on phone widths.
            _AppTextField(
              controller: _firstName,
              isDark: widget.isDark,
              label: widget.l.firstName,
              icon: Icons.badge_outlined,
              textCapitalization: TextCapitalization.words,
              error: _firstErr,
            ),
            const SizedBox(height: 14),
            _AppTextField(
              controller: _middleName,
              isDark: widget.isDark,
              label: widget.l.middleName,
              icon: Icons.badge_outlined,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 14),
            _AppTextField(
              controller: _surname,
              isDark: widget.isDark,
              label: widget.l.surname,
              icon: Icons.badge_outlined,
              textCapitalization: TextCapitalization.words,
              error: _surnameErr,
            ),
            const SizedBox(height: 16),
            _DisplayNameChoice(
              isDark: widget.isDark,
              value: _useOfficialName,
              title: widget.l.displayOfficial,
              subtitle: widget.l.displayHelp,
              onChanged: (value) => setState(() => _useOfficialName = value),
            ),
            const SizedBox(height: 22),
            _PrimaryButton(label: widget.l.next, loading: false, onTap: _next),
          ] else ...[
            _AppTextField(
              controller: _username,
              isDark: widget.isDark,
              label: widget.l.preferredUsername,
              icon: Icons.alternate_email_rounded,
              error: _usernameErr,
            ),
            const SizedBox(height: 14),
            _AppTextField(
              controller: _identifier,
              isDark: widget.isDark,
              label: widget.l.identifierHint,
              icon: Icons.phone_android_rounded,
              keyboardType: TextInputType.emailAddress,
              error: _identifierErr,
            ),
            const SizedBox(height: 14),
            _AppTextField(
              controller: _password,
              isDark: widget.isDark,
              label: widget.l.password,
              icon: Icons.lock_outline_rounded,
              obscure: _obscure,
              error: _passwordErr,
              suffix: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: 14),
            _AppTextField(
              controller: _confirm,
              isDark: widget.isDark,
              label: widget.l.confirmPassword,
              icon: Icons.lock_outline_rounded,
              obscure: _obscureConfirm,
              error: _confirmErr,
              suffix: IconButton(
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: 22),
            _PrimaryButton(
              label: widget.l.sendCode,
              loading: _loading,
              onTap: _submit,
            ),
          ],
          const SizedBox(height: 20),
          _LinkRow(
            isDark: widget.isDark,
            text: widget.l.haveAccount,
            linkText: widget.l.signIn,
            onTap: widget.onBack,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 260.ms);
  }
}

class _OtpScreen extends StatefulWidget {
  const _OtpScreen({
    required this.l,
    required this.isDark,
    required this.title,
    required this.destination,
    required this.onBack,
    required this.onVerify,
    required this.onVerified,
    required this.onResend,
  });

  final _L l;
  final bool isDark;
  final String title;
  final String destination;
  final VoidCallback onBack;
  final Future<void> Function(String token) onVerify;
  final Future<void> Function() onVerified;
  final Future<void> Function() onResend;

  @override
  State<_OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<_OtpScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  String? _error;
  int _resendSeconds = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _resendSeconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _resendSeconds--;
        if (_resendSeconds <= 0) timer.cancel();
      });
    });
  }

  Future<void> _verify() async {
    if (_code.text.trim().length < 6) {
      setState(() => _error = widget.l.errOtpInvalid);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.onVerify(_code.text.trim());
      await widget.onVerified();
    } catch (e) {
      if (mounted) setState(() => _error = _friendlyError(e, widget.l));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    if (_resendSeconds > 0) return;
    setState(() => _error = null);
    try {
      await widget.onResend();
      _startTimer();
    } catch (e) {
      if (mounted) setState(() => _error = _friendlyError(e, widget.l));
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthLayout(
      isDark: widget.isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _BackButton(isDark: widget.isDark, onTap: widget.onBack),
              const SizedBox(width: 12),
              Expanded(
                child: _Heading(
                  isDark: widget.isDark,
                  title: widget.title,
                  subtitle: '${widget.l.otpSentTo}: ${widget.destination}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_error != null) _ErrorBanner(message: _error!),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 6,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: widget.isDark ? Colors.white : _text,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: 8,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: widget.isDark ? _darkInput : _primarySoft,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: widget.isDark ? _darkBorder : _border,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.l.codeSafety,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: widget.isDark ? Colors.white70 : _muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 22),
          _PrimaryButton(
            label: widget.l.verify,
            loading: _loading,
            onTap: _verify,
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: _resendSeconds > 0 ? null : _resend,
            child: Text(
              _resendSeconds > 0
                  ? widget.l.resendIn(_resendSeconds)
                  : widget.l.resendCode,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 260.ms);
  }
}

class _ForgotScreen extends StatefulWidget {
  const _ForgotScreen({
    required this.l,
    required this.isDark,
    required this.onBack,
    required this.onSubmit,
  });

  final _L l;
  final bool isDark;
  final VoidCallback onBack;
  final Future<void> Function(String identifier) onSubmit;

  @override
  State<_ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends State<_ForgotScreen> {
  final _identifier = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _identifier.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final id = _identifier.text.trim();
    if (id.isEmpty || (!_isEmail(id) && !_isPhone(id))) {
      setState(() => _error = widget.l.invalidIdentifier);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.onSubmit(id);
    } catch (e) {
      if (mounted) setState(() => _error = _friendlyError(e, widget.l));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthLayout(
      isDark: widget.isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _BackButton(isDark: widget.isDark, onTap: widget.onBack),
              const SizedBox(width: 12),
              Expanded(
                child: _Heading(
                  isDark: widget.isDark,
                  title: widget.l.resetTitle,
                  subtitle: widget.l.resetSubtitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_error != null) _ErrorBanner(message: _error!),
          _AppTextField(
            controller: _identifier,
            isDark: widget.isDark,
            label: widget.l.identifierHint,
            icon: Icons.alternate_email_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 22),
          _PrimaryButton(
            label: widget.l.sendCode,
            loading: _loading,
            onTap: _submit,
          ),
        ],
      ),
    );
  }
}

class _NewPasswordScreen extends StatefulWidget {
  const _NewPasswordScreen({
    required this.l,
    required this.isDark,
    required this.onSubmit,
  });

  final _L l;
  final bool isDark;
  final Future<void> Function(String password) onSubmit;

  @override
  State<_NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<_NewPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  bool _obscureConfirm = true;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_password.text.length < 6) {
      setState(() => _error = widget.l.passwordShort);
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _error = widget.l.passwordsMismatch);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_password.text);
    } catch (e) {
      if (mounted) setState(() => _error = _friendlyError(e, widget.l));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthLayout(
      isDark: widget.isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading(
            isDark: widget.isDark,
            title: widget.l.newPasswordTitle,
            subtitle: widget.l.newPasswordSubtitle,
          ),
          const SizedBox(height: 24),
          if (_error != null) _ErrorBanner(message: _error!),
          _AppTextField(
            controller: _password,
            isDark: widget.isDark,
            label: widget.l.password,
            icon: Icons.lock_outline_rounded,
            obscure: _obscure,
            suffix: IconButton(
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(
                _obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _AppTextField(
            controller: _confirm,
            isDark: widget.isDark,
            label: widget.l.confirmPassword,
            icon: Icons.lock_outline_rounded,
            obscure: _obscureConfirm,
            suffix: IconButton(
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
              icon: Icon(
                _obscureConfirm
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
          const SizedBox(height: 22),
          _PrimaryButton(
            label: widget.l.setPassword,
            loading: _loading,
            onTap: _submit,
          ),
        ],
      ),
    );
  }
}

class _AuthLayout extends StatelessWidget {
  const _AuthLayout({required this.isDark, required this.child});

  final bool isDark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: isDark ? _darkSurface : _surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? _darkBorder : _border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 80 : 14),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({
    required this.isDark,
    required this.title,
    required this.subtitle,
  });

  final bool isDark;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: isDark ? Colors.white : _text,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              color: isDark ? Colors.white70 : _muted,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}

class _AppLogo extends StatelessWidget {
  const _AppLogo({
    required this.isDark,
    this.logo,
    this.logoLoading = false,
  });

  final bool isDark;
  final ImageProvider? logo;
  final bool logoLoading;

  @override
  Widget build(BuildContext context) {
    if (logoLoading) {
      return const SizedBox(
        height: 42,
        child: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (logo != null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Image(image: logo!, height: 42, fit: BoxFit.contain),
      );
    }
    return Row(
      children: [
        const _BrandMark(size: 42),
        const SizedBox(width: 10),
        Text(
          'ChurchFleva',
          style: TextStyle(
            color: isDark ? Colors.white : _primary,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: [_primaryLight, _accent]),
        boxShadow: [
          BoxShadow(
            color: _primary.withAlpha(80),
            blurRadius: size / 3,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(Icons.church_rounded, color: Colors.white, size: size * 0.52),
    );
  }
}

class _AppTextField extends StatelessWidget {
  const _AppTextField({
    required this.controller,
    required this.isDark,
    required this.label,
    required this.icon,
    this.error,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final bool isDark;
  final String label;
  final IconData icon;
  final String? error;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    final inputBg = isDark ? _darkInput : _primarySoft;
    final border = error != null ? _danger : (isDark ? _darkBorder : _border);
    final textColor = isDark ? Colors.white : _text;
    final hintColor = isDark ? Colors.white60 : _muted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: inputBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 1.2),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            style: TextStyle(color: textColor, fontSize: 15),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: hintColor, size: 20),
              hintText: label,
              hintStyle: TextStyle(color: hintColor, fontSize: 14),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 16,
              ),
              suffixIcon: suffix,
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(
            error!,
            style: const TextStyle(color: _danger, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _DisplayNameChoice extends StatelessWidget {
  const _DisplayNameChoice({
    required this.isDark,
    required this.value,
    required this.title,
    required this.subtitle,
    required this.onChanged,
  });

  final bool isDark;
  final bool value;
  final String title;
  final String subtitle;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? _darkInput : _accentSoft,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: isDark ? _darkBorder : const Color(0xFFCDEBD3)),
        ),
        child: Row(
          children: [
            Switch(value: value, onChanged: onChanged, activeColor: _accent),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isDark ? Colors.white : _text,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: isDark ? Colors.white60 : _muted,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.loading,
    required this.onTap,
  });

  final String label;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          disabledBackgroundColor: _primary.withAlpha(150),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.4,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );
  }
}

/// "Step 1 of 2 · Personal info" with a two-segment progress bar.
class _StepLabel extends StatelessWidget {
  const _StepLabel({
    required this.isDark,
    required this.text,
    required this.step,
  });

  final bool isDark;
  final String text;
  final int step;

  @override
  Widget build(BuildContext context) {
    Widget bar(bool on) => Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 4,
            decoration: BoxDecoration(
              color: on ? _primaryLight : (isDark ? _darkBorder : _border),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [bar(true), const SizedBox(width: 6), bar(step >= 1)]),
        const SizedBox(height: 8),
        Text(
          text,
          style: TextStyle(
            color: isDark ? Colors.white70 : _muted,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// "── or continue with ──"
class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.isDark, required this.text});

  final bool isDark;
  final String text;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: Divider(color: isDark ? _darkBorder : _border, thickness: 1),
    );
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: TextStyle(
              color: isDark ? Colors.white60 : _muted,
              fontSize: 13,
            ),
          ),
        ),
        line,
      ],
    );
  }
}

/// A square-cornered button showing only a provider's logo (Google, Apple).
/// The full "Continue with ..." label is kept for screen readers.
class _SocialLogoButton extends StatelessWidget {
  const _SocialLogoButton({
    required this.semanticLabel,
    required this.isDark,
    required this.loading,
    required this.onTap,
    required this.child,
  });

  final String semanticLabel;
  final bool isDark;
  final bool loading;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Tooltip(
        message: semanticLabel,
        child: SizedBox(
          height: 54,
          child: OutlinedButton(
            onPressed: loading ? null : onTap,
            style: OutlinedButton.styleFrom(
              backgroundColor: isDark ? _darkSurface : Colors.white,
              side: BorderSide(color: isDark ? _darkBorder : _border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  )
                : child,
          ),
        ),
      ),
    );
  }
}

class _GuestButton extends StatelessWidget {
  const _GuestButton({
    required this.isDark,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.icon = Icons.explore_outlined,
  });

  final IconData icon;
  final bool isDark;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? _darkInput : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? _darkBorder : _border),
        ),
        child: Row(
          children: [
            Icon(icon, color: isDark ? Colors.white70 : _muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isDark ? Colors.white : _text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: isDark ? Colors.white60 : _muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: isDark ? Colors.white54 : _muted),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.isDark, required this.onTap});

  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _IconPill(
      isDark: isDark,
      icon: Icons.arrow_back_ios_new_rounded,
      onTap: onTap,
    );
  }
}

class _IconPill extends StatelessWidget {
  const _IconPill({
    required this.isDark,
    required this.icon,
    required this.onTap,
  });

  final bool isDark;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: isDark ? _darkInput : _primarySoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? _darkBorder : _border),
        ),
        child: Icon(icon, size: 18, color: isDark ? Colors.white : _primary),
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(18),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withAlpha(50)),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withAlpha(190),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.isDark,
    required this.text,
    required this.linkText,
    required this.onTap,
  });

  final bool isDark;
  final String text;
  final String linkText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: text,
                style: TextStyle(
                  color: isDark ? Colors.white60 : _muted,
                  fontSize: 14,
                ),
              ),
              TextSpan(
                text: linkText,
                style: const TextStyle(
                  color: _primaryLight,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: _dangerSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _danger.withAlpha(60)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: _danger, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: _danger,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ).animate().shake(hz: 3, duration: 320.ms);
  }
}
