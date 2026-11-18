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

List<LatLng>? latLngList(
  List<double>? latitude,
  List<double>? longtude,
) {
  // return the list of LatLng from latitude and longitude values
  if (latitude == null ||
      longtude == null ||
      latitude.length != longtude.length) {
    return null;
  }
  final List<LatLng> result = [];
  for (int i = 0; i < latitude.length; i++) {
    result.add(LatLng(latitude[i], longtude[i]));
  }
  return result;
}
