import 'dart:convert';
import 'package:dio/dio.dart' as dio_client;
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import '../network/dio_client.dart';
import '../config/api_endpoints.dart';
import 'package:spurgo/core/utils/local_photo.dart';

// Calls the backend (/ai/analyze-part), which holds the Gemini key. The key must never ship in the app.
class GeminiApiService extends GetxService {
  dio_client.Dio get _dio => Get.find<DioClient>().dio;

  Future<Map<String, dynamic>?> analyzePartImage(String filePath) async {
    try {
      if (!isLocalPhoto(filePath)) return null;

      final bytes = await XFile(filePath).readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await _dio.post(
        ApiEndpoints.aiAnalyzePart,
        data: {'imageBase64': base64Image, 'mimeType': 'image/jpeg'},
        options: dio_client.Options(receiveTimeout: const Duration(seconds: 90)),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      throw GeminiException('AI returned an empty response', statusCode: response.statusCode);
    } on dio_client.DioException catch (e) {
      print('Gemini API Error in analyzePartImage: DioException [${e.type}] - ${e.message} - Error: ${e.error}');
      print('Google API Error Data: ${e.response?.data}');
      throw GeminiException('Failed to contact Gemini AI. Status: ${e.response?.statusCode}', statusCode: e.response?.statusCode);
    } catch (e) {
      print('Gemini API Error in analyzePartImage: $e');
      throw GeminiException('Failed to contact Gemini AI. Please check your internet connection.');
    }
  }

}

class GeminiException implements Exception {
  final String message;
  final int? statusCode;

  GeminiException(this.message, {this.statusCode});

  @override
  String toString() => 'GeminiException: $message (Status: $statusCode)';
}
