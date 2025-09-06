import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

// part01 for basic speech to text

class VoicePage extends StatefulWidget {
  @override
  _VoicePageState createState() => _VoicePageState();
}

class _VoicePageState extends State<VoicePage> {
  SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  bool _isListening = false;
  String _recognizedText = 'Press the microphone to start speaking...';
  double _confidenceLevel = 0.0;
  String _lastWords = '';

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
      },
      onStatus: (status) {
        print('Speech recognition status: $status');
      },
    );
    setState(() {});
  }

  /// Start listening for speech
  void _startListening() async {
    if (!_speechEnabled) {
      _showErrorDialog('Speech recognition not available');
      return;
    }

    setState(() {
      _isListening = true;
      _recognizedText = '';
      _lastWords = '';
    });

    await _speechToText.listen(
      onResult: _onSpeechResult,
      listenFor: Duration(hours: 1), // Listen for a very long time
      pauseFor: Duration(
          minutes:
              30), // Allow very long pauses - user can pause for 30 minutes
      partialResults: true,
      localeId: 'en_US',
      cancelOnError: true,
    );
  }

  /// Listen continuously until stop is pressed
  void _listenContinuously() async {
    // This method is no longer needed - we use one long session instead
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
          title: Text('Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Voice Recognition'),
        backgroundColor: Colors.green[100],
        actions: [
          IconButton(
            onPressed: _clearText,
            icon: Icon(Icons.clear),
            tooltip: 'Clear text',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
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
                    _isListening ? 'Listening...' : 'Not listening',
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
                    Text('Confidence: '),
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
                            ? 'Listening... Speak now!'
                            : 'Press the microphone to start speaking...')
                        : _recognizedText,
                    style: TextStyle(
                      fontSize: 18,
                      height: 1.5,
                      color: _recognizedText.isEmpty
                          ? Colors.grey[600]
                          : Colors.black87,
                    ),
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
                  label: Text(_isListening ? 'Stop' : 'Start'),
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
                      ? 'Voice recognition is active. You can pause for as long as you want - up to 30 minutes!'
                      : 'Tap the microphone to start continuous listening')
                  : 'Speech not available',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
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
