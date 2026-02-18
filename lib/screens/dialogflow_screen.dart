import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../services/dialogflow_service.dart';

class DialogflowScreen extends StatefulWidget {
  const DialogflowScreen({super.key});

  @override
  State<DialogflowScreen> createState() => _DialogflowScreenState();
}

class _DialogflowScreenState extends State<DialogflowScreen> {
  final DialogflowService _service = DialogflowService();
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _stt = stt.SpeechToText();
  final TextEditingController _controller = TextEditingController();

  bool _listening = false;
  List<String> _options = [];

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.4);
  }

  Future<void> _speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _controller.clear();

    final res = await _service.sendTextQuery(text: text);

    setState(() {
      _options =
          res.text.split('\n').where((e) => e.trim().isNotEmpty).toList();
    });
  }

  Future<void> _mic() async {
    if (!_listening) {
      await _stt.initialize();
      _stt.listen(onResult: (r) {
        if (r.finalResult) {
          _controller.text = r.recognizedWords;
          _send();
        }
      });
      setState(() => _listening = true);
    } else {
      await _stt.stop();
      setState(() => _listening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Speech Fluency Practice'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Expanded(
            child: _options.isEmpty
                ? const Center(
                    child: Text(
                      'Speak or type to get sentence options',
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _options.length,
                    itemBuilder: (_, i) {
                      return GestureDetector(
                        onTap: () => _speak(_options[i]),
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.blue),
                          ),
                          child: Text(
                            _options[i],
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          _inputBar(),
        ],
      ),
    );
  }

  Widget _inputBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        children: [
          IconButton(
            icon: Icon(_listening ? Icons.mic_off : Icons.mic),
            color: Colors.red,
            onPressed: _mic,
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(hintText: 'Speak or type here'),
              onSubmitted: (_) => _send(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _send,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tts.stop();
    _stt.stop();
    _controller.dispose();
    super.dispose();
  }
}
