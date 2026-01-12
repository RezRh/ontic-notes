import 'dart:convert';
import 'package:http/http.dart' as http;

/// Interface for AI capabilities.
abstract class AIService {
  Future<String> summarize(String text);
  Future<List<String>> generateTags(String text);
  Future<String> enhanceText(String text);
  Future<List<String>> extractActionItems(String text);

  /// Suggests related notes based on titles and current content.
  Future<List<String>> suggestRelatedNotes(
    String currentNoteContent,
    List<String> availableNoteTitles,
  );
}

/// Stub/Mock Service for offline or unpaid usage
class MockAIService implements AIService {
  @override
  Future<String> summarize(String text) async {
    await Future.delayed(const Duration(seconds: 1));
    if (text.isEmpty) return "No content to summarize.";
    return "Summary: ${text.substring(0, text.length > 50 ? 50 : text.length)}...";
  }

  @override
  Future<List<String>> generateTags(String text) async {
    await Future.delayed(const Duration(seconds: 1));
    return ['AI', 'Mock', 'AutoTag'];
  }

  @override
  Future<String> enhanceText(String text) async {
    await Future.delayed(const Duration(seconds: 1));
    return "$text\n\n[Enhanced by Mock AI: Fixed grammar and style]";
  }

  @override
  Future<List<String>> extractActionItems(String text) async {
    await Future.delayed(const Duration(seconds: 1));
    return ['Review note', 'Follow up on ideas'];
  }

  @override
  Future<List<String>> suggestRelatedNotes(
    String currentNoteContent,
    List<String> availableNoteTitles,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    // Return random 2 titles if available
    if (availableNoteTitles.isEmpty) return [];
    return availableNoteTitles.take(2).toList();
  }
}

/// Remote Service using OpenRouter (compatible with OpenAI/Claude/Llama)
class OpenRouterAIService implements AIService {
  final String apiKey;
  final String model;

  OpenRouterAIService({
    required this.apiKey,
    this.model =
        'mistralai/mistral-7b-instruct:free', // Using a free model default
  });

  Future<String> _completion(String prompt, {double temp = 0.7}) async {
    try {
      final response = await http.post(
        Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://onticnotes.app',
          'X-Title': 'Ontic Notes',
        },
        body: jsonEncode({
          'model': model,
          'messages': [
            {'role': 'user', 'content': prompt},
          ],
          'temperature': temp,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content']?.trim() ?? '';
      } else {
        throw Exception(
          'AI API Error: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      // Graceful degradation or rethrow
      return 'Error generating response: $e';
    }
  }

  @override
  Future<String> summarize(String text) async {
    return _completion("Summarize the following text concisely:\n\n$text");
  }

  @override
  Future<List<String>> generateTags(String text) async {
    final res = await _completion(
      "Generate 5 relevant tags for the following text. Return ONLY a comma-separated list of tags, nothing else:\n\n$text",
      temp: 0.3,
    );
    return res
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  @override
  Future<String> enhanceText(String text) async {
    return _completion(
      "Improve the clarity and grammar of the following text whilst maintaining the original meaning:\n\n$text",
    );
  }

  @override
  Future<List<String>> extractActionItems(String text) async {
    final res = await _completion(
      "Extract a list of actionable tasks from this text. Return them as a line-separated list, each starting with '- ':\n\n$text",
    );
    return res
        .split('\n')
        .where((l) => l.trim().startsWith('-'))
        .map((l) => l.trim().substring(1).trim())
        .toList();
  }

  @override
  Future<List<String>> suggestRelatedNotes(
    String currentNoteContent,
    List<String> availableNoteTitles,
  ) async {
    final titlesString = availableNoteTitles.join(', ');
    final res = await _completion(
      "Given the following list of note titles: [$titlesString]\n\n"
      "And the current note content:\n$currentNoteContent\n\n"
      "Which of the note titles are most semantically related to the content? "
      "Return ONLY a comma-separated list of the related titles. If none are related, return nothing.",
      temp: 0.3,
    );
    return res
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && availableNoteTitles.contains(e))
        .toList();
  }
}
