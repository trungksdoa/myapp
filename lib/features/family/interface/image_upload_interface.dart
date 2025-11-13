// lib/features/family/interface/image_upload_interface.dart

/// Cloudinary response
class CloudinaryAsset {
  final String url;
  final String secureUrl;
  final int fileId;

  CloudinaryAsset({
    required this.url,
    required this.secureUrl,
    required this.fileId,
  });

  factory CloudinaryAsset.fromJson(Map<String, dynamic> json) {
    final secureUrl = json['secureUrl'] ?? json['url'] ?? '';
    print(
      'CloudinaryAsset.fromJson: secureUrl=${json['secureUrl']}, url=${json['url']}, result=$secureUrl',
    );
    return CloudinaryAsset(
      url: json['url'] ?? '',
      secureUrl: secureUrl,
      fileId: json['file_id'] ?? 0,
    );
  }
}

/// Interface upload ảnh
abstract class IImageUploadService {
  /// Upload nhiều ảnh cùng lúc
  Future<List<CloudinaryAsset>> uploadImages(List<String> filePaths);
}
