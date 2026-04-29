import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceService {
  static final stt.SpeechToText _speech = stt.SpeechToText();

  static Future<String?> listen() async {
    bool available = await _speech.initialize();
    if (!available) return null;

    await _speech.listen(onResult: (result) {});
    await Future.delayed(const Duration(seconds: 5));
    await _speech.stop();

    return _speech.lastRecognizedWords;
  }
}
