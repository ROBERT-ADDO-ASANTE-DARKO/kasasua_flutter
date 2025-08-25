import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  static final String _baseUrl = dotenv.get('API_URL');

  static Future<Map<String, dynamic>> transcribeAudio(dynamic audio) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/transcription/'),
      );

      if (audio is Uint8List) {
        // Web - send bytes
        request.files.add(http.MultipartFile.fromBytes(
          'audio_file',
          audio,
          filename: 'audio.wav',
        ));
      } else if (audio is String) {
        // Mobile/Desktop - send file
        request.files.add(await http.MultipartFile.fromPath(
          'audio_file',
          audio,
        ));
      }

      var response = await request.send();
      final responseData = await response.stream.bytesToString();

      print("RAW API RESPONSE: $responseData"); // Add this line

      final jsonResponse = json.decode(responseData);
      print("Parsed JSON: $jsonResponse"); // And this line

      return jsonResponse;
    } catch (e) {
      throw Exception('Failed to transcribe audio: $e');
    }
  }

  static Future<Map<String, dynamic>> translateText({
    required String text,
    required String targetLanguage,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/translation/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'text': text,
          'target_language': targetLanguage,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to translate text');
      }
    } catch (e) {
      throw Exception('Failed to translate text: $e');
    }
  }

  static Future<Map<String, dynamic>> generateAudio({
    required String text,
    required String languageCode,
  }) async {
    try {
      print('Sending TTS request: text="$text", language="$languageCode"');
      final response = await http.post(
        Uri.parse('$_baseUrl/tts/'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/octet-stream', // Important for binary response
        },
        body: json.encode({
          'text': text,
          'language': languageCode,
        }),
      );

      if (response.statusCode == 200) {
        return {
          'audio_bytes': response.bodyBytes,
          'mime_type': response.headers['content-type'] ?? 'audio/mpeg',
          'file_extension': _getFileExtension(response.headers['content-type']),
        };
      } else {
        throw Exception('Failed to generate audio: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Audio generation error: $e');
    }
  }

  static String _getFileExtension(String? contentType) {
    switch (contentType) {
      case 'audio/wav':
        return 'wav';
      case 'audio/mpeg':
        return 'mp3';
      default:
        return 'mp3'; // default fallback
    }
  }

  static Future<Map<String, dynamic>> extractTextFromImage(dynamic image) async {
    try {
      print('Starting OCR API request...'); // Debug
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/ocr/'),
      );

      if (image is Uint8List) {
        print('Sending image as bytes (web), size: ${image.length}'); // Debug
        // Web - send bytes
        request.files.add(http.MultipartFile.fromBytes(
          'image_file',
          image,
          filename: 'image.png',
        ));
      } else if (image is String) {
        print('Sending image as file path (mobile/desktop): $image'); // Debug
        // Mobile/Desktop - send file
        request.files.add(await http.MultipartFile.fromPath(
          'image_file',
          image,
        ));
      } else {
        throw Exception('Unsupported image data type: ${image.runtimeType}');
      }

      print('Sending OCR request to: ${request.url}'); // Debug
      var response = await request.send();
      print('OCR API response status: ${response.statusCode}'); // Debug
      
      final responseData = await response.stream.bytesToString();
      print('RAW OCR API RESPONSE: $responseData'); // Debug

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(responseData);
        print('Parsed OCR JSON: $jsonResponse'); // Debug
        
        // Additional debug: check what keys are available
        print('Available response keys: ${jsonResponse.keys.toList()}');
        
        return jsonResponse;
      } else {
        throw Exception('OCR API returned status ${response.statusCode}: $responseData');
      }
    } catch (e) {
      print('OCR API Error: $e'); // Debug
      throw Exception('Failed to extract text: $e');
    }
  }
}