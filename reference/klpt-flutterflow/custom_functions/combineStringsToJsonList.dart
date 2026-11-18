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

List<String>? combineStringsToJsonList(
  List<String>? imageUrl,
  List<String>? bashString,
) {
  //   // combine the list of  imagePath and the list of bashUrl then give the out put as list of json of (imageUrl,bashSring)
  if (imageUrl == null || bashString == null) {
    return null;
  }

  List<Map<String, String>> jsonList = [];

  for (int i = 0; i < math.min(imageUrl.length, bashString.length); i++) {
    jsonList.add({
      'imageUrl': imageUrl[i],
      'bashString': bashString[i],
    });
  }

  return jsonList.map((e) => json.encode(e)).toList();
}
