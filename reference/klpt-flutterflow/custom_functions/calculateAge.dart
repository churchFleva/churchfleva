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

int? calculateAge(String? dateOfBirth) {
  // calculate age from the date in format date/month/year
  if (dateOfBirth == null) {
    return null;
  }
  final List<String> parts = dateOfBirth.split('/');
  if (parts.length != 3) {
    return null;
  }
  final int day = int.tryParse(parts[0]) ?? 1;
  final int month = int.tryParse(parts[1]) ?? 1;
  final int year = int.tryParse(parts[2]) ?? 0;
  final DateTime now = DateTime.now();
  final DateTime birthday = DateTime(year, month, day);
  int age = now.year - birthday.year;
  if (now.month < birthday.month ||
      (now.month == birthday.month && now.day < birthday.day)) {
    age--;
  }
  return age;
}
