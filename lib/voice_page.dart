import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

class VoicePage extends StatefulWidget {
  @override
  _VoicePageState createState() => _VoicePageState();
}

class _VoicePageState extends State<VoicePage> {
  SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  bool _isListening = false;
  String _recognizedText = 'دکمه میکروفون را برای شروع صحبت فشار دهید...';
  double _confidenceLevel = 0.0;
  String _lastWords = '';
  List<LocaleName> _availableLocales = [];
  String _selectedLocale = 'fa_IR'; // Persian as default

  // Language options
  final Map<String, String> _languageOptions = {
    'fa_IR': 'فارسی',
    'en_US': 'English',
  };

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  /// Initialize the speech to text plugin
  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize(
      onError: (error) {
        print('Speech recognition error: ${error.errorMsg}');
        _showErrorDialog('خطا در تشخیص گفتار: ${error.errorMsg}');
      },
      onStatus: (status) {
        print('Speech recognition status: $status');
      },
    );

    if (_speechEnabled) {
      _availableLocales = await _speechToText.locales();
      print(
          'Available locales: ${_availableLocales.map((l) => l.localeId).toList()}');
    }

    setState(() {});
  }

  /// Start listening for speech
  void _startListening() async {
    if (!_speechEnabled) {
      _showErrorDialog('تشخیص گفتار در دسترس نیست');
      return;
    }

    setState(() {
      _isListening = true;
      _recognizedText = '';
      _lastWords = '';
    });

    await _speechToText.listen(
      onResult: _onSpeechResult,
      listenFor: Duration(seconds: 180), // Listen for a very long time
      pauseFor: Duration(seconds: 60), // Allow very long pauses
      partialResults: true,
      localeId: _selectedLocale, // Use selected language
      cancelOnError: true,
    );
  }

  /// Stop listening for speech
  void _stopListening() async {
    setState(() {
      _isListening = false;
    });

    await _speechToText.stop();
  }

  /// Handle speech recognition results
  void _onSpeechResult(SpeechRecognitionResult result) {
    if (!_isListening) return;

    setState(() {
      _confidenceLevel = result.confidence;

      if (result.recognizedWords.isNotEmpty) {
        // Always append new words sequentially
        if (_recognizedText.isEmpty) {
          _recognizedText = result.recognizedWords;
        } else {
          // Check if this is completely new content or an update to existing
          if (!_recognizedText.endsWith(result.recognizedWords)) {
            // Find the part that's new
            String newPart = result.recognizedWords;

            // If the result contains previously recognized text, extract only the new part
            if (_lastWords.isNotEmpty &&
                result.recognizedWords.startsWith(_lastWords)) {
              newPart =
                  result.recognizedWords.substring(_lastWords.length).trim();
            }

            if (newPart.isNotEmpty) {
              // Add space if needed
              if (!_recognizedText.endsWith(' ') && !newPart.startsWith(' ')) {
                _recognizedText += ' ';
              }
              _recognizedText += newPart;
            }
          }
        }

        // Store the current result as last words for comparison
        _lastWords = result.recognizedWords;
      }
    });
  }

  /// Clear the recognized text
  void _clearText() {
    setState(() {
      _recognizedText = '';
      _lastWords = '';
      _confidenceLevel = 0.0;
    });
  }

  /// Show error dialog
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('خطا'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('تأیید'),
            ),
          ],
        );
      },
    );
  }

  /// Show language selection dialog
  void _showLanguageSelectionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('انتخاب زبان'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _languageOptions.entries.map((entry) {
              return RadioListTile<String>(
                title: Text(entry.value),
                value: entry.key,
                groupValue: _selectedLocale,
                onChanged: (String? value) {
                  if (value != null) {
                    setState(() {
                      _selectedLocale = value;
                      // Update placeholder text based on language
                      if (value == 'fa_IR') {
                        _recognizedText = _recognizedText.isEmpty
                            ? 'دکمه میکروفون را برای شروع صحبت فشار دهید...'
                            : _recognizedText;
                      } else {
                        _recognizedText = _recognizedText.isEmpty
                            ? 'Press the microphone to start speaking...'
                            : _recognizedText;
                      }
                    });
                    Navigator.of(context).pop();
                  }
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('بستن'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isPersian = _selectedLocale == 'fa_IR';

    return Scaffold(
      appBar: AppBar(
        title: Text(isPersian ? 'تشخیص گفتار' : 'Voice Recognition'),
        backgroundColor: Colors.green[100],
        actions: [
          IconButton(
            onPressed: _showLanguageSelectionDialog,
            icon: Icon(Icons.language),
            tooltip: isPersian ? 'انتخاب زبان' : 'Select Language',
          ),
          IconButton(
            onPressed: _clearText,
            icon: Icon(Icons.clear),
            tooltip: isPersian ? 'پاک کردن متن' : 'Clear text',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Language indicator
            Container(
              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.language, color: Colors.blue[700]),
                  SizedBox(width: 8),
                  Text(
                    '${isPersian ? 'زبان فعلی:' : 'Current Language:'} ${_languageOptions[_selectedLocale]}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.blue[700],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // Status indicator
            Container(
              padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              decoration: BoxDecoration(
                color: _isListening ? Colors.green[100] : Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _isListening ? Colors.green : Colors.grey,
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isListening ? Icons.mic : Icons.mic_off,
                    color: _isListening ? Colors.green : Colors.grey,
                  ),
                  SizedBox(width: 10),
                  Text(
                    _isListening
                        ? (isPersian ? 'در حال گوش دادن...' : 'Listening...')
                        : (isPersian ? 'گوش نمی‌دهد' : 'Not listening'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color:
                          _isListening ? Colors.green[800] : Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // Confidence level indicator
            if (_confidenceLevel > 0)
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Text(isPersian ? 'اعتماد: ' : 'Confidence: '),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: _confidenceLevel,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _confidenceLevel > 0.7
                              ? Colors.green
                              : _confidenceLevel > 0.4
                                  ? Colors.orange
                                  : Colors.red,
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Text('${(_confidenceLevel * 100).toInt()}%'),
                  ],
                ),
              ),

            SizedBox(height: 20),

            // Recognized text display
            Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _recognizedText.isEmpty
                        ? (_isListening
                            ? (isPersian
                                ? 'گوش می‌دهم... حالا صحبت کنید!'
                                : 'Listening... Speak now!')
                            : (isPersian
                                ? 'دکمه میکروفون را برای شروع صحبت فشار دهید...'
                                : 'Press the microphone to start speaking...'))
                        : _recognizedText,
                    style: TextStyle(
                      fontSize: 18,
                      height: 1.5,
                      color: _recognizedText.isEmpty
                          ? Colors.grey[600]
                          : Colors.black87,
                    ),
                    textAlign: isPersian ? TextAlign.right : TextAlign.left,
                    textDirection:
                        isPersian ? TextDirection.rtl : TextDirection.ltr,
                  ),
                ),
              ),
            ),

            SizedBox(height: 20),

            // Control buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Start/Stop recording button
                ElevatedButton.icon(
                  onPressed: _speechEnabled
                      ? (_isListening ? _stopListening : _startListening)
                      : null,
                  icon: Icon(_isListening ? Icons.stop : Icons.mic),
                  label: Text(_isListening
                      ? (isPersian ? 'توقف' : 'Stop')
                      : (isPersian ? 'شروع' : 'Start')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isListening ? Colors.red : Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    textStyle: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),

            SizedBox(height: 10),

            // Additional info text
            Text(
              _speechEnabled
                  ? (_isListening
                      ? (isPersian
                          ? 'تشخیص گفتار فعال است. می‌توانید تا ۳۰ دقیقه مکث کنید!'
                          : 'Voice recognition is active. You can pause for as long as you want - up to 30 minutes!')
                      : (isPersian
                          ? 'دکمه میکروفون را برای شروع گوش دادن مداوم لمس کنید'
                          : 'Tap the microphone to start continuous listening'))
                  : (isPersian
                      ? 'گفتار در دسترس نیست'
                      : 'Speech not available'),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
              textDirection: isPersian ? TextDirection.rtl : TextDirection.ltr,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _speechToText.cancel();
    super.dispose();
  }
}
