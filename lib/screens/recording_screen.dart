import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../services/huggingface_service.dart';

class RecordingScreen extends StatefulWidget {
  const RecordingScreen({super.key});

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> {
  bool _isListening = false;
  int _recordingSeconds = 0;
  Timer? _timer;
  String _recognizedText = "";
  final stt.SpeechToText _speech = stt.SpeechToText();
  final HuggingFaceService _aiService = HuggingFaceService();

  @override
  void dispose() {
    _timer?.cancel();
    _speech.stop();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_isListening) {
      await _stopListening();
    } else {
      await _startListening();
    }
  }

  Future<void> _startListening() async {
    bool available = await _speech.initialize(
      onError: (val) => _showSnackBar("Speech error: ${val.errorMsg}"),
      onStatus: (val) => debugPrint("Speech status: $val"),
    );

    if (available) {
      setState(() {
        _isListening = true;
        _recognizedText = "";
        _recordingSeconds = 0;
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _recordingSeconds++);
      });

      _speech.listen(
        onResult: (val) {
          setState(() {
            _recognizedText = val.recognizedWords;
          });
        },
        localeId: 'en_US',
      );

      _showSnackBar("🎙️ Listening started...");
    } else {
      _showSnackBar("⚠️ Speech recognition not available.");
    }
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    _timer?.cancel();
    setState(() => _isListening = false);
    _showSnackBar("⏹️ Listening stopped. Analyzing...");

    if (_recognizedText.trim().isEmpty) {
      _showSnackBar("⚠️ No speech detected!");
      return;
    }

    // ✅ Step 1: Analyze speech using HuggingFace AI
    final analysis = await _aiService.analyzeSpeech(_recognizedText);

    // ✅ Step 2: Generate intelligent sentence completions
    final suggestions =
        await _aiService.getSentenceCompletions(_recognizedText);

    // ✅ Step 3: Save to Firestore
    await _saveFeedbackToFirestore(analysis, suggestions, _recognizedText);

    // ✅ Step 4: Navigate to Feedback screen
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/feedback');
    }
  }

  Future<void> _saveFeedbackToFirestore(
    Map<String, dynamic> analysis,
    List<String> suggestions,
    String transcript,
  ) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await FirebaseFirestore.instance.collection('feedback').add({
        'userId': user.uid,
        'timestamp': FieldValue.serverTimestamp(),
        'duration': _recordingSeconds,
        'fluencyScore': (analysis['fluencyScore'] * 100).toStringAsFixed(1),
        'confidenceLevel': (analysis['confidence'] * 100).toStringAsFixed(1),
        'grammarScore': (analysis['grammarScore'] * 100).toStringAsFixed(1),
        'suggestions': suggestions.join("\n"),
        'transcript': transcript,
        'feedback': analysis['feedback'],
      });

      _showSnackBar("✅ Feedback saved successfully!");
    } catch (e) {
      _showSnackBar("❌ Firestore error: $e");
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(title: const Text("AI Recording Session")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _isListening ? "Listening..." : "Tap the mic to start speaking",
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _toggleRecording,
                icon: Icon(_isListening ? Icons.stop : Icons.mic, size: 28),
                label: Text(_isListening ? "Stop" : "Start Recording"),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
              const SizedBox(height: 20),
              Text("⏱ Duration: $_recordingSeconds sec"),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Colors.grey.shade300, blurRadius: 6)
                  ],
                ),
                child: Text(
                  _recognizedText.isEmpty
                      ? "Your speech will appear here..."
                      : _recognizedText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
