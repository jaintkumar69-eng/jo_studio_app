import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CloudinaryService {
  static const String _cloudName = 'dv0xtkava';

  // ⚠️  This MUST match the preset name you created in Cloudinary Console:
  //     Settings → Upload → Upload Presets → "ecommerce_unsigned"
  //     Signing mode must be "Unsigned"
  static const String _uploadPreset = 'ecommerce_unsigned';

  static const String _baseUrl =
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload';

  /// Upload [imageFile] to Cloudinary. Returns the secure URL or null on failure.
  static Future<String?> uploadImage(File imageFile, {String? folder}) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_baseUrl));

      request.fields['upload_preset'] = _uploadPreset;
      if (folder != null && folder.isNotEmpty) {
        request.fields['folder'] = folder;
      }

      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200) {
        final jsonData = json.decode(responseBody) as Map<String, dynamic>;
        final url = jsonData['secure_url'] as String?;
        if (url != null && url.isNotEmpty) {
          return url;
        }
        return null;
      } else {
        // Print full error for debugging
        try {
          final jsonData = json.decode(responseBody) as Map<String, dynamic>;
          final msg = jsonData['error']?['message'] ?? 'Unknown error';
          print(
            '[Cloudinary] Upload failed (${streamedResponse.statusCode}): $msg',
          );
          // Common causes:
          //  "Upload preset not found" → preset name wrong or not created yet
          //  "Invalid signature" → preset is signed, change to unsigned
        } catch (_) {
          print('[Cloudinary] Upload failed: $responseBody');
        }
        return null;
      }
    } catch (e) {
      print('[Cloudinary] Exception: $e');
      return null;
    }
  }

  /// Extract public_id from a Cloudinary URL (for future deletion via Cloud Function)
  static String? extractPublicId(String url) {
    try {
      final uri = Uri.parse(url);
      final segments = uri.pathSegments;
      final uploadIndex = segments.indexOf('upload');
      if (uploadIndex == -1) return null;
      // Skip the version segment (vXXXXXXX)
      final afterUpload = segments.sublist(uploadIndex + 2);
      final withExtension = afterUpload.join('/');
      final dotIndex = withExtension.lastIndexOf('.');
      return dotIndex != -1
          ? withExtension.substring(0, dotIndex)
          : withExtension;
    } catch (_) {
      return null;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SETUP — do this ONCE in Cloudinary Console before running the app:
//
// 1. Go to https://console.cloudinary.com  (your cloud: dv0xtkava)
// 2. Top-right → Settings (gear icon) → Upload tab
// 3. Scroll to "Upload presets" → click "Add upload preset"
// 4. Set:
//      Preset name  →  ecommerce_unsigned      ← must match exactly
//      Signing mode →  Unsigned
// 5. Save preset
//
// That's it. Images will upload to the root of your media library.
// To organise into folders, the `folder` param in uploadImage() handles that.
// ─────────────────────────────────────────────────────────────────────────────
