
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/cloudinary_config.dart';

class CloudinaryService {
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickImage() {
    return _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1200,
      maxHeight: 1200,
    );
  }

  Future<String> uploadImage(XFile image) async {
    final bytes = await image.readAsBytes();

    if (bytes.isEmpty || bytes.length > CloudinaryConfig.maxImageSize) {
      throw Exception('Ảnh phải có dung lượng từ 1 byte đến 5 MB.');
    }

    final extension = image.name.split('.').last.toLowerCase();

    if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
      throw Exception('Chỉ hỗ trợ JPG, PNG và WEBP.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(CloudinaryConfig.uploadUrl),
    );

    request.fields['upload_preset'] =
        CloudinaryConfig.uploadPreset;

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: image.name,
      ),
    );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    final result = jsonDecode(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      final message = result is Map
          ? (result['error']?['message'] ?? 'Upload ảnh thất bại.')
          : 'Upload ảnh thất bại.';

      throw Exception(message);
    }

    final url = result['secure_url'];

    if (url is! String || url.isEmpty) {
      throw Exception('Không nhận được URL ảnh.');
    }

    return url;
  }
}
