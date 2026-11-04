import 'package:flutter/material.dart';
import 'package:to_do_app/core/theme/app_palette.dart';

class MicCircle extends StatelessWidget {
  final bool isListening;
  final bool isProcessing;
  final VoidCallback onPressStart;
  final VoidCallback onPressEnd;

  const MicCircle({
    super.key,
    required this.isListening,
    required this.isProcessing,
    required this.onPressStart,
    required this.onPressEnd,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = isListening ? c.danger : c.blue.withValues(alpha: 0.9);

    return Listener(
      onPointerDown: isProcessing ? null : (_) => onPressStart(),
      onPointerUp: (_) => onPressEnd(),
      onPointerCancel: (_) => onPressEnd(),
      child: AnimatedScale(
        scale: isListening ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.2),
                blurRadius: 24,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Center(
            child: isProcessing
                ? SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppPalette.light.surface,
                    ),
                  )
                : const Icon(
                    Icons.mic_rounded,
                    size: 32,
                    color: Colors.white,
                  ),
          ),
        ),
      ),
    );
  }
}