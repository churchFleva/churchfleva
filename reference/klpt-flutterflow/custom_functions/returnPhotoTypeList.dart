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

List<PhotoTypeStruct>? returnPhotoTypeList(List<String>? jsons) {
  if (jsons == null || jsons.isEmpty) {
    return null;
  }

  final result = <PhotoTypeStruct>[];

  for (final json in jsons) {
    try {
      if (json.isEmpty) continue;

      final decodedJson = jsonDecode(json) as Map<String, dynamic>;
      final photoType = PhotoTypeStruct(
        imageUrl: decodedJson['image_url']?.toString() ?? '',
        bashString: decodedJson['bash_string']?.toString() ?? '',
      );
      result.add(photoType);
    } catch (e) {
      // Skip invalid entries but continue processing others
      continue;
    }
  }

  return result.isEmpty ? null : result;
}
