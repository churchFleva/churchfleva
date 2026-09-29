import 'package:flutter/material.dart';
import '/backend/schema/enums/enums.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FFAppState extends ChangeNotifier {
  static FFAppState _instance = FFAppState._internal();

  factory FFAppState() {
    return _instance;
  }

  FFAppState._internal();

  static void reset() {
    _instance = FFAppState._internal();
  }

  Future initializePersistedState() async {
    prefs = await SharedPreferences.getInstance();
    _safeInit(() {
      _userId = prefs.getString('ff_userId') ?? _userId;
    });
  }

  void update(VoidCallback callback) {
    callback();
    notifyListeners();
  }

  late SharedPreferences prefs;

  String _userId = '';
  String get userId => _userId;
  set userId(String value) {
    _userId = value;
    prefs.setString('ff_userId', value);
  }

  bool _isAccountCreated = false;
  bool get isAccountCreated => _isAccountCreated;
  set isAccountCreated(bool value) {
    _isAccountCreated = value;
  }

  bool _allowToResetPassword = false;
  bool get allowToResetPassword => _allowToResetPassword;
  set allowToResetPassword(bool value) {
    _allowToResetPassword = value;
  }

  OtpVerification? _otpVerificationStatus = OtpVerification.pending;
  OtpVerification? get otpVerificationStatus => _otpVerificationStatus;
  set otpVerificationStatus(OtpVerification? value) {
    _otpVerificationStatus = value;
  }
}

void _safeInit(Function() initializeField) {
  try {
    initializeField();
  } catch (_) {}
}

Future _safeInitAsync(Function() initializeField) async {
  try {
    await initializeField();
  } catch (_) {}
}
