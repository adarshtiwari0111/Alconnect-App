import 'dart:convert';

import 'package:alconnect/core/constants/api_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class GlobalUploadService {
  Future<String?> uploadFile(String filePath) async {
    return uploadImage(filePath);
  }

  Future<String?> uploadImage(String filePath) async {
    return _uploadByEndpoint(
      endpoint: ApiConstants.urlUploadImages,
      filePath: filePath,
      context: 'image',
    );
  }

  /// Uploads PDF/DOC/DOCX and other raw files via Cloudinary auto preset.
  Future<String?> uploadDocument(String filePath) async {
    return _uploadByEndpoint(
      endpoint: ApiConstants.urlUploadAuto,
      filePath: filePath,
      context: 'document',
    );
  }

  Future<String?> uploadVideo(String filePath) async {
    final videoUrl = await _uploadByEndpoint(
      endpoint: ApiConstants.urlUploadVideos,
      filePath: filePath,
      context: 'video',
    );

    if (videoUrl != null && videoUrl.isNotEmpty) {
      return videoUrl;
    }

    // Fallback for presets that require auto resource type handling.
    return _uploadByEndpoint(
      endpoint: ApiConstants.urlUploadAuto,
      filePath: filePath,
      context: 'video-fallback-auto',
    );
  }

  Future<String?> _uploadByEndpoint({
    required String endpoint,
    required String filePath,
    required String context,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(endpoint),
      )
        ..fields['upload_preset'] = ApiConstants.urlUploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', filePath));

      final response = await request.send();
      final responseBytes = await response.stream.toBytes();
      final responseString = String.fromCharCodes(responseBytes);

      if (response.statusCode != 200) {
        debugPrint(
          'Upload failed ($context) status=${response.statusCode}, body=$responseString',
        );
        return null;
      }

      final jsonMap = jsonDecode(responseString) as Map<String, dynamic>;
      final secureUrl = jsonMap['secure_url'] as String?;
      final url = jsonMap['url'] as String?;
      final result = secureUrl ?? url;

      if (result == null || result.trim().isEmpty) {
        debugPrint('Upload succeeded but URL missing ($context): $responseString');
        return null;
      }

      return result;
    } catch (error) {
      debugPrint('Upload exception ($context): $error');
      return null;
    }
  }

  Future<List<String>> uploadFiles(List<String> filePaths) async {
    final uploadedUrls = <String>[];

    for (final filePath in filePaths) {
      final url = await uploadFile(filePath);
      if (url != null && url.isNotEmpty) {
        uploadedUrls.add(url);
      }
    }

    return uploadedUrls;
  }
}
