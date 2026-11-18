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

bool? returnTruIfDayIsWithinRange(
  DateTime? date,
  DaysRange? daysRange,
) {
  // Return null if either parameter is null
  if (date == null || daysRange == null) {
    return null;
  }

  // Handle the 'all' case first - always return true
  if (daysRange == DaysRange.all) {
    return true;
  }

  // Get current date and normalize to date-only (ignoring time)
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final inputDate = DateTime(date.year, date.month, date.day);

  switch (daysRange) {
    case DaysRange.today:
      // Check if the date is exactly today
      return inputDate == today;

    case DaysRange.current_week:
      // Calculate start of week (Monday)
      final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
      // Calculate end of week (Sunday)
      final endOfWeek = startOfWeek.add(const Duration(days: 6));
      // Check if date falls within the week (with 1-day buffer)
      return inputDate.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
          inputDate.isBefore(endOfWeek.add(const Duration(days: 1)));

    case DaysRange.current_month:
      // Check if date is in the same month and year as today
      return inputDate.year == now.year && inputDate.month == now.month;

    case DaysRange.all:
      // Already handled above, but included for completeness
      return true;

    default:
      // Return null for any unexpected enum values
      return null;
  }
}
