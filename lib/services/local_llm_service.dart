import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'ai_service.dart';

// Note: Ensure you import the package if available, or this will be a mock integration.
// import 'package:fllama/fllama.dart';

class LocalLLMService implements AIService {
  final bool useOllama;
  final String ollamaUrl;
  final String modelName; // For Ollama
  String? modelPath; // For Embedded

  // Stream controller for inference output if needed
  // ...

  LocalLLMService({
    this.useOllama = false,
    this.ollamaUrl = 'http://localhost:11434',
    this.modelName = 'qwen:7b',
    this.modelPath,
  });

  /// --------------------------------------------------------------------------
  /// Model Management (Embedded)
  /// --------------------------------------------------------------------------

  static const Map<String, String> downloadableModels = {
    'Qwen 2.5 7B (GGUF)':
        'https://huggingface.co/Qwen/Qwen2.5-7B-Instruct-GGUF/resolve/main/qwen2.5-7b-instruct-q4_k_m.gguf',
    'Phi 3.5 Mini (GGUF)':
        'https://huggingface.co/bartowski/Phi-3.5-mini-instruct-GGUF/resolve/main/Phi-3.5-mini-instruct-Q4_K_M.gguf',
  };

  /// Check if a model file exists locally
  Future<bool> isModelDownloaded(String filename) async {
    if (kIsWeb) return false; // Web doesn't support local models
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/models/$filename');
    return file.exists();
  }

  /// Download a model with progress callback
  Stream<double> downloadModel(String key, String filename) async* {
    if (kIsWeb) throw Exception("Cannot download models on Web");

    final url = downloadableModels[key];
    if (url == null) throw Exception("Model URL not found");

    final dir = await getApplicationDocumentsDirectory();
    final modelDir = Directory('${dir.path}/models');
    if (!await modelDir.exists()) await modelDir.create(recursive: true);

    final file = File('${modelDir.path}/$filename');

    final request = http.Request('GET', Uri.parse(url));
    final response = await request.send();

    final contentLength = response.contentLength ?? 0;
    int received = 0;

    final sink = file.openWrite();

    await for (final chunk in response.stream) {
      sink.add(chunk);
      received += chunk.length;
      if (contentLength > 0) {
        yield received / contentLength;
      }
    }
    await sink.flush();
    await sink.close();
    yield 1.0;
  }

  Future<void> loadEmbeddedModel(String filename) async {
    if (kIsWeb) return;
    final dir = await getApplicationDocumentsDirectory();
    modelPath = '${dir.path}/models/$filename';
    // Fllama.load(modelPath!);
  }

  /// --------------------------------------------------------------------------
  /// AI Capabilities
  /// --------------------------------------------------------------------------

  Future<String> _generate(String prompt, {double temp = 0.7}) async {
    if (useOllama) {
      return _generateOllama(prompt, temp: temp);
    } else {
      return _generateEmbedded(prompt, temp: temp);
    }
  }

  Future<String> _generateEmbedded(String prompt, {double temp = 0.7}) async {
    if (modelPath == null) return "Error: No model loaded.";

    // Integration with fllama or llama_cpp_dart
    // try {
    //   final llama = Fllama(modelPath!);
    //   return await llama.complete(prompt, temperature: temp);
    // } catch (e) {
    //   return "Error Running Embedded Model: $e";
    // }

    // MOCK RESPONSE for now since we can't guarantee package API
    await Future.delayed(const Duration(seconds: 2));
    return "[Local Embedded AI]: I received your prompt: '$prompt'. \n(Real inference requires linking the native library steps).";
  }

  Future<String> _generateOllama(String prompt, {double temp = 0.7}) async {
    try {
      final res = await http.post(
        Uri.parse('$ollamaUrl/api/generate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'model': modelName,
          'prompt': prompt,
          'stream': false,
          'temperature': temp,
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data['response']?.toString().trim() ?? '';
      }
    } catch (e) {
      return "Error: Ollama unavailable. ($e)";
    }
    return "Error: Ollama returned invalid response.";
  }

  @override
  Future<String> summarize(String text) {
    return _generate("Summarize this concisely:\n\n$text");
  }

  @override
  Future<List<String>> generateTags(String text) async {
    final res = await _generate(
      "Generate 5 relevant tags for this text. Return ONLY comma-separated tags:\n\n$text",
      temp: 0.3,
    );
    return res
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  @override
  Future<String> enhanceText(String text) {
    return _generate("Improve clarity and grammar:\n\n$text");
  }

  @override
  Future<List<String>> extractActionItems(String text) async {
    final res = await _generate(
      "Extract actionable tasks. Return as line-separated list starting with '- ':\n\n$text",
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
    final titles = availableNoteTitles.join(', ');
    final res = await _generate(
      "Given note titles: [$titles]\nAnd content:\n$currentNoteContent\n\n"
      "Which titles are related? Return ONLY comma-separated list.",
      temp: 0.3,
    );
    return res
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && availableNoteTitles.contains(e))
        .toList();
  }
}
