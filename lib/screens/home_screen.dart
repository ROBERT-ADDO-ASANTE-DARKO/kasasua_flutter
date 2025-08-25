import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kasasua_flutter/audio_player/audio_player_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:universal_html/html.dart' as html;
import 'package:flutter_animate/flutter_animate.dart'; // Add this package for simple animations
import '../providers/app_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Animate(
            effects: [FadeEffect(duration: 600.ms), ScaleEffect(duration: 600.ms, begin: Offset(0.8, 0.8), end: Offset(1.0, 1.0))],
            child: const Text('🌍 Polyglot'),
          ),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.mic)), 
              Tab(icon: Icon(Icons.image)), 
              Tab(icon: Icon(Icons.help)),
            ],
          ),
          actions: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
              child: IconButton(
                key: ValueKey(appState.isDarkMode),
                icon: Icon(appState.isDarkMode ? Icons.dark_mode : Icons.light_mode),
                onPressed: () {
                  context.read<AppState>().toggleTheme();
                },
              ),
            ),
          ],
        ),
        drawer: _buildDrawer(context),
        body: Stack(
          children: [
            TabBarView(
              children: [
                FadeInTab(child: _AudioTab()),
                FadeInTab(child: _OcrTab()),
                FadeInTab(child: _HelpTab()),
              ],
            ),
            if (appState.isLoading)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    final languageNames = {
      'en': 'English', 'es': 'Spanish', 'fr': 'French', 
      'de': 'German', 'zh': 'Chinese', 'ja': 'Japanese',
      'ko': 'Korean', 'ar': 'Arabic', 'hi': 'Hindi', 'ak': 'Akan',
      'af': 'Afrikaans', 'am': 'Amharic', 'az': 'Azerbaijani',
      'be': 'Belarusian', 'bg': 'Bulgarian', 'bn': 'Bengali',
      'ca': 'Catalan', 'cs': 'Czech', 'da': 'Danish',
      'el': 'Greek', 'et': 'Estonian', 'fi': 'Finnish',
      'hu': 'Hungarian', 'id': 'Indonesian', 'it': 'Italian',
      'lt': 'Lithuanian', 'lv': 'Latvian', 'mk': 'Macedonian',
      'ms': 'Malay', 'nb': 'Norwegian Bokmål', 'nl': 'Dutch',
      'pl': 'Polish', 'pt': 'Portuguese', 'ro': 'Romanian',
      'ru': 'Russian', 'sk': 'Slovak', 'sl': 'Slovenian',
      'sv': 'Swedish', 'th': 'Thai', 'tr': 'Turkish',
      'uk': 'Ukrainian', 'vi': 'Vietnamese', 'zh-Hant': 'Chinese (Traditional)',
      'zu': 'Zulu', 'xh': 'Xhosa', 'sw': 'Swahili',
      'yo': 'Yoruba', 'ig': 'Igbo', 'ha': 'Hausa',
      'pa': 'Punjabi', 'gu': 'Gujarati', 'ta': 'Tamil',
      'te': 'Telugu', 'ml': 'Malayalam', 'kn': 'Kannada'
    };

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.blue,
            ),
            child: Text(
              'Settings',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
              ),
            ),
          ),
          ExpansionTile(
            title: const Text('Translation Settings'),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: DropdownButtonFormField<String>(
                  value: appState.selectedLanguage,
                  items: languageNames.entries.map((entry) {
                    return DropdownMenuItem<String>(
                      value: entry.key,
                      child: Text('${entry.value} (${entry.key})'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      appState.setSelectedLanguage(value);
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Target Language',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          ExpansionTile(
            title: const Text('OCR Settings'),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: MultiSelectChip(
                  items: languageNames.entries.map((entry) => entry.key).toList(),
                  selectedItems: appState.ocrLanguages,
                  onSelectionChanged: (selected) {
                    appState.setOcrLanguages(selected);
                  },
                  itemLabel: (item) => languageNames[item] ?? item,
                ),
              ),
            ],
          ),
          const AboutListTile(
            icon: Icon(Icons.info),
            applicationName: 'Polyglot',
            applicationVersion: '1.0.0',
            applicationLegalese: '© 2025 Polyglot',
            aboutBoxChildren: [
              Text('Your all-in-one solution for transcription, translation, and text extraction'),
            ],
          ),
        ],
      ),
    );
  }
}

class MultiSelectChip extends StatefulWidget {
  final List<String> items;
  final List<String> selectedItems;
  final Function(List<String>) onSelectionChanged;
  final String Function(String) itemLabel;

  const MultiSelectChip({
    super.key,
    required this.items,
    required this.selectedItems,
    required this.onSelectionChanged,
    required this.itemLabel,
  });

  @override
  State<MultiSelectChip> createState() => _MultiSelectChipState();
}

class _MultiSelectChipState extends State<MultiSelectChip> {
  List<String> selectedItems = [];

  @override
  void initState() {
    super.initState();
    selectedItems = widget.selectedItems;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0,
      children: widget.items.map((item) {
        return ChoiceChip(
          label: Text(widget.itemLabel(item)),
          selected: selectedItems.contains(item),
          onSelected: (selected) {
            setState(() {
              if (selected) {
                selectedItems.add(item);
              } else {
                selectedItems.remove(item);
              }
              widget.onSelectionChanged(selectedItems);
            });
          },
        );
      }).toList(),
    );
  }
}

class _AudioTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            shadowColor: Colors.blueAccent.withOpacity(0.2),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Animate(
                    effects: [FadeEffect(duration: 600.ms), SlideEffect(begin: Offset(0, -0.2), end: Offset.zero)],
                    child: const Text(
                      'Upload Audio',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Supported formats: WAV, MP3, M4A'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.upload),
                    label: const Text('Select Audio File'),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 4,
                    ),
                    onPressed: () async {
                      print("Upload button pressed"); // Debug 1
                      
                      final result = await FilePicker.platform.pickFiles(
                        type: FileType.audio,
                      );
                      print("File picker result: $result"); // Debug 2
                      
                      if (result != null) {
                        try {
                          // Clear previous results when uploading a new file
                          appState.transcribedText = '';
                          appState.translatedText = '';
                          appState.audioBytes = null;
                          appState.audioMimeType = null;
                          
                          if (kIsWeb) {
                            final fileBytes = result.files.single.bytes;
                            final fileName = result.files.single.name;
                            print("Web file bytes length: ${fileBytes?.length}"); // Debug 3
                            if (fileBytes != null) {
                              // Store the uploaded audio without transcribing
                              appState.setUploadedAudio(fileBytes, fileName);
                              print("Audio file stored for web.");
                            }
                          } else {
                            final filePath = result.files.single.path;
                            final fileName = result.files.single.name;
                            print("Mobile file path: $filePath"); // Debug 3
                            if (filePath != null) {
                              // Store the uploaded audio without transcribing
                              appState.setUploadedAudio(filePath, fileName);
                              print("Audio file stored for mobile/desktop.");
                            }
                          }
                        } catch (e) {
                          print("Error during upload: $e"); // Debug 6
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Error: ${e.toString()}")),
                          );
                        }
                      }
                    },
                  ),
                  // Display uploaded file controls
                  if (appState.uploadedAudioData != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.audiotrack, 
                                  color: Theme.of(context).colorScheme.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'File: ${appState.uploadedAudioFileName ?? 'Unknown'}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Audio player widget
                          AudioPlayerWidget(
                            audioData: appState.uploadedAudioData,
                            mimeType: appState.uploadedAudioFileName?.endsWith('.mp3') == true 
                                ? 'audio/mpeg' 
                                : 'audio/wav',
                          ),
                          const SizedBox(height: 12),
                          // Transcribe button
                          Center(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.transcribe),
                              label: const Text('Transcribe Audio'),
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)
                                ),
                                elevation: 4,
                              ),
                              onPressed: appState.isLoading
                                  ? null // Disable button while loading
                                  : () async {
                                      print("Transcribe button pressed.");
                                      await appState.transcribeAudio(appState.uploadedAudioData);
                                      print("Transcription process initiated.");
                                    },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            shadowColor: Colors.blueAccent.withOpacity(0.2),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Animate(
                    effects: [FadeEffect(duration: 600.ms), SlideEffect(begin: Offset(0, -0.2), end: Offset.zero)],
                    child: const Text(
                      'Results',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DefaultTabController(
                    length: 3,
                    child: Column(
                      children: [
                        const TabBar(
                          tabs: [
                            Tab(text: 'Transcription'),
                            Tab(text: 'Translation'),
                            Tab(text: 'Audio Output'),
                          ],
                        ),
                        SizedBox(
                          height: 300,
                          child: TabBarView(
                            children: [
                              _buildTranscriptionTab(context),
                              _buildTranslationTab(context),
                              _buildAudioOutputTab(context),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranscriptionTab(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Expanded(
            child: TextField(
              controller: TextEditingController(text: appState.transcribedText),
              maxLines: null,
              expands: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Original Text',
                hintText: 'Transcribed text will appear here',
              ),
              readOnly: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranslationTab(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          if (appState.transcribedText.isNotEmpty)
            ElevatedButton(
              onPressed: () => appState.translateText(appState.transcribedText),
              child: const Text('Translate Text'),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: TextField(
              controller: TextEditingController(text: appState.translatedText),
              maxLines: null,
              expands: true,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: 'Translated Text',
                hintText: 'Translated text will appear here',
              ),
              readOnly: true,
            ),
          ),
        ],
      ),
    );
  }

  // In your audio output tab/widget:
  Widget _buildAudioOutputTab(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Column(
      children: [
        if (appState.translatedText.isNotEmpty)
          Column(
            children: [
              ElevatedButton(
                onPressed: () async {
                  await appState.generateAudio(
                    appState.translatedText,
                    appState.selectedLanguage,
                  );
                },
                child: const Text('Generate Audio'),
              ),
              const SizedBox(height: 16),
              if (appState.audioBytes != null)
                Column(
                  children: [
                    AudioPlayerWidget(
                      audioData: appState.audioBytes!,
                      mimeType: appState.audioMimeType,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        _downloadAudio(
                          appState.audioBytes!,
                          appState.selectedLanguage,
                          appState.audioMimeType,
                        );
                      },
                      child: const Text('Download Audio'),
                    ),
                  ],
                ),
            ],
          )
        else
          const Text('Translate text first to generate audio'),
      ],
    );
  }

  void _downloadAudio(Uint8List bytes, String language, String? mimeType) async {
    final ext = mimeType == 'audio/wav' ? 'wav' : 'mp3';
    final filename = 'audio_$language.$ext';
    
    // For web:
    if (kIsWeb) {
      final blob = html.Blob([bytes], mimeType);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', filename)
        ..click();
      html.Url.revokeObjectUrl(url);
    } 
    // For mobile/desktop
    else {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$filename');
      await file.writeAsBytes(bytes);
      
      // Use a package like 'share_plus' for better sharing experience
      await Share.shareXFiles([XFile(file.path)]);
    }
  }
}

class FadeInTab extends StatelessWidget {
  final Widget child;
  const FadeInTab({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return Animate(
      effects: [FadeEffect(duration: 500.ms)],
      child: child,
    );
  }
}

class _OcrTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            shadowColor: Colors.tealAccent.withOpacity(0.2),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Animate(
                    effects: [FadeEffect(duration: 600.ms), SlideEffect(begin: Offset(0, -0.2), end: Offset.zero)],
                    child: const Text(
                      'Upload Image',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Supported formats: JPG, PNG, JPEG'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.upload),
                    label: const Text('Select Image File'),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 4,
                    ),
                    onPressed: () async {
                      final result = await FilePicker.platform.pickFiles(
                        type: FileType.image,
                      );
                      if (result != null) {
                        try {
                          // Clear previous results when uploading a new image
                          appState.ocrText = '';
                          appState.translatedOcrText = '';
                          appState.imageWithBoxes = null;
                          
                          if (kIsWeb) {
                            final fileBytes = result.files.single.bytes;
                            final fileName = result.files.single.name;
                            if (fileBytes != null) {
                              // Store the uploaded image without extracting text yet
                              appState.setUploadedImage(fileBytes, fileName);
                              print("Image file stored for web.");
                            }
                          } else {
                            final filePath = result.files.single.path;
                            final fileName = result.files.single.name;
                            if (filePath != null) {
                              // Store the uploaded image without extracting text yet
                              appState.setUploadedImage(filePath, fileName);
                              print("Image file stored for mobile/desktop.");
                            }
                          }
                        } catch (e) {
                          print("Error during image upload: $e");
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Error: ${e.toString()}")),
                          );
                        }
                      }
                    },
                  ),
                  // Display uploaded image and extract text button
                  if (appState.uploadedImageData != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.image, 
                                  color: Theme.of(context).colorScheme.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'File: ${appState.uploadedImageFileName ?? 'Unknown'}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Image preview
                          Center(
                            child: Container(
                              constraints: const BoxConstraints(
                                maxHeight: 200,
                                maxWidth: 300,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: appState.uploadedImageData is Uint8List
                                    ? Image.memory(
                                        appState.uploadedImageData as Uint8List,
                                        fit: BoxFit.contain,
                                      )
                                    : appState.uploadedImageData is String
                                        ? Image.file(
                                            File(appState.uploadedImageData as String),
                                            fit: BoxFit.contain,
                                          )
                                        : const Icon(Icons.image_not_supported),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Extract text button
                          Center(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.text_fields),
                              label: const Text('Extract Text from Image'),
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)
                                ),
                                elevation: 4,
                              ),
                              onPressed: appState.isLoading
                                  ? null // Disable button while loading
                                  : () async {
                                      print("Extract text button pressed.");
                                      print("Image data type: ${appState.uploadedImageData.runtimeType}");
                                      print("Image data null: ${appState.uploadedImageData == null}");
                                      
                                      if (appState.uploadedImageData != null) {
                                        await appState.extractTextFromImage(appState.uploadedImageData);
                                        print("OCR process completed.");
                                        print("Extracted text length: ${appState.ocrText.length}");
                                      } else {
                                        print("No image data available for OCR");
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text("No image data available for OCR")),
                                        );
                                      }
                                    },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            shadowColor: Colors.tealAccent.withOpacity(0.2),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Animate(
                    effects: [FadeEffect(duration: 600.ms), SlideEffect(begin: Offset(0, -0.2), end: Offset.zero)],
                    child: const Text(
                      'Results',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DefaultTabController(
                    length: 4,
                    child: Column(
                      children: [
                        const TabBar(
                          tabs: [
                            Tab(text: 'Extracted Text'),
                            Tab(text: 'Text Detection'),
                            Tab(text: 'Translation'),
                            Tab(text: 'Audio Output'),
                          ],
                        ),
                        SizedBox(
                          height: 300,
                          child: TabBarView(
                            children: [
                              _buildExtractedTextTab(context),
                              _buildTextDetectionTab(context),
                              _buildOcrTranslationTab(context),
                              _buildOcrAudioOutputTab(context),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExtractedTextTab(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (appState.ocrText.isNotEmpty)
            Text(
              'Extracted Text (${appState.ocrText.length} characters):',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).colorScheme.outline),
                borderRadius: BorderRadius.circular(4),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  appState.ocrText.isEmpty && !appState.isLoading
                      ? 'No text extracted yet. Upload an image and click "Extract Text from Image" to begin.'
                      : appState.ocrText,
                  style: appState.ocrText.isEmpty && !appState.isLoading
                      ? const TextStyle(fontStyle: FontStyle.italic)
                      : Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ),
          // Debug information (remove in production)
          if (kDebugMode && appState.ocrText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Debug: Text length: ${appState.ocrText.length}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextDetectionTab(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Center(
      child: appState.imageWithBoxes != null
          ? Image.memory(appState.imageWithBoxes!)
          : const Text('Text detection visualization will appear here'),
    );
  }

  Widget _buildOcrTranslationTab(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          if (appState.ocrText.isNotEmpty)
            ElevatedButton(
              onPressed: () => appState.translateOcrText(),
              child: const Text('Translate Extracted Text'),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: TextField(
              controller: TextEditingController(text: appState.translatedOcrText),
              maxLines: null,
              expands: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Translated Text',
                hintText: 'Translated text will appear here',
              ),
              readOnly: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOcrAudioOutputTab(BuildContext context) {
    // Implement audio output functionality here
    return const Center(
      child: Text('Audio output will be available after translation'),
    );
  }
}

class _HelpTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            shadowColor: Colors.purpleAccent.withOpacity(0.2),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Animate(
                    effects: [FadeEffect(duration: 600.ms), SlideEffect(begin: Offset(0, -0.2), end: Offset.zero)],
                    child: const Text(
                      'Getting Started',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Welcome to Polyglot! This app helps you break language barriers with AI-powered transcription, translation, and OCR capabilities.\n\n'
                    'Quick Start Guide:\n'
                    '1. Choose a feature from the navigation bar (Audio Transcription or Image OCR)\n'
                    '2. Upload your file (audio or image)\n'
                    '3. Process the file (transcribe or extract text)\n'
                    '4. Translate the extracted text to your target language\n'
                    '5. Generate and download speech from the translated text\n\n'
                    'For best results, use clear audio recordings and high-quality images with legible text.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Audio Transcription Tips',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Supported formats: WAV, MP3, M4A\n'
                          'Best audio quality: Clear speech, minimal background noise\n'
                          'Recommended duration: 5 seconds to 10 minutes\n'
                          'Languages: Multiple languages supported\n\n'
                          'Troubleshooting:\n'
                          '- If transcription is inaccurate, try reducing background noise\n'
                          '- For long files, allow extra processing time\n'
                          '- If you encounter errors, try a different audio format',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Image OCR Tips',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Supported formats: JPG, PNG, JPEG\n'
                          'Best image quality: High resolution, good lighting, clear contrast\n'
                          'OCR languages: Select appropriate language(s) for your text\n'
                          'Text styles: Works with printed text and some handwriting\n\n'
                          'Troubleshooting:\n'
                          '- If text detection fails, try improving image contrast\n'
                          '- For complex layouts, results may vary\n'
                          '- Multi-language documents may require multiple language selections',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Frequently Asked Questions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ExpansionTile(
                    title: const Text('What languages are supported for translation?'),
                    children: const [
                      Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('Polyglot supports translation to and from over 100 languages.'),
                      ),
                    ],
                  ),
                  ExpansionTile(
                    title: const Text('How accurate is the audio transcription?'),
                    children: const [
                      Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('The app provides good accuracy for clear speech. Performance may vary with accents, background noise, and audio quality.'),
                      ),
                    ],
                  ),
                  ExpansionTile(
                    title: const Text('Can I process handwritten text?'),
                    children: const [
                      Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('Yes, it can detect some handwritten text, but performance is best with printed text.'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}