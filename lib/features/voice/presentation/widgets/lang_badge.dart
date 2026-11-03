import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/features/voice/data/speech_service.dart';

class LangBadge extends StatelessWidget {
  const LangBadge({super.key, required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final speech = context.read<SpeechService>();

    return ValueListenableBuilder<SpeechLang>(
      valueListenable: speech.lang,
      builder: (context, lang, _) {
        final isAr = lang == SpeechLang.ar;

        return Opacity(
          opacity: enabled ? 1 : 0.4,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? speech.toggleLang : null,
            child: Container(
              constraints: const BoxConstraints(minWidth: 34),
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.green, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                isAr ? 'ع' : 'EN',
                style: TextStyle(
                  color: c.green,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}