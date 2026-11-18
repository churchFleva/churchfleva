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

DateTime currentTimeInUTC(DateTime currentTime) {
  // Format the current local time to match "yyyy-MM-dd HH:mm:ss.SSS"
  String formattedTime =
      DateFormat("yyyy-MM-dd HH:mm:ss.SSS").format(currentTime);

  // Now add 'Z' to the formatted time string (UTC time indicator)
  DateTime formattedDateTime = DateTime.parse('$formattedTime' + 'Z');

  return formattedDateTime;
}
