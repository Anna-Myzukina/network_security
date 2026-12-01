import 'dart:convert';

import 'package:genkit/genkit.dart';
import 'package:genkit_google_genai/genkit_google_genai.dart';
import 'package:serverpod/serverpod.dart';

/// A2A v1.0 standard task lifecycle states.
class A2aTaskState {
  static const String submitted = 'TASK_STATE_SUBMITTED';
  static const String working = 'TASK_STATE_WORKING';
  static const String authRequired = 'TASK_STATE_AUTH_REQUIRED';
  static const String completed = 'TASK_STATE_COMPLETED';
  static const String failed = 'TASK_STATE_FAILED';
}

/// Result of a Genkit Gemini model invocation with model fallback tracking.
class GenkitTextResult {
  final String text;
  final String modelUsed;
  final bool usedGemini;

  const GenkitTextResult({
    required this.text,
    required this.modelUsed,
    required this.usedGemini,
  });
}

/// Shared Genkit + Google GenAI helper for A2A v1.0 specialist agents.
class A2aGenkitRuntime {
  /// Reads `geminiApiKey` securely from Serverpod's `passwords.yaml` via
  /// `session.passwords['geminiApiKey']`.
  static String? readGeminiApiKey(Session session) {
    final key = session.passwords['geminiApiKey']?.trim();
    if (key == null || key.isEmpty) return null;
    return key;
  }

  /// Calls Gemini via Genkit trying [primaryModel] first, then [fallbackModel]
  /// if the primary model returns an error or is unavailable.
  static Future<GenkitTextResult?> generateWithFallback({
    required Session session,
    required String primaryModel,
    required String fallbackModel,
    required String systemPrompt,
    required String userPrompt,
  }) async {
    final apiKey = readGeminiApiKey(session);
    if (apiKey == null) {
      session.log(
        'A2A Genkit: geminiApiKey not configured in passwords.yaml; using deterministic fallback.',
        level: LogLevel.warning,
      );
      return null;
    }

    final ai = Genkit(
      plugins: [googleAI(apiKey: apiKey)],
    );

    final modelsToTry = <String>[
      primaryModel,
      if (fallbackModel != primaryModel) fallbackModel,
    ];

    for (final modelName in modelsToTry) {
      try {
        final response = await ai.generate(
          model: googleAI.gemini(modelName),
          system: systemPrompt,
          prompt: userPrompt,
          config: GeminiOptions(
            temperature: 0.2,
          ),
        );
        final text = response.text.trim();
        if (text.isNotEmpty) {
          return GenkitTextResult(
            text: text,
            modelUsed: modelName,
            usedGemini: true,
          );
        }
      } catch (e) {
        session.log(
          'A2A Genkit model "$modelName" failed, attempting fallback: $e',
          level: LogLevel.warning,
        );
      }
    }

    return null;
  }

  /// Extracts a JSON object from raw LLM output (stripping markdown fences if present).
  static Map<String, dynamic>? extractJsonObject(String raw) {
    var cleaned = raw.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned
          .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
          .replaceFirst(RegExp(r'\s*```$'), '')
          .trim();
    }
    final firstBrace = cleaned.indexOf('{');
    final lastBrace = cleaned.lastIndexOf('}');
    if (firstBrace == -1 || lastBrace <= firstBrace) {
      return null;
    }
    try {
      final parsed = jsonDecode(cleaned.substring(firstBrace, lastBrace + 1));
      return parsed is Map<String, dynamic> ? parsed : null;
    } catch (_) {
      return null;
    }
  }
}
