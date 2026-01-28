import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';

/// =============================================
/// Upload Service - Загрузка изображений
/// =============================================
/// Сервис для загрузки и управления изображениями

class UploadService {
  final ApiService _apiService;
  
  UploadService({required ApiService apiService}) : _apiService = apiService;

  /// Загрузить одно изображение
  Future<UploadedImage> uploadImage(File file) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        ),
      });

      final response = await _apiService.post(
        '/api/upload/image',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );

      final data = response.data['image'] as Map<String, dynamic>;
      return UploadedImage.fromJson(data);
    } on DioException catch (e) {
      throw UploadException(
        e.response?.data?['error'] ?? 'Ошибка при загрузке изображения',
      );
    }
  }

  /// Загрузить из XFile (ImagePicker)
  Future<UploadedImage> uploadXFile(XFile xfile) async {
    return uploadImage(File(xfile.path));
  }

  /// Загрузить несколько изображений
  Future<List<UploadedImage>> uploadMultipleImages(List<File> files) async {
    try {
      final formData = FormData();
      
      for (final file in files) {
        formData.files.add(MapEntry(
          'images',
          await MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          ),
        ));
      }

      final response = await _apiService.post(
        '/api/upload/images',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );

      final images = (response.data['images'] as List)
          .map((json) => UploadedImage.fromJson(json as Map<String, dynamic>))
          .toList();
      
      return images;
    } on DioException catch (e) {
      throw UploadException(
        e.response?.data?['error'] ?? 'Ошибка при загрузке изображений',
      );
    }
  }

  /// Загрузить из списка XFile
  Future<List<UploadedImage>> uploadMultipleXFiles(List<XFile> xfiles) async {
    return uploadMultipleImages(xfiles.map((x) => File(x.path)).toList());
  }

  /// Удалить изображение
  Future<void> deleteImage(String imageId) async {
    try {
      await _apiService.delete('/api/upload/image/$imageId');
    } on DioException catch (e) {
      throw UploadException(
        e.response?.data?['error'] ?? 'Ошибка при удалении изображения',
      );
    }
  }

  /// Выбрать изображение из галереи
  Future<XFile?> pickImage({
    ImageSource source = ImageSource.gallery,
    int imageQuality = 85,
    double? maxWidth = 1200,
    double? maxHeight = 900,
  }) async {
    final picker = ImagePicker();
    return picker.pickImage(
      source: source,
      imageQuality: imageQuality,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }

  /// Выбрать несколько изображений из галереи
  Future<List<XFile>> pickMultipleImages({
    int imageQuality = 85,
    double? maxWidth = 1200,
    double? maxHeight = 900,
    int? limit,
  }) async {
    final picker = ImagePicker();
    final images = await picker.pickMultiImage(
      imageQuality: imageQuality,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      limit: limit,
    );
    return images;
  }

  /// Сделать фото камерой
  Future<XFile?> takePhoto({
    int imageQuality = 85,
    double? maxWidth = 1200,
    double? maxHeight = 900,
  }) async {
    final picker = ImagePicker();
    return picker.pickImage(
      source: ImageSource.camera,
      imageQuality: imageQuality,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }
}

/// Модель загруженного изображения
class UploadedImage {
  final String id;
  final String url;
  final String thumbnailUrl;
  final String filename;
  final int size;
  final String mimeType;

  UploadedImage({
    required this.id,
    required this.url,
    required this.thumbnailUrl,
    required this.filename,
    required this.size,
    required this.mimeType,
  });

  factory UploadedImage.fromJson(Map<String, dynamic> json) {
    return UploadedImage(
      id: json['id'] as String,
      url: json['url'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String,
      filename: json['filename'] as String,
      size: json['size'] as int,
      mimeType: json['mimeType'] as String? ?? 'image/webp',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'url': url,
    'thumbnailUrl': thumbnailUrl,
    'filename': filename,
    'size': size,
    'mimeType': mimeType,
  };

  /// Форматированный размер файла
  String get formattedSize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  String toString() => 'UploadedImage($id, $url)';
}

/// Exception для ошибок загрузки
class UploadException implements Exception {
  final String message;

  UploadException(this.message);

  @override
  String toString() => message;
}
