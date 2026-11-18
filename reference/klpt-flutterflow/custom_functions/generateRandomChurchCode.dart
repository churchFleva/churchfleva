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

String generateRandomChurchCode(String? churchName) {
  // create a code starting with churchName in capitalletter without spacingfollowed by three random number
  if (churchName == null || churchName.isEmpty) {
    return '';
  }
  final random = math.Random();
  final code = churchName.replaceAll(' ', '').toUpperCase() +
      random.nextInt(10).toString() +
      random.nextInt(10).toString() +
      random.nextInt(10).toString();
  return code;
}
