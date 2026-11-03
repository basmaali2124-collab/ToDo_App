import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum SpeechLang { ar, en }

class SpeechOutcome {
  final String text;
  final String? error;

  const SpeechOutcome(this.text, this.error);
}

class SpeechService {
  static const _finalWait = Duration(milliseconds: 1500);
  static const _restartDelay = Duration(milliseconds: 300);

  static const _fallbackLocales = {
    SpeechLang.ar: 'ar-EG',
    SpeechLang.en: 'en-US',
  };

  final SpeechToText _stt = SpeechToText();
  final ValueNotifier<SpeechLang> lang = ValueNotifier(SpeechLang.ar);
  final Map<SpeechLang, String> _locales = {};

  bool _ready = false;
  bool _stopping = false;
  String _words = '';
  String? _error;
  Future<bool>? _initializing;
  Completer<void>? _finalResult;

  bool get isListening => _stt.isListening;
  String? get lastError => _error;

  void toggleLang() {
    lang.value = lang.value == SpeechLang.ar ? SpeechLang.en : SpeechLang.ar;
  }

  Future<bool> init() {
    if (_ready) return Future.value(true);
    return _initializing ??=
        _initialize().whenComplete(() => _initializing = null);
  }

  Future<bool> _initialize() async {
    try {
      _ready = await _stt.initialize(onError: _onError);
      if (_ready) {
        await _loadLocales();
      }
    } catch (_) {
      _ready = false;
    }
    return _ready;
  }

  Future<void> start() async {
    if (!_ready) {
      final initialized = await init();
      if (!initialized) {
        _error = 'Speech recognition is not available';
        return;
      }
    }

    if (_stt.isListening) {
      await _stt.cancel();
      await Future.delayed(_restartDelay);
    }

    _words = '';
    _error = null;
    _stopping = false;
    _finalResult = Completer<void>();

    try {
  await _stt.listen(
    onResult: (result) {
      _words = result.recognizedWords;

      if (result.finalResult) {
        _complete();
      }
    },
    listenOptions: SpeechListenOptions(
      localeId: _locales[lang.value] ?? _fallbackLocales[lang.value],
      listenFor: const Duration(minutes: 5),
      pauseFor: const Duration(seconds: 10),
      partialResults: true,
      cancelOnError: false,
    ),
  );
} catch (e) {
  _error = e.toString();
  _complete();
} 
  }

  Future<SpeechOutcome> stop() async {
    _stopping = true;

    final pending = _finalResult;

    try {
      await _stt.stop();

      await pending?.future.timeout(
        _finalWait,
        onTimeout: () {},
      );
    } catch (e) {
      _error ??= e.toString();
    }

    return SpeechOutcome(_words.trim(), _error);
  }

  Future<void> cancel() async {
    _stopping = true;

    await _stt.cancel();

    _complete();
  }

  void _onError(SpeechRecognitionError e) {
    final benign =
        e.errorMsg == 'error_client' && (_stopping || _words.isNotEmpty);

    if (!benign) {
      _error = e.errorMsg;

      if (e.permanent) {
        _ready = false;
      }
    }

    _complete();
  }

  void _complete() {
    final completer = _finalResult;

    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  Future<void> _loadLocales() async {
    String norm(String s) => s.replaceAll('-', '_').toLowerCase();

    final all = await _stt.locales();

    String? pick(String exact, String prefix) {
      return (all.where((l) => norm(l.localeId) == exact).firstOrNull ??
              all
                  .where((l) => norm(l.localeId).startsWith(prefix))
                  .firstOrNull)
          ?.localeId;
    }

    _locales[SpeechLang.ar] =
        pick('ar_eg', 'ar') ?? _fallbackLocales[SpeechLang.ar]!;

    _locales[SpeechLang.en] =
        pick('en_us', 'en') ?? _fallbackLocales[SpeechLang.en]!;
  }

  void dispose() {
    lang.dispose();
    _stt.cancel();
  }
}