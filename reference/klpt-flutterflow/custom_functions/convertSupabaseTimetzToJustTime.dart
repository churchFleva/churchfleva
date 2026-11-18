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

DateTime? convertSupabaseTimetzToJustTime(String? supabaseTimetz) {
  if (supabaseTimetz == null || supabaseTimetz.isEmpty) {
    print("Input is null or empty"); // Debugging log
    return null;
  }

  try {
    // Ensure the input is in a valid time format
    final regex = RegExp(r'^(\d{2}):(\d{2}):(\d{2})(?:[+-]\d{2})?$');
    final match = regex.firstMatch(supabaseTimetz);

    if (match == null) {
      print("Input does not match expected time format"); // Debugging log
      return null;
    }

    // Extract time parts
    final hours = int.parse(match.group(1)!);
    final minutes = int.parse(match.group(2)!);
    final seconds = int.parse(match.group(3)!);

    // Create a DateTime object using today's date and the extracted time
    final today = DateTime.now();
    final dateTime = DateTime(
      today.year,
      today.month,
      today.day,
      hours,
      minutes,
      seconds,
    );

    return dateTime;
  } catch (e) {
    print("Error occurred: $e"); // Debugging log
    return null;
  }
}
