import 'package:speech_to_text/speech_to_text.dart';
import '../l10n/app_strings.dart';
import '../models/wheelchair_state.dart';

/// Parses Arabic (Egyptian + MSA) and English voice transcripts into SANAD commands.
/// STOP is always checked first for safety.
MovementDirection? parseVoiceCommand(String transcript) {
  final normalized = transcript
      .trim()
      .toLowerCase()
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه');

  if (normalized.isEmpty) return null;

  const stopKeywords = [
    'قف',
    'وقف',
    'توقف',
    'اوقف',
    'ستوب',
    'استوب',
    'كفايه',
    'فرامل',
    'طوارئ',
    'stop',
    'halt',
    'brake',
    'freeze',
    'cancel',
  ];
  for (final word in stopKeywords) {
    if (normalized.contains(word)) return MovementDirection.stop;
  }

  const forwardKeywords = [
    'امام',
    'قدام',
    'امشي',
    'اطلع',
    'تقدم',
    'forward',
    'ahead',
    'straight',
    'front',
    'go',
  ];
  for (final word in forwardKeywords) {
    if (normalized.contains(word)) return MovementDirection.forward;
  }

  const backwardKeywords = [
    'خلف',
    'ورا',
    'ارجع',
    'رجوع',
    'تراجع',
    'backward',
    'back',
    'reverse',
    'rear',
  ];
  for (final word in backwardKeywords) {
    if (normalized.contains(word)) return MovementDirection.backward;
  }

  const leftKeywords = [
    'يسار',
    'شمال',
    'left',
  ];
  for (final word in leftKeywords) {
    if (normalized.contains(word)) return MovementDirection.left;
  }

  const rightKeywords = [
    'يمين',
    'right',
  ];
  for (final word in rightKeywords) {
    if (normalized.contains(word)) return MovementDirection.right;
  }

  return null;
}

/// Real on-device microphone speech recognition wrapper using `speech_to_text`.
class VoiceCommandService {
  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;

  Future<bool> startListening({
    required AppLanguage language,
    required void Function(String words, bool isFinal) onResult,
    required void Function(String status) onStatus,
    required void Function(String errorMessage) onError,
  }) async {
    try {
      if (!_initialized) {
        _initialized = await _speech.initialize(
          onStatus: onStatus,
          onError: (err) => onError(err.errorMsg),
        );
      }
      if (!_initialized) {
        onError('mic_unavailable');
        return false;
      }

      String localeId = language == AppLanguage.ar ? 'ar_EG' : 'en_US';
      final locales = await _speech.locales();
      if (locales.isNotEmpty) {
        final targetPrefix = language == AppLanguage.ar ? 'ar' : 'en';
        final exactMatch = locales.where(
          (l) => l.localeId.toLowerCase().replaceAll('-', '_') == localeId.toLowerCase(),
        );
        if (exactMatch.isNotEmpty) {
          localeId = exactMatch.first.localeId;
        } else {
          final prefixMatch = locales.where(
            (l) => l.localeId.toLowerCase().startsWith(targetPrefix),
          );
          if (prefixMatch.isNotEmpty) {
            localeId = prefixMatch.first.localeId;
          }
        }
      }

      await _speech.listen(
        localeId: localeId,
        listenFor: const Duration(seconds: 15),
        pauseFor: const Duration(seconds: 4),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.confirmation,
        ),
        onResult: (result) {
          onResult(result.recognizedWords, result.finalResult);
        },
      );
      return true;
    } catch (e) {
      onError(e.toString());
      return false;
    }
  }

  Future<void> stopListening() async {
    if (_speech.isListening) {
      await _speech.stop();
    }
  }
}
