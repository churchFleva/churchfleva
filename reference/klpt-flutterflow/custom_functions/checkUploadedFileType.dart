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

int? checkUploadedFileType(FFUploadedFile? uploadedFile) {
  if (uploadedFile == null || uploadedFile.name == null) {
    return 0; // No file uploaded
  }

  // Convert filename to lowercase and extract the extension
  String fileName = uploadedFile.name!.toLowerCase();
  String fileExtension = fileName.split('.').last;

  // Define common image and video extensions
  List<String> imageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'bmp',
    'webp',
    'heic'
  ];
  List<String> videoExtensions = [
    'mp4',
    'mov',
    'avi',
    'mkv',
    'wmv',
    'flv',
    'webm'
  ];

  if (imageExtensions.contains(fileExtension)) {
    return 2; // Image
  } else if (videoExtensions.contains(fileExtension)) {
    return 1; // Video
  }

  return 0; // Unknown file type
}
