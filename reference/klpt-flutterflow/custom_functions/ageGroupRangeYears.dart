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

List<String>? ageGroupRangeYears(
  List<String>? groupName,
  List<String>? ageRange,
  String? years,
) {
  // combine the strings with a single space
  if (groupName == null || ageRange == null || years == null) {
    return null;
  }

  List<String> result = [];
  for (int i = 0; i < groupName.length; i++) {
    result.add('${groupName[i]} ${ageRange[i]} $years');
  }

  return result;
}
