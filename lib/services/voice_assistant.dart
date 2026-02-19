import 'package:speech_to_text/speech_to_text.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VoiceAssistant {
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  GenerativeModel? _model;
  
  // Callback for when a command is recognized
  Function(String command)? onActionRecognized;

  VoiceAssistant() {
    _initSpeech();
    _initGemini();
  }

  Future<void> _initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
  }

  Future<void> _initGemini() async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('gemini_api_key');
    
    if (apiKey != null && apiKey.isNotEmpty) {
      _model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
    }
  }

  void startListening() async {
    if (!_speechEnabled) return;

    await _speechToText.listen(
      onResult: (result) {
        if (result.finalResult) {
          _processSpeech(result.recognizedWords.toLowerCase());
        }
      },
    );
  }

  void stopListening() async {
    await _speechToText.stop();
  }

  void _processSpeech(String words) async {
    print("Recognized: $words");

    if (words.contains("pick up") || words.contains("answer")) {
      onActionRecognized?.call("PICKUP");
    } else if (words.contains("mute") || words.contains("silent")) {
      onActionRecognized?.call("MUTE");
    } else if (words.contains("cut") || words.contains("reject") || words.contains("hang up")) {
      onActionRecognized?.call("REJECT");
    } else if (words.contains("send busy message") || words.contains("busy")) {
      onActionRecognized?.call("SEND_BUSY_SMS");
    } else if (words.contains("who") && words.contains("calling")) {
      onActionRecognized?.call("REPEAT_NAME");
    } else {
      // Use Gemini for complex queries if available
      _queryGemini(words);
    }
  }

  Future<void> _queryGemini(String prompt) async {
    if (_model == null) return;

    try {
      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);
      print("Gemini response: ${response.text}");
      // In a real app, we'd announce this response back via TTS
    } catch (e) {
      print("Error calling Gemini: $e");
    }
  }
}
