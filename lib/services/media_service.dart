import 'dart:io';
import 'package:aavak_egs/api/api.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/utils/logs_utils.dart';

class MediaService {
  static final MediaService _instance = MediaService._internal();

  factory MediaService() {
    return _instance;
  }

  MediaService._internal();

  static MediaService get instance => _instance;

  /// Upload image file to media service using authenticated Dio client
  /// Returns the uploaded image URL on success
  Future<String?> uploadImage({
    required File imageFile,
    String type = '',
    String uploader = 'customer',
    String platformType = 'customer',
    String group = 'profilePhoto',
    String size = '',
  }) async {
    try {
      LogsUtils.info('Uploading image: ${imageFile.path}', name: 'MediaService');
      final apiRes = await Api.client.multipart<dynamic>(
        requestBody: {
          'type': type,
          'uploader': uploader,
          'platformType': platformType,
          'group': group,
          'size': size,
        },
        files: {'file': imageFile},
        endPoint: 'media/upload',
      );

      LogsUtils.info('Upload response status: ${apiRes.status}', name: 'MediaService');

      if (apiRes.status == ApiStatus.success) {
        final data = apiRes.data;
        final imageUrl = data is Map
            ? (data['s3Url'] ??
                  data['url'] ??
                  data['location'] ??
                  data['path'] ??
                  (data['data'] is Map ? data['data']['url'] : null))
            : data;

        if (imageUrl != null) {
          LogsUtils.info('Image uploaded successfully: $imageUrl', name: 'MediaService');
          return imageUrl.toString();
        }
      }

      LogsUtils.error(
        'Image upload failed. Message: ${apiRes.message}',
        name: 'MediaService',
      );
      return null;
    } catch (e) {
      LogsUtils.error('Error uploading image: $e', name: 'MediaService');
      return null;
    }
  }
}
