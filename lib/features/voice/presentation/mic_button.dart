import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/features/tasks/logic/tasks_cubit.dart';
import 'package:to_do_app/features/voice/data/speech_service.dart';
import 'package:to_do_app/features/voice/logic/voice_cubit.dart';
import 'package:to_do_app/features/voice/logic/voice_task_extractor.dart';
import 'package:to_do_app/features/voice/presentation/widgets/lang_badge.dart';
import 'package:to_do_app/features/voice/presentation/widgets/mic_circle.dart';

class VoiceMicButton extends StatelessWidget {
  const VoiceMicButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VoiceCubit(
        tasks: context.read<TasksCubit>(),
        speech: context.read<SpeechService>(),
        extractor: context.read<VoiceTaskExtractor>(),
      ),
      child: const _MicView(),
    );
  }
}

class _MicView extends StatelessWidget {
  const _MicView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VoiceCubit, VoiceState>(
      buildWhen: (prev, curr) =>
          (prev is VoiceListening) != (curr is VoiceListening) ||
          (prev is VoiceProcessing) != (curr is VoiceProcessing),
      builder: (context, state) {
        final isProcessing = state is VoiceProcessing;
        final isListening = state is VoiceListening;
        final cubit = context.read<VoiceCubit>();

        return SizedBox(
          width: 94,
          height: 84,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: MicCircle(
                  isListening: isListening,
                  isProcessing: isProcessing,
                  onPressStart: () {
                    FocusScope.of(context).unfocus();
                    cubit.startHold();
                  },
                  onPressEnd: cubit.endHold,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: LangBadge(enabled: !isListening && !isProcessing),
              ),
            ],
          ),
        );
      },
    );
  }
}