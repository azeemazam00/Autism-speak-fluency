import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class RealTimeSpeechScreen extends StatefulWidget {
  const RealTimeSpeechScreen({super.key});

  @override
  State<RealTimeSpeechScreen> createState() => _RealTimeSpeechScreenState();
}

class _RealTimeSpeechScreenState extends State<RealTimeSpeechScreen> {
  // ---------------- FIREBASE ----------------
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final User? _user = FirebaseAuth.instance.currentUser;

  // ---------------- CONTROLLERS ----------------
  final TextEditingController _textController = TextEditingController();

  // ---------------- SPEECH ----------------
  final FlutterTts _flutterTts = FlutterTts();
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  bool _isListening = false;
  String _voiceGender = 'female';
  int _speechStartMs = 0;

  // ---------------- DYNAMIC VOICES ----------------
  List<dynamic> _availableVoices = [];
  String? _maleVoice;
  String? _femaleVoice;

  // ---------------- SUGGESTIONS ----------------
  List<String> _suggestions = [];
  Timer? _typingTimer;

  // ---------------- ANALYTICS ----------------
  int _lastWordCount = 0;
  int _lastFillerCount = 0;
  double _fluencyScore = 0.0;

  // ---------------- INIT ----------------
  @override
  void initState() {
    super.initState();
    _initializeUserSession();
    _initTts();
  }

  // ---------------- TTS ----------------
  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.45);
    await _flutterTts.setPitch(1.0);

    _availableVoices = await _flutterTts.getVoices ?? [];

    for (var voice in _availableVoices) {
      final name = voice['name'].toString().toLowerCase();
      final locale = voice['locale'];

      if (locale == 'en-US') {
        if (_maleVoice == null && name.contains('male'))
          _maleVoice = voice['name'];
        if (_femaleVoice == null && name.contains('female'))
          _femaleVoice = voice['name'];
      }
    }

    _femaleVoice ??=
        _availableVoices.isNotEmpty ? _availableVoices.first['name'] : null;
    _maleVoice ??= _femaleVoice;
    _setVoice();
  }

  Future<void> _setVoice() async {
    final selected = _voiceGender == 'male' ? _maleVoice : _femaleVoice;
    if (selected == null) return;
    await _flutterTts.setVoice({"name": selected, "locale": "en-US"});
  }

  // ---------------- SESSION ----------------
  Future<void> _initializeUserSession() async {
    if (_user == null) return;
    await _firestore.collection('userSessions').add({
      'userId': _user!.uid,
      'sessionStart': FieldValue.serverTimestamp(),
      'appName': 'Autism Speak Fluency',
    });
  }

  // ---------------- SPEECH ACTIONS ----------------
  Future<void> _startListening() async {
    bool available = await _speechToText.initialize();
    if (!available) return;
    _speechStartMs = DateTime.now().millisecondsSinceEpoch;
    setState(() => _isListening = true);

    _speechToText.listen(
      onResult: (result) {
        setState(() {
          _textController.text = result.recognizedWords;
        });
        _onTextChanged(result.recognizedWords);
      },
    );
  }

  Future<void> _stopListening() async {
    await _speechToText.stop();
    setState(() => _isListening = false);
    final duration = DateTime.now().millisecondsSinceEpoch - _speechStartMs;
    await _saveSpeechAnalytics(_textController.text, duration);
  }

  Future<void> _speakText(String text) async {
    if (text.trim().isEmpty) return;
    await _flutterTts.stop();
    await _flutterTts.speak(text);
  }

  // ---------------- TEXT & SUGGESTIONS ----------------
  void _onTextChanged(String text) {
    _typingTimer?.cancel();
    if (text.trim().isEmpty) {
      setState(() => _suggestions.clear());
      return;
    }
    _typingTimer = Timer(const Duration(milliseconds: 600), () {
      setState(() {
        _suggestions = [
          "I want to improve my communication skills",
          "I feel confident when I practice speaking",
          "Can you help me speak clearly?",
          "I am learning to express myself better",
          "I like practicing my speech daily",
        ];
      });
    });
  }

  void _useSuggestion(String suggestion) {
    setState(() {
      _textController.text = suggestion;
      _suggestions.clear();
    });
    _speakText(suggestion);
  }

  void _clearText() {
    setState(() {
      _textController.clear();
      _suggestions.clear();
    });
  }

  // ---------------- ANALYTICS ----------------
  Future<void> _saveSpeechAnalytics(String text, int durationMs) async {
    if (_user == null || text.trim().isEmpty) return;

    final words = text.trim().split(RegExp(r'\s+'));
    final uniqueWords = words.toSet();
    final fillerWords =
        words.where((w) => ['um', 'uh', 'like'].contains(w.toLowerCase()));

    // Simple ML-based fluency score (0-100)
    double wpm = durationMs > 0 ? (words.length * 60000 / durationMs) : 0;
    double lexicalDiversity =
        words.isNotEmpty ? uniqueWords.length / words.length : 0;
    double fillerPenalty = 1 - (fillerWords.length / (words.length + 1));
    _fluencyScore =
        (wpm / 150 * 40 + lexicalDiversity * 30 + fillerPenalty * 30)
            .clamp(0, 100);

    _lastWordCount = words.length;
    _lastFillerCount = fillerWords.length;

    await _firestore
        .collection('autismSpeakUsers')
        .doc(_user!.uid)
        .collection('speechSessions')
        .doc(const Uuid().v4())
        .set({
      'spokenText': text,
      'wordCount': words.length,
      'characterCount': text.length,
      'speechDurationMs': durationMs,
      'wordsPerMinute': wpm,
      'uniqueWordCount': uniqueWords.length,
      'repeatedWords': words.length - uniqueWords.length,
      'fillerWordCount': fillerWords.length,
      'lexicalDiversity': lexicalDiversity,
      'fluencyScore': _fluencyScore,
      'voiceGenderUsed': _voiceGender,
      'timestamp': FieldValue.serverTimestamp(),
      'appName': 'Autism Speak Fluency',
    });

    setState(() {}); // Update charts and feedback
  }

  // ---------------- DISPOSE ----------------
  @override
  void dispose() {
    _typingTimer?.cancel();
    _textController.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Autism Speak Fluency'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2A52BE),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------- SPEECH PANEL ----------------
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.hearing, color: Color(0xFF2A52BE)),
                        const SizedBox(width: 6),
                        const Text(
                          'Speech Interaction',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        Text(
                          _voiceGender.toUpperCase(),
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Female Voice'),
                            selected: _voiceGender == 'female',
                            onSelected: (_) {
                              setState(() => _voiceGender = 'female');
                              _setVoice();
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Male Voice'),
                            selected: _voiceGender == 'male',
                            onSelected: (_) {
                              setState(() => _voiceGender = 'male');
                              _setVoice();
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _textController,
                      maxLines: 2,
                      onChanged: _onTextChanged,
                      decoration: InputDecoration(
                        hintText: 'Speak or type your message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: _clearText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: Icon(
                              _isListening ? Icons.mic : Icons.mic_none,
                            ),
                            label:
                                Text(_isListening ? 'Listening...' : 'Speak'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isListening
                                  ? Colors.red
                                  : const Color(0xFF2A52BE),
                            ),
                            onPressed: () => _isListening
                                ? _stopListening()
                                : _startListening(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.volume_up),
                            label: const Text('Listen'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            onPressed: () => _speakText(_textController.text),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ---------------- SUGGESTIONS ----------------
            if (_suggestions.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Suggestions:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _suggestions.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(_suggestions[index]),
                        trailing: const Icon(Icons.touch_app),
                        onTap: () => _useSuggestion(_suggestions[index]),
                      );
                    },
                  ),
                ],
              ),

            const SizedBox(height: 12),

            // ---------------- PROGRESS & FLUENCY ----------------
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Fluency Score & Analytics',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: _fluencyScore / 100,
                      minHeight: 12,
                      backgroundColor: Colors.grey[300],
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Fluency Score: ${_fluencyScore.toStringAsFixed(1)} / 100',
                    ),
                    const SizedBox(height: 6),
                    Text('Last spoken words: $_lastWordCount'),
                    Text('Filler words: $_lastFillerCount'),
                    Text('Voice: $_voiceGender'),
                    const SizedBox(height: 8),
                    // Simple therapist feedback
                    Text(
                      _fluencyScore > 75
                          ? 'Therapist Feedback: Excellent! Keep practicing daily.'
                          : _fluencyScore > 50
                              ? 'Therapist Feedback: Good, but try to reduce filler words.'
                              : 'Therapist Feedback: Focus on clear pronunciation and fluency.',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
