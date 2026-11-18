import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/lat_lng.dart';
import '/flutter_flow/place.dart';
import '/flutter_flow/uploaded_file.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/supabase/supabase.dart';
import '/auth/custom_auth/auth_util.dart';

DateTime? returnDateTimeFromint(
  int? expireAt,
  int? expireIn,
) {
  try {
    if (expireAt != null && expireAt > 0) {
      // Supabase gives expires_at in SECONDS â convert to milliseconds
      return DateTime.fromMillisecondsSinceEpoch(expireAt * 1000, isUtc: true);
    }

    if (expireIn != null && expireIn > 0) {
      // expires_in is duration in seconds â add to current time
      return DateTime.now().toUtc().add(Duration(seconds: expireIn));
    }

    return null; // nothing valid provided
  } catch (e) {
    print("Error converting expireAt/expireIn: $e");
    return null;
  }
}
