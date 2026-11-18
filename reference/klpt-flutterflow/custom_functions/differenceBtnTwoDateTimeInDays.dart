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

int differenceBtnTwoDateTimeInDays(
  DateTime latest,
  DateTime oldest,
) {
  // Remove time component and compare only the calendar dates
  final latestDateOnly = DateTime(latest.year, latest.month, latest.day);
  final oldestDateOnly = DateTime(oldest.year, oldest.month, oldest.day);

  return latestDateOnly.difference(oldestDateOnly).inDays;
}
