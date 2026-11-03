import 'package:to_do_app/core/constants/app_messages.dart';

enum AiErrorKind {
  notConfigured,
  unauthorized,
  noCredits,
  rateLimited,
  offline,
  badReply,
  other,
}

class AiException implements Exception {
  final AiErrorKind kind;
  final String details;

  const AiException(this.kind, this.details);

  String get userMessage => switch (kind) {
        AiErrorKind.notConfigured => AppMessages.aiNotConfigured,
        AiErrorKind.unauthorized => AppMessages.aiInvalidKey,
        AiErrorKind.noCredits => AppMessages.aiNoCredits,
        AiErrorKind.rateLimited => AppMessages.aiBusy,
        AiErrorKind.offline => AppMessages.offline,
        AiErrorKind.badReply || AiErrorKind.other => AppMessages.analyzeFailed,
      };

  @override
  String toString() => 'AiException(${kind.name}): $details';
}