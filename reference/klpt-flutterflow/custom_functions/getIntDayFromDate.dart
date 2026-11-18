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

int? getIntDayFromDate(String? date) {
  // If the input is null, return null
  if (date == null) {
    return null;
  }

  DateTime? parsedDate;

  try {
    // Attempt to parse the date as an ISO 8601 string
    parsedDate = DateTime.parse(date);
  } catch (e) {
    // If parsing fails, return null
    return null;
  }

  // Return the int of the day: Monday to Saturday -> 1 to 6, Sunday -> 0
  switch (parsedDate.weekday) {
    case DateTime.monday:
      return 1;
    case DateTime.tuesday:
      return 2;
    case DateTime.wednesday:
      return 3;
    case DateTime.thursday:
      return 4;
    case DateTime.friday:
      return 5;
    case DateTime.saturday:
      return 6;
    case DateTime.sunday:
      return 0;
    default:
      return null;
  }
}
