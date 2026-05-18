import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'cloudinary_config.dart';

/// Posts files to Cloudinary using an **unsigned** upload preset.
///
/// No API key / secret is required on the client. The preset (configured in
/// the Cloudinary dashboard) controls allowed folders, formats and size
/// limits.
class CloudinaryUploader {
  CloudinaryUploader._();
  static final CloudinaryUploader instance = CloudinaryUploader._();

  Uri get _endpoint => Uri.parse(
      'https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/image/upload');

  /// Uploads [file] and returns the secure HTTPS URL of the new asset.
  ///
  /// [publicId] is used to derive the file name on Cloudinary so we can keep
  /// the same `prescriptions/{userId}/{requestId}` layout we had on Firebase
  /// Storage. [userId] is added to the folder for organization.
  Future<String> uploadImage({
    required File file,
    required String userId,
    required String publicId,
  }) async {
    if (!CloudinaryConfig.isConfigured) {
      throw const CloudinaryException(
        'Cloudinary not configured. Fill lib/services/cloudinary_config.dart '
        'with your cloud name + unsigned upload preset.',
      );
    }

    debugPrint('[Cloudinary] POST $_endpoint '
        'preset=${CloudinaryConfig.uploadPreset} '
        'folder=${CloudinaryConfig.prescriptionsFolder}/$userId '
        'publicId=$publicId '
        'file=${file.path} size=${await file.length()}');

    final req = http.MultipartRequest('POST', _endpoint)
      ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
      ..fields['folder'] = '${CloudinaryConfig.prescriptionsFolder}/$userId'
      ..fields['public_id'] = publicId
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamed = await req.send();
    final resp = await http.Response.fromStream(streamed);

    debugPrint('[Cloudinary] status=${resp.statusCode} body=${resp.body}');

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      // Try to extract Cloudinary's human-readable error so the SnackBar shows
      // something useful instead of "Upload failed (400): {error:{...}}".
      String detail = resp.body;
      try {
        final j = jsonDecode(resp.body);
        if (j is Map && j['error'] is Map && j['error']['message'] is String) {
          detail = j['error']['message'] as String;
        }
      } catch (_) {}
      throw CloudinaryException('HTTP ${resp.statusCode} — $detail');
    }
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    final url = body['secure_url'] as String?;
    if (url == null || url.isEmpty) {
      throw const CloudinaryException(
          'Cloudinary response missing secure_url');
    }
    debugPrint('[Cloudinary] uploaded → $url');
    return url;
  }
}

class CloudinaryException implements Exception {
  final String message;
  const CloudinaryException(this.message);
  @override
  String toString() => 'CloudinaryException: $message';
}
