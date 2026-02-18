import 'package:flutter/material.dart';
import '../services/huggingface_service.dart';

class AITestScreen extends StatefulWidget {
  const AITestScreen({super.key});

  @override
  State<AITestScreen> createState() => _AITestScreenState();
}

class _AITestScreenState extends State<AITestScreen> {
  final HuggingFaceService _hfService = HuggingFaceService();
  final TextEditingController _textController = TextEditingController();
  String _result = 'Test results will appear here...';
  bool _isLoading = false;

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _result = 'Testing connection to Hugging Face...';
    });

    final isConnected = await _hfService.testConnection();
    
    if (mounted) {
      setState(() {
        _isLoading = false;
        _result = isConnected 
            ? '✅ Connected to Hugging Face API successfully!\n\nYour token with Write permissions is working!'
            : '❌ Failed to connect to Hugging Face API\n\nCheck your token and internet connection.';
      });
    }
  }

  Future<void> _getSuggestions() async {
    if (_textController.text.isEmpty) {
      setState(() {
        _result = 'Please enter some text first.';
      });
      return;
    }
    
    setState(() {
      _isLoading = true;
      _result = 'Getting AI suggestions...';
    });

    final suggestions = await _hfService.getSentenceCompletions(_textController.text);
    
    if (mounted) {
      setState(() {
        _isLoading = false;
        _result = '🤖 AI Suggestions:\n${suggestions.map((s) => '• $s').join('\n')}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Integration Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: 'Enter a sentence to test',
                border: OutlineInputBorder(),
                hintText: 'e.g., "I want to go to the..."',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            
            if (_isLoading)
              const Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 10),
                  Text('Communicating with AI...'),
                ],
              )
            else
              Column(
                children: [
                  ElevatedButton(
                    onPressed: _testConnection,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('Test Connection'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _getSuggestions,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('Get AI Suggestions'),
                  ),
                ],
              ),
            
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _result,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}