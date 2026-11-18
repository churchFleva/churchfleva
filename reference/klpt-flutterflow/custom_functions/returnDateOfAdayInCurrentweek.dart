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

DateTime returnDateOfAdayInCurrentweek(int intDay) {
  // Get the current date and weekday
  DateTime now = DateTime.now();
  int currentWeekday = now.weekday;

  // Calculate the difference to get the date for the given intDay
  int difference = intDay - currentWeekday;

  // Special case for Sunday (7): If intDay is 7, ensure we always calculate the upcoming Sunday
  if (intDay == 7 && difference <= 0) {
    difference += 7;
  }

  DateTime date = now.add(Duration(days: difference));
  return date;
}
