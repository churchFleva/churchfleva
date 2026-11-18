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

String? countryCode(String? phoneNumber) {
  // Add 255 to the provided number. If there is zero, omit zero. Format like 255788387398.
  if (phoneNumber == null) {
    return null;
  }
  final sanitizedNumber = phoneNumber.replaceAll(RegExp(r'\D'), '');
  final countryCode = '255';
  if (sanitizedNumber.startsWith('0')) {
    return countryCode + sanitizedNumber.substring(1);
  } else {
    return countryCode + sanitizedNumber;
  }
}
