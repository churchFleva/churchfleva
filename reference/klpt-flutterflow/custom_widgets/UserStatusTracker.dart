// Automatic FlutterFlow imports
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/supabase/supabase.dart';
import '/actions/actions.dart' as action_blocks;
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:convert';

class UserStatusTracker extends StatefulWidget {
  const UserStatusTracker({
    Key? key,
    this.width,
    this.height,
  }) : super(key: key);

  final double? width;
  final double? height;

  @override
  _UserStatusTrackerState createState() => _UserStatusTrackerState();
}

class _UserStatusTrackerState extends State<UserStatusTracker>
    with WidgetsBindingObserver {
  bool _isDisposed = false;
  Timer? _inactivityTimer;
  DateTime? _lastUpdateTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeOnlineStatus();
    _startActivityMonitoring();
  }

  Future<void> _initializeOnlineStatus() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!_isDisposed) {
      await _updateUserStatus(online: true);
    }
  }

  void _startActivityMonitoring() {
    _inactivityTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (!_isDisposed) {
        _updateUserStatus(online: false);
      }
    });
  }

  void _resetActivityTimer() {
    _inactivityTimer?.cancel();
    _startActivityMonitoring();
    _updateUserStatus(online: true);
  }

  Future<void> _updateUserStatus({required bool online}) async {
    // Skip if recently updated (within 15 seconds)
    if (_lastUpdateTime != null &&
        DateTime.now().difference(_lastUpdateTime!) <
            const Duration(seconds: 15)) {
      return;
    }

    try {
      final session = Supabase.instance.client.auth.currentSession;
      if (session == null) return;

      final response = await http
          .post(
            Uri.parse(
                "https://iynebazmhdpwwtmfqghx.supabase.co/functions/v1/updateUserStatus"),
            headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer ${session.accessToken}",
            },
            body: jsonEncode({
              "is_online": online,
              "last_seen": DateTime.now().toUtc().toIso8601String(),
            }),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        _lastUpdateTime = DateTime.now();
      }
    } catch (e) {
      debugPrint("Status update error: $e");
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed) return;

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        _updateUserStatus(online: false);
        break;
      case AppLifecycleState.resumed:
        _updateUserStatus(online: true);
        break;
      default:
        break;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _inactivityTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _updateUserStatus(online: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _resetActivityTimer(),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
      ),
    );
  }
}