import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/constants/app_messages.dart';
import 'package:to_do_app/features/tasks/logic/tasks_cubit.dart';
import 'package:to_do_app/features/voice/data/ai_exception.dart';
import 'package:to_do_app/features/voice/data/speech_service.dart';
import 'package:to_do_app/features/voice/logic/voice_task_extractor.dart';

part 'voice_state.dart';

class VoiceCubit extends Cubit<VoiceState> {
  final TasksCubit _tasks;
  final SpeechService _speech;
  final VoiceTaskExtractor _extractor;

  bool _holding = false;
  bool _busy = false;
  Future<void>? _starting;

  VoiceCubit({
    required TasksCubit tasks,
    required SpeechService speech,
    required VoiceTaskExtractor extractor,
  })  : _tasks = tasks,
        _speech = speech,
        _extractor = extractor,
        super(const VoiceIdle());

  Future<void> startHold() async {
    if (_busy || _holding) return;
    _holding = true;
    await (_starting = _begin());
  }

  Future<void> endHold() async {
    if (!_holding) return;
    _holding = false;
    await _starting;
    if (isClosed) return;
    if (!_speech.isListening) {
      _emit(const VoiceIdle());
      return;
    }
    await _process();
  }

  Future<void> _begin() async {
    final ready = await _speech.init();
    if (isClosed) return;
    if (!ready) {
      _holding = false;
      _fail(
        AppMessages.speechError(_speech.lastError) ??
            AppMessages.speechUnavailable,
      );
      return;
    }
    if (!_holding) return;
    await _speech.start();
    _emit(const VoiceListening());
  }

  Future<void> _process() async {
    _busy = true;
    _emit(const VoiceProcessing());
    try {
      final outcome = await _speech.stop();
      if (outcome.text.isEmpty) {
        _fail(AppMessages.speechError(outcome.error) ?? AppMessages.nothingHeard);
        return;
      }
      if (!_extractor.isConfigured) {
        _fail(AppMessages.aiNotConfigured);
        return;
      }

      final result = await _extractor.extract(outcome.text);
      if (isClosed) return;
      if (result.total == 0) {
        _fail(AppMessages.analyzeFailed);
      } else if (result.valid.isEmpty) {
        _fail(AppMessages.timePassed);
      } else {
        await _save(result);
      }
    } on AiException catch (e) {
      _fail(e.userMessage);
    } catch (_) {
      _fail(AppMessages.analyzeFailed);
    } finally {
      _busy = false;
    }
  }

  Future<void> _save(ExtractionResult result) async {
    await _tasks.addTasks(
      result.valid,
      message: result.skipped > 0
          ? AppMessages.partiallyAdded(result.valid.length, result.skipped)
          : null,
    );
    _emit(const VoiceIdle());
  }

  void _emit(VoiceState s) {
    if (!isClosed) emit(s);
  }

  void _fail(String message) {
    _tasks.notify(message, isError: true);
    _emit(const VoiceIdle());
  }

  @override
Future<void> close() async {
  _holding = false;
  if (_speech.isListening) await _speech.cancel();
  return super.close();
}
}