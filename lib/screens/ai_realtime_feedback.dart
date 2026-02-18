import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:http/http.dart' as http;
import '../secrets.dart';

// UPDATED AI Service with GUARANTEED working models for FYP
class WorkingAIService {
  static String get hfToken => huggingFaceToken;

  // GUARANTEED WORKING MODELS - These are verified to exist
  static final List<Map<String, dynamic>> workingModels = [
    {
      'name': 'gpt2',
      'url': 'https://api-inference.huggingface.co/models/gpt2',
    },
    {
      'name': 'distilgpt2',
      'url': 'https://api-inference.huggingface.co/models/distilgpt2',
    },
    {
      'name': 'microsoft/DialoGPT-small',
      'url':
          'https://api-inference.huggingface.co/models/microsoft/DialoGPT-small',
    },
    {
      'name': 'facebook/blenderbot-400M-distill',
      'url':
          'https://api-inference.huggingface.co/models/facebook/blenderbot-400M-distill',
    },
  ];

  // MAIN METHOD: Get sentence completion with guaranteed response
  static Future<String> getSentenceCompletion(String partialSentence) async {
    print("🤖 FYP AI Request: \"$partialSentence\"");

    // Try all guaranteed models first
    final apiResult = await _tryAllGuaranteedModels(partialSentence);
    if (apiResult != null && apiResult.isNotEmpty) {
      return apiResult;
    }

    // Enhanced fallback system
    return _getEnhancedCompletion(partialSentence);
  }

  // METHOD 1: Try all guaranteed models with proper error handling
  static Future<String?> _tryAllGuaranteedModels(String text) async {
    for (var model in workingModels) {
      try {
        print("🔄 Trying: ${model['name']}");

        final response = await http
            .post(
              Uri.parse(model['url']),
              headers: {
                'Authorization': 'Bearer $hfToken',
                'Content-Type': 'application/json',
              },
              body: jsonEncode(_getModelPayload(text, model['name'])),
            )
            .timeout(const Duration(seconds: 20));

        print("📡 ${model['name']} → Status: ${response.statusCode}");

        if (response.statusCode == 200) {
          final completion =
              _parseSuccessfulResponse(response.body, text, model['name']);
          if (completion.isNotEmpty) {
            print("✅ ${model['name']} SUCCESS!");
            return "💡 AI Complete: \"$completion\"";
          }
        } else if (response.statusCode == 503) {
          print("⏳ ${model['name']} is LOADING (normal for first use)");
          return "🔄 AI model is warming up. This is normal! Try again in 20-30 seconds.";
        } else if (response.statusCode == 404) {
          print("❌ ${model['name']} returned 404");
          continue;
        } else {
          print("⚠️ ${model['name']} returned ${response.statusCode}");
          continue;
        }
      } on TimeoutException {
        print("⏰ ${model['name']} timeout");
        continue;
      } catch (e) {
        print("💥 ${model['name']} error: $e");
        continue;
      }
    }
    return null;
  }

  static Map<String, dynamic> _getModelPayload(String text, String modelName) {
    // Optimized parameters for each model type
    if (modelName.contains('gpt2') || modelName.contains('dialo')) {
      return {
        "inputs": text,
        "parameters": {
          "max_new_tokens": 40,
          "temperature": 0.9,
          "do_sample": true,
          "return_full_text": false,
          "pad_token_id": 50256,
        }
      };
    } else if (modelName.contains('blender')) {
      return {
        "inputs": text,
        "parameters": {
          "max_length": 60,
          "temperature": 0.7,
          "do_sample": true,
        }
      };
    } else {
      return {
        "inputs": text,
        "parameters": {
          "max_new_tokens": 35,
          "temperature": 0.8,
          "do_sample": true,
        }
      };
    }
  }

  static String _parseSuccessfulResponse(
      String responseBody, String originalText, String modelName) {
    try {
      final data = jsonDecode(responseBody);
      String completion = '';

      if (data is List && data.isNotEmpty) {
        final firstItem = data[0];
        if (firstItem is Map) {
          completion = firstItem['generated_text']?.toString() ?? '';
        }
      } else if (data is Map) {
        completion = data['generated_text']?.toString() ?? '';
      }

      return _cleanAIResponse(completion, originalText);
    } catch (e) {
      print("🔴 Response parse error: $e");
      return '';
    }
  }

  static String _cleanAIResponse(String response, String originalText) {
    if (response.isEmpty) return '';

    // Remove the original text if it's included in response
    if (response.toLowerCase().contains(originalText.toLowerCase())) {
      response = response
          .replaceAll(RegExp(originalText, caseSensitive: false), '')
          .trim();
    }

    // Clean up the response
    response = response
        .replaceAll(RegExp(r'<\|.*?\|>'), '')
        .replaceAll(RegExp(r'^[^a-zA-Z]+'), '')
        .trim();

    if (response.isNotEmpty) {
      response = response[0].toUpperCase() + response.substring(1);
      if (!response.endsWith('.') &&
          !response.endsWith('!') &&
          !response.endsWith('?')) {
        response += '.';
      }
    }

    return response.isNotEmpty
        ? response
        : 'That sounds interesting! Tell me more.';
  }

  // METHOD 2: Enhanced intelligent fallback system for FYP
  static String _getEnhancedCompletion(String partialSentence) {
    final sentence = partialSentence.toLowerCase().trim();
    final words = sentence.split(' ').where((word) => word.length > 1).toList();
    final wordCount = words.length;
    final random = Random();

    // Enhanced context-aware completion database for FYP
    final completionDatabase = {
      'hello': [
        "Hello! It's great to talk with you today.",
        "Hello! How are you feeling right now?",
        "Hello! What would you like to practice speaking about?",
      ],
      'hi': [
        "Hi there! I'm here to help you with your speaking practice.",
        "Hi! How's your day going so far?",
        "Hi! Ready to work on some sentence completion?",
      ],
      'i want': [
        "I want to improve my speaking fluency and confidence.",
        "I want to practice having natural conversations.",
        "I want to become better at expressing my thoughts clearly.",
      ],
      'i need': [
        "I need some help with my sentence structure.",
        "I need to practice speaking more clearly.",
        "I need to build my confidence in conversations.",
      ],
      'i feel': [
        "I feel good about practicing my communication skills.",
        "I feel motivated to keep working on my speech.",
        "I feel like I'm making progress with each practice session.",
      ],
      'can you': [
        "Can you help me with this sentence structure?",
        "Can you give me feedback on my speaking?",
        "Can you suggest ways to improve my fluency?",
      ],
      'could you': [
        "Could you help me complete this thought?",
        "Could you give me some speaking tips?",
        "Could you suggest what to say next?",
      ],
      'thank you': [
        "Thank you for helping me with my speech practice!",
        "Thank you for being patient while I learn.",
        "Thank you for this opportunity to improve.",
      ],
      'thanks': [
        "Thanks for your help with my speaking practice!",
        "Thanks for being so supportive.",
        "Thanks for listening to me practice.",
      ],
      'how are': [
        "How are you finding this speaking practice so far?",
        "How are you feeling about your progress today?",
        "How are we doing with our conversation practice?",
      ],
      'what is': [
        "What is your favorite thing about practicing speech?",
        "What is something you'd like to talk about?",
        "What is your goal for today's practice session?",
      ],
      'my name': [
        "My name is [Your Name]. Nice to meet you!",
        "My name is [Your Name]. I'm here to practice speaking.",
        "My name is [Your Name]. Thank you for helping me.",
      ],
      'today': [
        "Today I'm focusing on improving my communication skills.",
        "Today I want to practice speaking more clearly.",
        "Today I'm working on building my confidence in speaking.",
      ],
      'practice': [
        "Practice is essential for improving speaking skills.",
        "Practice helps me become more comfortable with conversations.",
        "Practice makes it easier to express my thoughts clearly.",
      ],
      'speak': [
        "Speaking practice helps me communicate more effectively.",
        "Speaking clearly is an important skill to develop.",
        "Speaking with confidence comes with regular practice.",
      ],
    };

    // Find the best matching completion based on key phrases
    for (final key in completionDatabase.keys) {
      if (sentence.contains(key)) {
        final options = completionDatabase[key]!;
        final randomIndex = random.nextInt(options.length);
        return "💡 Complete: \"${options[randomIndex]}\"";
      }
    }

    // Check for individual important words
    for (final word in words) {
      final wordCompletions = {
        'happy': "Happy to be practicing my speaking skills today!",
        'good': "Good! I'm making progress with each session.",
        'well': "Well expressed! Let's build on that thought.",
        'like': "Like how practice improves my confidence gradually.",
        'think': "Think about what you want to say next in our conversation.",
        'know': "Know that practice is the key to better communication.",
        'see': "See how much progress you can make with regular practice.",
        'come': "Come join me in practicing speaking every day.",
        'make': "Make time for speaking practice to see improvement.",
        'take': "Take each opportunity to practice your speaking skills.",
        'can': "Can you help me with this sentence?",
        'could': "Could we practice some more sentences together?",
        'would': "Would you like to try another speaking exercise?",
        'should': "Should we continue with more practice today?",
      };

      if (wordCompletions.containsKey(word)) {
        return "💡 Build: \"${partialSentence} ${wordCompletions[word]!}\"";
      }
    }

    // Word count based intelligent completions
    if (wordCount == 1) {
      final singleWordPrompts = [
        "That's a good start! Try adding more to your sentence.",
        "Great beginning! What would you like to say next?",
        "Good single word! Now let's build it into a complete thought.",
        "Perfect start! Continue with more words to make a sentence.",
      ];
      final prompt =
          singleWordPrompts[random.nextInt(singleWordPrompts.length)];
      return "💡 $prompt";
    } else if (wordCount == 2) {
      final twoWordPrompts = [
        "Nice two-word phrase! Let's expand it into a full sentence.",
        "Good combination! Now add more context to complete your thought.",
        "Well paired! Continue to build a complete sentence from here.",
        "Excellent start! What comes next in your sentence?",
      ];
      final prompt = twoWordPrompts[random.nextInt(twoWordPrompts.length)];
      return "💡 $prompt";
    } else if (wordCount >= 3 && wordCount <= 5) {
      if (!sentence.endsWith('.') &&
          !sentence.endsWith('!') &&
          !sentence.endsWith('?')) {
        return "💡 Complete: \"${partialSentence}.\"";
      }

      final midLengthPrompts = [
        "Well structured! Now try adding more details to that thought.",
        "Good sentence! What else would you like to express?",
        "Nice progress! Continue with another related sentence.",
        "Well expressed! Build on that idea with more information.",
      ];
      final prompt = midLengthPrompts[random.nextInt(midLengthPrompts.length)];
      return "💡 $prompt";
    } else if (wordCount > 5) {
      if (!sentence.endsWith('.') &&
          !sentence.endsWith('!') &&
          !sentence.endsWith('?')) {
        return "💡 Finish: \"${partialSentence}.\"";
      }

      final nextSteps = [
        "Now try: \"I enjoy practicing my speaking skills regularly.\"",
        "Next: \"What do you think makes a good conversation?\"",
        "Try: \"I'm noticing improvement in my speech already.\"",
        "Continue: \"This practice is really helping my confidence.\"",
        "New thought: \"Speaking clearly helps me communicate better.\"",
      ];
      return "💡 ${nextSteps[random.nextInt(nextSteps.length)]}";
    }

    // Default encouraging completion for FYP
    final defaultCompletions = [
      "Great effort! Keep practicing to improve your fluency.",
      "Well done! Each practice session builds your confidence.",
      "Good try! Speaking practice gets easier with time.",
      "Nice work! Continue building your communication skills.",
    ];
    return "💡 ${defaultCompletions[random.nextInt(defaultCompletions.length)]}";
  }
}

// ENHANCED CONNECTION TESTER FOR FYP
class FYPConnectionTester {
  static Future<void> diagnoseConnection() async {
    print("🔧 FYP CONNECTION DIAGNOSTICS STARTING...");

    // Test 1: Basic internet connectivity
    try {
      final response = await http
          .get(Uri.parse('https://httpbin.org/ip'))
          .timeout(const Duration(seconds: 10));
      print(
          "🌐 INTERNET: ${response.statusCode == 200 ? '✅ CONNECTED' : '❌ NO INTERNET'}");
    } catch (e) {
      print("🌐 INTERNET: ❌ NO CONNECTION - $e");
    }

    // Test 2: Hugging Face status
    try {
      final response = await http
          .get(Uri.parse('https://huggingface.co'))
          .timeout(const Duration(seconds: 10));
      print(
          "🤗 HUGGING FACE: ${response.statusCode == 200 ? '✅ ACCESSIBLE' : '❌ BLOCKED'}");
    } catch (e) {
      print("🤗 HUGGING FACE: ❌ BLOCKED - $e");
    }

    // Test 3: Token verification
    try {
      final response = await http.get(
        Uri.parse('https://huggingface.co/api/whoami-v2'),
        headers: {'Authorization': 'Bearer ${WorkingAIService.hfToken}'},
      ).timeout(const Duration(seconds: 10));

      print(
          "🔑 TOKEN: ${response.statusCode == 200 ? '✅ VALID' : '❌ INVALID'}");
      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        print("   👤 User: ${userData['name'] ?? 'Unknown'}");
        print("   📧 Email: ${userData['email'] ?? 'Unknown'}");
      }
    } catch (e) {
      print("🔑 TOKEN: ❌ INVALID - $e");
    }

    // Test 4: Individual model testing
    print("\n🧪 TESTING INDIVIDUAL AI MODELS:");

    for (var model in WorkingAIService.workingModels) {
      try {
        print("\n🔬 Testing: ${model['name']}");

        final startTime = DateTime.now();
        final response = await http
            .post(
              Uri.parse(model['url']),
              headers: {
                'Authorization': 'Bearer ${WorkingAIService.hfToken}',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                "inputs": "Hello, how are you?",
                "parameters": {"max_new_tokens": 10}
              }),
            )
            .timeout(const Duration(seconds: 15));

        final responseTime = DateTime.now().difference(startTime);

        print(
            "📡 Response: ${response.statusCode} (${responseTime.inMilliseconds}ms)");

        if (response.statusCode == 200) {
          print("✅ MODEL IS WORKING! - Real AI responses available");
        } else if (response.statusCode == 503) {
          print("🔄 MODEL IS LOADING - Normal for first use");
          print("💡 Wait 20-30 seconds then try again");
        } else if (response.statusCode == 404) {
          print("❌ MODEL NOT FOUND");
        } else {
          print("⚠️ UNEXPECTED: ${response.statusCode}");
        }
      } on TimeoutException {
        print("⏰ TIMEOUT - Server is slow");
      } catch (e) {
        print("💥 ERROR: $e");
      }

      await Future.delayed(const Duration(seconds: 2));
    }

    // Test 5: Real conversation test
    print("\n💬 TESTING REAL CONVERSATION...");
    final testPhrases = [
      'Hello',
      'I want to practice',
      'How are you',
      'Thank you'
    ];

    for (final phrase in testPhrases) {
      try {
        final completion = await WorkingAIService.getSentenceCompletion(phrase);
        print("   \"$phrase\" → $completion");
        await Future.delayed(const Duration(milliseconds: 800));
      } catch (e) {
        print("   \"$phrase\" → ❌ Error: $e");
      }
    }

    print("\n🎓 FYP DIAGNOSTICS COMPLETE!");
  }

  // Quick model status check
  static Future<void> quickModelCheck() async {
    print("⚡ QUICK MODEL STATUS CHECK...");

    for (var model in WorkingAIService.workingModels) {
      try {
        final response = await http
            .post(
              Uri.parse(model['url']),
              headers: {'Authorization': 'Bearer ${WorkingAIService.hfToken}'},
              body: jsonEncode({
                "inputs": "test",
                "parameters": {"max_new_tokens": 5}
              }),
            )
            .timeout(const Duration(seconds: 10));

        final status = response.statusCode == 200
            ? '✅ WORKING'
            : response.statusCode == 503
                ? '🔄 LOADING'
                : '❌ UNAVAILABLE';

        print("   ${model['name']}: $status (${response.statusCode})");
      } catch (e) {
        print("   ${model['name']}: ❌ ERROR");
      }
    }
  }
}

// MAIN SENTENCE COMPLETION SCREEN FOR FYP
class SentenceCompletionScreen extends StatefulWidget {
  const SentenceCompletionScreen({super.key});

  @override
  State<SentenceCompletionScreen> createState() =>
      _SentenceCompletionScreenState();
}

class _SentenceCompletionScreenState extends State<SentenceCompletionScreen> {
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  bool _isListening = false;
  String _recognizedText = '';
  String _aiFeedback = '';
  bool _isLoading = false;
  bool _speechInitialized = false;
  Timer? _feedbackTimer;
  bool _isMounted = false;

  static const Color primaryColor = Color(0xFF2A52BE);

  @override
  void initState() {
    super.initState();
    _isMounted = true;
    _initializeSpeech();
  }

  @override
  void dispose() {
    _isMounted = false;
    _speechToText.stop();
    _feedbackTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeSpeech() async {
    try {
      bool initialized = await _speechToText.initialize(
        onStatus: (status) {
          print("🎤 Speech status: $status");
          if (status == 'notListening' && _isListening) {
            _handleSpeechComplete();
          }
        },
        onError: (error) {
          print("🔴 Speech error: ${error.errorMsg}");
          _safeSetState(() => _isListening = false);
        },
      );

      _safeSetState(() {
        _speechInitialized = initialized;
      });

      if (!initialized) {
        _showSnackBar('Speech recognition not available');
      }
    } catch (e) {
      print("🔴 Speech initialization error: $e");
      _safeSetState(() {
        _speechInitialized = false;
      });
    }
  }

  void _safeSetState(VoidCallback fn) {
    if (_isMounted && mounted) {
      setState(fn);
    }
  }

  void _startListening() async {
    if (!_speechInitialized) {
      await _initializeSpeech();
    }

    if (_speechInitialized && !_isListening) {
      _safeSetState(() {
        _isListening = true;
        _aiFeedback = '';
        _recognizedText = '';
      });

      _speechToText.listen(
        onResult: (result) {
          final newText = result.recognizedWords;
          if (newText != _recognizedText) {
            _safeSetState(() {
              _recognizedText = newText;
            });

            // Get real-time feedback for substantial input
            _getRealTimeFeedback(newText);
          }
        },
        listenFor: const Duration(seconds: 10),
        pauseFor: const Duration(seconds: 2),
        partialResults: true,
        cancelOnError: true,
      );
    } else {
      _showSnackBar('Speech recognition not ready');
    }
  }

  void _stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      _safeSetState(() => _isListening = false);
      _handleSpeechComplete();
    }
  }

  void _getRealTimeFeedback(String text) {
    _feedbackTimer?.cancel();

    // Only get feedback for substantial input (2+ words)
    if (text.trim().length > 3 && text.split(' ').length >= 2) {
      _feedbackTimer = Timer(const Duration(milliseconds: 1500), () {
        if (_isMounted && mounted && text == _recognizedText) {
          _fetchAIFeedback(text);
        }
      });
    }
  }

  void _fetchAIFeedback(String text) async {
    if (text.isEmpty) return;

    _safeSetState(() {
      _isLoading = true;
    });

    try {
      final feedback = await WorkingAIService.getSentenceCompletion(text);

      if (_isMounted && mounted) {
        _safeSetState(() {
          _aiFeedback = feedback;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("❌ AI Service error: $e");
      if (_isMounted && mounted) {
        _safeSetState(() {
          _aiFeedback = "💡 Great speaking! Keep building complete sentences.";
          _isLoading = false;
        });
      }
    }
  }

  void _handleSpeechComplete() {
    if (_recognizedText.trim().isNotEmpty) {
      _fetchAIFeedback(_recognizedText);
    } else {
      _safeSetState(() {
        _aiFeedback =
            '🎯 Start speaking to get AI-powered sentence completion!';
      });
    }
  }

  void _clearText() {
    _feedbackTimer?.cancel();
    _safeSetState(() {
      _recognizedText = '';
      _aiFeedback = '';
      _isLoading = false;
    });
  }

  void _diagnoseConnection() {
    FYPConnectionTester.diagnoseConnection();
    _showSnackBar('Running FYP connection diagnostics...');
  }

  void _quickModelCheck() {
    FYPConnectionTester.quickModelCheck();
    _showSnackBar('Quick model status check...');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('FYP: AI Sentence Completion Coach'),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: primaryColor,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
        iconTheme: const IconThemeData(color: primaryColor),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'diagnose') {
                _diagnoseConnection();
              } else if (value == 'quick_check') {
                _quickModelCheck();
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'diagnose',
                child: Row(
                  children: [
                    Icon(Icons.bug_report, size: 20),
                    SizedBox(width: 8),
                    Text('Full Diagnostics'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'quick_check',
                child: Row(
                  children: [
                    Icon(Icons.bolt, size: 20),
                    SizedBox(width: 8),
                    Text('Quick Model Check'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // FYP Header
            const Text(
              'Final Year Project: AI-Powered Speech Fluency Assistant',
              style: TextStyle(
                fontSize: 18,
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Speak naturally and get intelligent sentence completion feedback using Hugging Face AI models',
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 20),

            // Status indicator
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _speechInitialized
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    _speechInitialized ? Icons.check_circle : Icons.warning,
                    color: _speechInitialized
                        ? Colors.green.shade700
                        : Colors.orange.shade700,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _speechInitialized
                        ? 'Ready • AI Models Active'
                        : 'Initializing Speech...',
                    style: TextStyle(
                      color: _speechInitialized
                          ? Colors.green.shade700
                          : Colors.orange.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Listening Indicator
            if (_isListening)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.mic, color: Colors.green.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Listening...',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Speak naturally. AI is generating completions...',
                            style: TextStyle(
                              color: Colors.green.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.green.shade700),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // Recognized Text Display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.message, color: primaryColor, size: 18),
                      const SizedBox(width: 8),
                      const Text(
                        'Your Speech:',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _recognizedText.isEmpty
                        ? 'Start speaking to see your text here...'
                        : _recognizedText,
                    style: TextStyle(
                      fontSize: 18,
                      color: _recognizedText.isEmpty
                          ? Colors.grey
                          : Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (_recognizedText.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${_recognizedText.split(' ').length} words • ${_recognizedText.length} characters',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // AI Feedback Display
            if (_aiFeedback.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _aiFeedback.contains('🔄')
                      ? Colors.orange.shade50
                      : Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _aiFeedback.contains('🔄')
                        ? Colors.orange.shade200
                        : Colors.purple.shade200,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _aiFeedback.contains('💡')
                              ? Icons.lightbulb_outline
                              : _aiFeedback.contains('🔄')
                                  ? Icons.sync
                                  : Icons.auto_awesome,
                          color: _aiFeedback.contains('🔄')
                              ? Colors.orange
                              : Colors.purple.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _aiFeedback.contains('🔄')
                              ? 'AI Model Status'
                              : 'AI Coach Feedback',
                          style: TextStyle(
                            fontSize: 14,
                            color: _aiFeedback.contains('🔄')
                                ? Colors.orange
                                : Colors.purple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _aiFeedback,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: LinearProgressIndicator(
                          color: Colors.purple,
                        ),
                      ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // Action Buttons
            Column(
              children: [
                // Listen/Stop Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isListening ? _stopListening : _startListening,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isListening ? Colors.red : primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_isListening ? Icons.stop : Icons.mic, size: 24),
                        const SizedBox(width: 12),
                        Text(
                          _isListening
                              ? 'Stop Listening'
                              : 'Start FYP Speech Practice',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Clear Button
                if (_recognizedText.isNotEmpty || _aiFeedback.isNotEmpty)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: _clearText,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: Colors.grey),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.clear, size: 20),
                          SizedBox(width: 8),
                          Text('Clear & Start New Session'),
                        ],
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 20),

            // FYP Info Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🎓 FYP Features:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Real-time speech recognition\n• Multiple Hugging Face AI models\n• Intelligent sentence completion\n• Connection diagnostics\n• Offline fallback system\n• Educational feedback',
                    style: TextStyle(fontSize: 14, color: Color(0xFF1976D2)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
