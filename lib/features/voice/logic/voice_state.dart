part of 'voice_cubit.dart';

sealed class VoiceState {
  const VoiceState();
}

class VoiceIdle extends VoiceState {
  const VoiceIdle();
}

class VoiceListening extends VoiceState {
  const VoiceListening();
}

class VoiceProcessing extends VoiceState {
  const VoiceProcessing();
}