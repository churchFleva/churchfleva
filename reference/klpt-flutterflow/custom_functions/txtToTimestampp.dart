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

DateTime? txtToTimestampp(String stringTime) {
  if (stringTime.isEmpty) {
    return null; // Handle empty input
  }

  try {
    // Try parsing as ISO 8601 format
    final dateTime = DateTime.tryParse(stringTime);
    if (dateTime != null) {
      return dateTime; // Return as-is without conversion
    }

    // If input matches "HH:mm:ss+00", append the current date
    final timePattern = RegExp(r"^\d{2}:\d{2}:\d{2}\+\d{2}$");
    if (timePattern.hasMatch(stringTime)) {
      final today = DateTime.now().toIso8601String().split('T').first;
      final fullDateTime = "$today ${stringTime.split('+')[0]}"; // Remove "+00"
      final parsedTime = DateTime.parse("$fullDateTime");
      return parsedTime; // Return as-is without conversion
    }

    // Try parsing custom formats (e.g., "yyyy-MM-dd HH:mm:ss.SSS")
    final customFormat = DateFormat("yyyy-MM-dd HH:mm:ss.SSS");
    final parsedCustom = customFormat.parse(stringTime); // Parse as local
    return parsedCustom; // Return as-is
  } catch (e) {
    print("Failed to parse date: $e");
    return null; // Return null if all parsing fails
  }
}
