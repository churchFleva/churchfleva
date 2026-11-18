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

String? stringToVideoPath(String? videoUrl) {
  // convert the videoUrl in string format to video path
  if (videoUrl == null || videoUrl.isEmpty) {
    return null;
  }
  // Assuming the videoUrl is a valid URL, we can convert it to a local path or keep it as is.
  // Here, we simply return the videoUrl as the video path.
  return videoUrl;
}
