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

String? gettimeDifference(
  DateTime? time1,
  DateTime? time2,
) {
  // get the difference in time , give the return in hours and minutes like "4hrs 30mins"
  if (time1 == null || time2 == null) {
    return null;
  }

  Duration difference = time2.difference(time1);

  int hours = difference.inHours;
  int minutes = difference.inMinutes.remainder(60);

  return '$hours hrs $minutes mins';
}
