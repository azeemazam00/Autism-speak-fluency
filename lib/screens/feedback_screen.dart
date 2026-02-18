import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../secrets.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final User? _user = FirebaseAuth.instance.currentUser;

  Map<String, dynamic>? feedbackData;
  bool isLoading = true;
  String errorMessage = '';
  String aiSuggestion = '';

  static const Color primaryColor = Color(0xFF2A52BE);

  // ✅ WORKING Hugging Face Models (choose one)
  static const List<String> modelEndpoints = [
    'https://api-inference.huggingface.co/models/microsoft/DialoGPT-medium', // Most reliable
    'https://api-inference.huggingface.co/models/google/flan-t5-base',
    'https://api-inference.huggingface.co/models/gpt2',
  ];

  static String get hfToken => huggingFaceToken;
  int currentModelIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchFeedback();
  }

  /// ✅ Fixed Firestore query with error handling
  Future<void> _fetchFeedback() async {
    try {
      if (_user == null) {
        setState(() {
          errorMessage = 'No logged-in user found. Please log in again.';
          isLoading = false;
        });
        return;
      }

      print("🟡 Fetching feedback for user: ${_user!.uid}");

      final QuerySnapshot query = await _firestore
          .collection('feedback')
          .where('userId', isEqualTo: _user!.uid)
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get()
          .timeout(const Duration(seconds: 15));

      if (query.docs.isNotEmpty) {
        setState(() {
          feedbackData = query.docs.first.data() as Map<String, dynamic>;
          isLoading = false;
        });
        print(
            "🟢 Feedback data loaded: ${feedbackData?['transcript']?.toString().length ?? 0} chars");
        _fetchAISuggestion(feedbackData?['transcript'] ?? '');
      } else {
        setState(() {
          errorMessage =
              'No feedback data found yet. Complete a speaking exercise first.';
          isLoading = false;
        });
      }
    } on TimeoutException {
      setState(() {
        errorMessage =
            'Request timeout. Please check your internet connection.';
        isLoading = false;
      });
    } catch (e) {
      print("🔴 Firestore error: $e");
      setState(() {
        errorMessage = 'Error loading feedback: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  /// ✅ IMPROVED: AI Suggestion with multiple fallback models
  Future<void> _fetchAISuggestion(String userText) async {
    if (userText.isEmpty) {
      setState(() => aiSuggestion = "No transcript available for analysis.");
      return;
    }

    // Clean and truncate text
    final cleanText = userText.trim();
    final truncatedText = cleanText.length > 300
        ? '${cleanText.substring(0, 300)}...'
        : cleanText;

    setState(() => aiSuggestion = "🤔 Analyzing your speech pattern...");

    // Try multiple models until one works
    for (int i = currentModelIndex; i < modelEndpoints.length; i++) {
      final result = await _tryAIModel(modelEndpoints[i], truncatedText);
      if (result.success) {
        setState(() {
          aiSuggestion = result.suggestion;
          currentModelIndex = i; // Remember working model
        });
        return;
      }
    }

    // If all models fail, use fallback
    _provideFallbackFeedback(truncatedText);
  }

  Future<({bool success, String suggestion})> _tryAIModel(
      String endpoint, String text) async {
    try {
      print("🟡 Trying AI model: ${endpoint.split('/').last}");

      final response = await http
          .post(
            Uri.parse(endpoint),
            headers: {
              'Authorization': 'Bearer $hfToken',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              "inputs": """
          Provide brief, constructive feedback on this speech transcript. Focus on fluency and suggest one improvement:

          "$text"

          Feedback:
          """,
              "parameters": {
                "max_new_tokens": 100,
                "temperature": 0.7,
                "do_sample": true,
                "return_full_text": false
              }
            }),
          )
          .timeout(const Duration(seconds: 20));

      print("🟢 AI Response Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String content = "No AI feedback generated.";

        if (data is List && data.isNotEmpty) {
          if (data[0]['generated_text'] != null) {
            content = data[0]['generated_text'].toString().trim();
          } else if (data[0]['error'] != null) {
            content = "Model loading: ${data[0]['error']}";
            return (success: false, suggestion: content);
          }
        } else if (data is Map) {
          if (data['generated_text'] != null) {
            content = data['generated_text'].toString().trim();
          } else if (data['error'] != null) {
            content = "Model error: ${data['error']}";
            return (success: false, suggestion: content);
          }
        }

        // Validate we got meaningful content
        if (content.length > 10 &&
            !content.contains('error') &&
            !content.contains('loading')) {
          return (success: true, suggestion: content);
        }
      } else if (response.statusCode == 503) {
        return (success: false, suggestion: "Model is loading, please wait...");
      }
    } on TimeoutException {
      print("🟡 AI request timeout for: ${endpoint.split('/').last}");
    } catch (e) {
      print("🔴 AI error for ${endpoint.split('/').last}: $e");
    }

    return (success: false, suggestion: "Model unavailable");
  }

  /// ✅ Enhanced fallback feedback
  void _provideFallbackFeedback(String transcript) {
    final wordCount = transcript
        .split(RegExp(r'\s+'))
        .where((word) => word.length > 1)
        .length;
    final sentences = transcript
        .split(RegExp(r'[.!?]+'))
        .where((s) => s.trim().isNotEmpty)
        .length;

    final hasFillers =
        RegExp(r'\b(um|uh|like|you know|actually)\b', caseSensitive: false)
            .hasMatch(transcript);
    final avgSentenceLength = sentences > 0 ? wordCount / sentences : 0;

    StringBuffer feedback = StringBuffer();
    feedback.writeln("📊 Basic Speech Analysis:");
    feedback.writeln("• Words spoken: $wordCount");
    feedback.writeln("• Sentences formed: $sentences");

    if (wordCount < 15) {
      feedback.writeln("• Try to express more complete thoughts");
    } else if (wordCount > 50) {
      feedback.writeln("• Good amount of content!");
    }

    if (hasFillers) {
      feedback.writeln("• Practice pausing instead of using filler words");
    } else {
      feedback.writeln("• Good job speaking without filler words");
    }

    if (avgSentenceLength > 8) {
      feedback.writeln("• Good sentence complexity");
    }

    feedback.writeln("• Tip: Practice speaking slowly and clearly");

    setState(() => aiSuggestion = feedback.toString());
  }

  void _retryFetchFeedback() {
    setState(() {
      isLoading = true;
      errorMessage = '';
      aiSuggestion = '';
    });
    _fetchFeedback();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('AI Speech Feedback'),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: primaryColor,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
        iconTheme: const IconThemeData(color: primaryColor),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: isLoading
            ? _buildLoadingState()
            : errorMessage.isNotEmpty
                ? _buildErrorState(errorMessage)
                : _buildFeedbackContent(),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: primaryColor),
          SizedBox(height: 20),
          Text("Fetching your feedback...",
              style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 60),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black54)),
            if (message.contains('index'))
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text('Click the link in console to create the index',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.orange)),
              ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _retryFetchFeedback,
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle("Session Summary"),
          const SizedBox(height: 10),
          _metricCard("Fluency Score",
              feedbackData?['fluencyScore']?.toString() ?? "N/A"),
          _metricCard("Confidence Level",
              feedbackData?['confidenceLevel']?.toString() ?? "N/A"),
          _metricCard("Duration (seconds)",
              feedbackData?['duration']?.toString() ?? "N/A"),
          const SizedBox(height: 20),
          _sectionTitle("Transcript"),
          _infoCard(
              feedbackData?['transcript'] ?? "No transcript available yet."),
          const SizedBox(height: 20),
          _sectionTitle("AI Speech Analysis"),
          _aiCard(),
          const SizedBox(height: 30),
          _actionButtons(),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: primaryColor,
      ),
    );
  }

  Widget _metricCard(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 15,
                  fontWeight: FontWeight.w500)),
          Text(value,
              style: const TextStyle(
                  color: primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _infoCard(String content) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        content,
        style:
            const TextStyle(fontSize: 15, height: 1.4, color: Colors.black87),
      ),
    );
  }

  Widget _aiCard() {
    final isFallback = aiSuggestion.contains("Basic Speech Analysis") ||
        aiSuggestion.contains("Words spoken");

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: isFallback ? Colors.orange.shade50 : Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isFallback
                  ? Icons.analytics_rounded
                  : Icons.auto_fix_high_rounded,
              color: isFallback ? Colors.orange : primaryColor,
              size: 26,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                aiSuggestion,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: isFallback ? Colors.orange.shade800 : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _retryFetchFeedback,
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            label: const Text("Refresh"),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pushReplacementNamed(context, '/main'),
            icon: const Icon(Icons.home_rounded, color: primaryColor),
            label: const Text("Home", style: TextStyle(color: primaryColor)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: primaryColor, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
