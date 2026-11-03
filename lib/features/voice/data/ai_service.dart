import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:to_do_app/features/voice/data/ai_exception.dart';

export 'package:to_do_app/features/voice/data/ai_exception.dart';

class AiService {
  AiService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: 'https://openrouter.ai/api/v1',
            connectTimeout: const Duration(seconds: 10),
            sendTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 30),
            headers: {'Content-Type': 'application/json'},
          ),
        );

  static const _defaultModel = 'google/gemma-4-31b-it';

  final Dio _dio;

  static String get _apiKey => (dotenv.env['OPENROUTER_API_KEY'] ?? '').trim();

  static String get _model {
    final model = (dotenv.env['OPENROUTER_MODEL'] ?? '').trim();
    return model.isEmpty ? _defaultModel : model;
  }

  bool get isConfigured => _apiKey.isNotEmpty;

  Future<String> chatJson(String prompt, {String? system}) async {
    if (!isConfigured) {
      throw const AiException(
        AiErrorKind.notConfigured,
        'OPENROUTER_API_KEY is not set.',
      );
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/chat/completions',
        options: Options(headers: {'Authorization': 'Bearer $_apiKey'}),
        data: {
          'model': _model,
          'temperature': 0,
          'response_format': {'type': 'json_object'},
          'messages': [
            if (system != null) {'role': 'system', 'content': system},
            {'role': 'user', 'content': prompt},
          ],
        },
      );

      final data = response.data;
      if (data?['error'] != null) {
        throw AiException(
          AiErrorKind.other,
          'OpenRouter error: ${data!['error']}',
        );
      }

      final choices = data?['choices'];
      final content = choices is List && choices.isNotEmpty
          ? choices.first?['message']?['content']
          : null;
      if (content is! String || content.trim().isEmpty) {
        throw AiException(AiErrorKind.badReply, 'Empty AI reply: $data');
      }
      return content.trim();
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  AiException _mapError(DioException e) {
    final code = e.response?.statusCode;
    final details =
        'OpenRouter ${code ?? e.type.name}: ${e.response?.data ?? e.message}';
    final offline = code == null &&
        const {
          DioExceptionType.connectionError,
          DioExceptionType.connectionTimeout,
          DioExceptionType.sendTimeout,
        }.contains(e.type);

    return AiException(
      switch (code) {
        401 || 403 => AiErrorKind.unauthorized,
        402 => AiErrorKind.noCredits,
        429 => AiErrorKind.rateLimited,
        _ => offline ? AiErrorKind.offline : AiErrorKind.other,
      },
      details,
    );
  }
}