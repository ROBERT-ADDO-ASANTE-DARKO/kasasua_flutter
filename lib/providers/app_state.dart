import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:kasasua_flutter/services/api_service.dart';
import 'dart:typed_data';

class AppState extends ChangeNotifier {
  String _transcribedText = '';
  String _translatedText = '';
  String _ocrText = '';
  String _translatedOcrText = '';
  bool _isLoading = false;
  String _selectedLanguage = 'en';
  List<String> _ocrLanguages = ['en'];
  Uint8List? _imageWithBoxes;
  Uint8List? _audioBytes;
  String? _audioMimeType;
  dynamic _uploadedAudioData; // To store uploaded audio (bytes or path)
  String? _uploadedAudioFileName; // To store the name of the uploaded file
  dynamic _uploadedImageData; // To store uploaded image (bytes or path)
  String? _uploadedImageFileName; // To store the name of the uploaded image file
  Uint8List? _ocrAudioBytes; // Separate audio for OCR translations
  String? _ocrAudioMimeType; // MIME type for OCR audio
  bool isDarkMode = false;

  // Getters
  String get transcribedText => _transcribedText;
  String get translatedText => _translatedText;
  String get ocrText => _ocrText;
  String get translatedOcrText => _translatedOcrText;
  bool get isLoading => _isLoading;
  String get selectedLanguage => _selectedLanguage;
  List<String> get ocrLanguages => _ocrLanguages;
  Uint8List? get imageWithBoxes => _imageWithBoxes;
  Uint8List? get audioBytes => _audioBytes;
  String? get audioMimeType => _audioMimeType;
  dynamic get uploadedAudioData => _uploadedAudioData;
  String? get uploadedAudioFileName => _uploadedAudioFileName;
  dynamic get uploadedImageData => _uploadedImageData;
  String? get uploadedImageFileName => _uploadedImageFileName;
  Uint8List? get ocrAudioBytes => _ocrAudioBytes;
  String? get ocrAudioMimeType => _ocrAudioMimeType;

  // Setters
  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setSelectedLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }

  void setOcrLanguages(List<String> languages) {
    _ocrLanguages = languages;
    notifyListeners();
  }

  // Setter for uploaded audio data
  void setUploadedAudio(dynamic data, String? fileName) {
    _uploadedAudioData = data;
    _uploadedAudioFileName = fileName;
    notifyListeners();
   }

  // Setter for uploaded image data
  void setUploadedImage(dynamic data, String? fileName) {
    _uploadedImageData = data;
    _uploadedImageFileName = fileName;
    notifyListeners();
  }

  void toggleTheme() {
    isDarkMode = !isDarkMode;
    notifyListeners();
  }

  Future<void> transcribeAudio(dynamic audio) async {
    _isLoading = true;
    _transcribedText = 'Processing...';
    notifyListeners();

    try {
      final response = await ApiService.transcribeAudio(audio);
      
      // Try different possible response formats
      _transcribedText = response['text'] ?? 
                        response['transcription'] ?? 
                        response['result'] ??
                        response['data']?['text'] ??
                        'No recognizable text field in response: ${response.toString()}';
      
      notifyListeners();
    } catch (e) {
      _transcribedText = 'Error: ${e.toString()}';
      notifyListeners();
    } finally {
      _isLoading = false; // Fixed: was setting to true instead of false
      notifyListeners();
    }
  }

  Future<void> translateText(String text) async {
    setLoading(true);
    try {
      final response = await ApiService.translateText(
        text: text,
        targetLanguage: _selectedLanguage,
      );
      _translatedText = response['translated_text'] ?? '';
      notifyListeners();
    } catch (e) {
      debugPrint('Error translating text: $e');
      _translatedText = 'Error: ${e.toString()}';
    } finally {
      setLoading(false);
    }
  }

  Future<void> generateAudio(String text, String languageCode) async {
    _isLoading = true;
    _audioBytes = null; // Clear previous audio
    notifyListeners();

    try {
      final response = await ApiService.generateAudio(
        text: text,
        languageCode: languageCode,
      );

      _audioBytes = response['audio_bytes'];
      _audioMimeType = response['mime_type'];
    } catch (e) {
      debugPrint('Audio generation error: $e');
      _translatedText = '$_translatedText\n(Audio generation failed)';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> generateAudioFromOcr(String text, String languageCode) async {
    _isLoading = true;
    _ocrAudioBytes = null; // Clear previous OCR audio
    notifyListeners();

    try {
      final response = await ApiService.generateAudio(
        text: text,
        languageCode: languageCode,
      );

      _ocrAudioBytes = response['audio_bytes'];
      _ocrAudioMimeType = response['mime_type'];
    } catch (e) {
      debugPrint('OCR audio generation error: $e');
      _translatedOcrText = '$_translatedOcrText\n(Audio generation failed)';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> extractTextFromImage(dynamic image) async {
    setLoading(true);
    try {
      final response = await ApiService.extractTextFromImage(image);
      
      // Debug logging
      print("Full OCR API Response: $response");
      
      // Try different possible response formats (similar to transcription)
      _ocrText = response['extracted_text'] ?? 
                response['text'] ?? 
                response['result'] ??
                response['data']?['text'] ??
                response['data']?['extracted_text'] ??
                '';
      
      print("Extracted OCR text: '$_ocrText'");
      
      // Handle image with boxes
      _imageWithBoxes = response['image_with_boxes'] != null 
          ? base64Decode(response['image_with_boxes'])
          : null;
      
      // If still empty, log the available keys
      if (_ocrText.isEmpty) {
        print("Available response keys: ${response.keys.toList()}");
        _ocrText = 'No text found. API response keys: ${response.keys.toList()}';
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error extracting text: $e');
      _ocrText = 'Error: ${e.toString()}';
      notifyListeners();
    } finally {
      setLoading(false);
    }
  }

  Future<void> translateOcrText() async {
    setLoading(true);
    try {
      final response = await ApiService.translateText(
        text: _ocrText,
        targetLanguage: _selectedLanguage,
      );
      _translatedOcrText = response['translated_text'] ?? '';
      notifyListeners();
    } catch (e) {
      debugPrint('Error translating OCR text: $e');
      _translatedOcrText = 'Error: ${e.toString()}';
    } finally {
      setLoading(false);
    }
  }

  // Setters for clearing/updating fields from UI
  set transcribedText(String value) {
    _transcribedText = value;
    notifyListeners();
  }

  set translatedText(String value) {
    _translatedText = value;
    notifyListeners();
  }

  set audioBytes(Uint8List? value) {
    _audioBytes = value;
    notifyListeners();
  }

  set audioMimeType(String? value) {
    _audioMimeType = value;
    notifyListeners();
  }

  set ocrText(String value) {
    _ocrText = value;
    notifyListeners();
  }

  set translatedOcrText(String value) {
    _translatedOcrText = value;
    notifyListeners();
  }

  set imageWithBoxes(Uint8List? value) {
    _imageWithBoxes = value;
    notifyListeners();
  }
}