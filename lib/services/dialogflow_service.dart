import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../secrets.dart';

class DialogflowService {
  static String get _apiKey => huggingFaceToken;
  static const String _projectId = 'autism-speak-fluency';
  static const String _languageCode = 'en-US';
  static const String _apiUrl = 'https://dialogflow.googleapis.com/v2';

  late String _sessionId;
  bool _initialized = false;
  Map<String, dynamic>? _sentences;

  static final DialogflowService _instance = DialogflowService._internal();
  factory DialogflowService() => _instance;
  DialogflowService._internal();

  Future<void> initialize() async {
    _sessionId = const Uuid().v4();
    _initialized = true;

    // Load JSON file
    final data = await rootBundle.loadString('assets/sentences.json');
    _sentences = jsonDecode(data);

    debugPrint('Dialogflow Service Initialized');
  }

  Future<DialogflowResponse> sendTextQuery({required String text}) async {
    if (!_initialized) await initialize();

    try {
      final response = await _sendToDialogflow(text);
      if (response != null) return response;
    } catch (_) {}

    return _generateFluencySentences(text);
  }

  Future<DialogflowResponse?> _sendToDialogflow(String text) async {
    final url =
        '$_apiUrl/projects/$_projectId/agent/sessions/$_sessionId:detectIntent';

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'queryInput': {
          'text': {'text': text, 'languageCode': _languageCode}
        }
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final fulfillment = data['queryResult']?['fulfillmentText'] ?? '';
      if (fulfillment.isNotEmpty) {
        return DialogflowResponse(
          text: fulfillment,
          intent: 'dialogflow',
          confidence: 1.0,
        );
      }
    }
    return null;
  }

  DialogflowResponse _generateFluencySentences(String input) {
    final clean = input.trim().toLowerCase();
    final sentences = <String>[];

    if (_sentences == null) return DialogflowResponse(text: '', intent: '', confidence: 0.0);

    if (clean.startsWith('i need')) {
      sentences.addAll(List<String>.from(_sentences!['needs']));
    } else if (clean.startsWith('i want')) {
      sentences.addAll(List<String>.from(_sentences!['wants']));
    } else if (clean.contains('help')) {
      sentences.addAll(List<String>.from(_sentences!['help']));
    } else if (clean.contains('hello') || clean.contains('hi')) {
      sentences.addAll(List<String>.from(_sentences!['greetings']));
    } else if (clean.contains('food') || clean.contains('eat') || clean.contains('drink')) {
      sentences.addAll(List<String>.from(_sentences!['food']));
    } else if (clean.contains('go') || clean.contains('walk') || clean.contains('exercise') || clean.contains('work')) {
      sentences.addAll(List<String>.from(_sentences!['activities']));
    } else if (clean.contains('sad') || clean.contains('happy') || clean.contains('angry') || clean.contains('excited') || clean.contains('bored') || clean.contains('scared') || clean.contains('nervous')) {
      sentences.addAll(List<String>.from(_sentences!['emotions']));
    } else {
      sentences.addAll(List<String>.from(_sentences!['fallback']).map((s) => s.replaceAll("\$input", input)));
    }

    return DialogflowResponse(
      text: sentences.join('\n'),
      intent: 'fluency_practice',
      confidence: 0.9,
    );
  }
}

class DialogflowResponse {
  final String text;
  final String intent;
  final double confidence;

  DialogflowResponse({
    required this.text,
    required this.intent,
    required this.confidence,
  });
}
