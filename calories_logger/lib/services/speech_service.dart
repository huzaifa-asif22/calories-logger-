import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;

  Future<bool> initialize() async {
    if (_isInitialized) return true;

    final permission = await Permission.microphone.request();
    if (!permission.isGranted) {
      throw Exception('Microphone permission not granted');
    }

    _isInitialized = await _speechToText.initialize();
    return _isInitialized;
  }

  Future<void> startListening({
    required Function(String) onResult,
    Function()? onListening,
    Function()? onComplete,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (onListening != null) onListening();

    await _speechToText.listen(
      onResult: (result) {
        if (result.finalResult) {
          onResult(result.recognizedWords);
          if (onComplete != null) onComplete();
        }
      },
    );
  }

  void stopListening() {
    _speechToText.stop();
  }

  bool get isListening => _speechToText.isListening;
}