import 'dart:convert';
import 'package:http/http.dart' as http;
import '../secrets.dart';

class HuggingFaceService {
  // Simple local AI that doesn't require external APIs
  static String get _apiKey => huggingFaceToken;

  Future<bool> testConnection() async {
    // For local AI, we're always "connected"
    return true;
  }

  Future<List<String>> getSentenceCompletions(String inputText) async {
    try {
      print('🤖 Using Local AI for: "$inputText"');

      // Use our intelligent local response system
      final responses = _getIntelligentResponses(inputText);

      return responses;
    } catch (e) {
      print('💥 Local AI Error: $e');
      return [
        '🌟 Practice Tip: Speak clearly and take your time',
        '💡 Try: "I want to..." or "My favorite..."',
        '🎯 Remember: Practice makes perfect!'
      ];
    }
  }

  List<String> _getIntelligentResponses(String inputText) {
    final text = inputText.toLowerCase().trim();

    // Common speech patterns for autism therapy
    final responseMap = {
      // Basic needs and wants
      'i want': [
        'to go to the park',
        'to eat some food',
        'to play with toys',
        'to watch a movie',
        'to read a book',
        'to take a break'
      ],
      'i need': [
        'help with this',
        'more time to think',
        'to practice more',
        'to take a deep breath',
        'to start over'
      ],
      'i like': [
        'playing games',
        'listening to music',
        'drawing pictures',
        'eating pizza',
        'watching cartoons',
        'playing outside'
      ],
      'i feel': [
        'happy today',
        'excited to learn',
        'proud of myself',
        'ready to practice',
        'a little nervous',
        'comfortable speaking'
      ],
      'can i': [
        'have a turn',
        'try again',
        'ask for help',
        'take a break',
        'practice more'
      ],
      'my favorite': [
        'color is blue',
        'food is pasta',
        'animal is dog',
        'game is soccer',
        'subject is math',
        'hobby is drawing'
      ],
      'hello': [
        'Hi there! How are you feeling today?',
        'Hello! Ready to practice speaking?',
        'Hi! What would you like to talk about?'
      ],
      'how are': [
        'I\'m great! Thanks for asking.',
        'Doing well! Ready to help you practice.',
        'I\'m good! How are you feeling?'
      ],
      'thank you': [
        'You\'re welcome! You\'re doing great!',
        'No problem! Keep up the good work!',
        'You\'re welcome! I\'m proud of your progress!'
      ]
    };

    // Find the best matching pattern
    for (final pattern in responseMap.keys) {
      if (text.contains(pattern)) {
        final responses = responseMap[pattern]!;
        return responses
            .map((response) => '💡 Try: "$pattern $response"')
            .toList();
      }
    }

    // Check for question patterns
    if (text.contains('?') ||
        text.startsWith('what') ||
        text.startsWith('where') ||
        text.startsWith('when') ||
        text.startsWith('why') ||
        text.startsWith('how')) {
      return [
        '❓ That\'s a great question!',
        '🤔 Let me think about that...',
        '💭 Interesting question! What do you think?',
        '🎯 Good question! Try asking it in a different way.'
      ];
    }

    // Check for emotional expressions
    if (text.contains('sad') ||
        text.contains('angry') ||
        text.contains('frustrated')) {
      return [
        '😔 It\'s okay to feel that way sometimes.',
        '💪 You\'re strong for expressing your feelings.',
        '🌈 Things will get better. Keep practicing!',
        '🤗 I\'m here to help you through this.'
      ];
    }

    if (text.contains('happy') ||
        text.contains('excited') ||
        text.contains('good')) {
      return [
        '😊 That\'s wonderful to hear!',
        '🎉 Great! Your positive attitude helps a lot!',
        '🌟 I\'m so glad you\'re feeling good!',
        '💫 Your happiness makes practice more fun!'
      ];
    }

    // Default encouraging responses based on sentence length
    final wordCount = text.split(' ').length;
    if (wordCount <= 3) {
      return [
        '🎯 Good start! Try adding more words.',
        '💪 Short and clear! Now make it longer.',
        '🌟 You can do it! Add some details.',
        '📝 Example: "I want to go to the park"'
      ];
    } else if (wordCount <= 6) {
      return [
        '✅ Great sentence! Very clear.',
        '💫 Well done! Your speech is improving.',
        '🚀 Excellent! Try making it even longer.',
        '🌈 Perfect! You\'re communicating well.'
      ];
    } else {
      return [
        '🎊 Amazing! That was a complete sentence!',
        '🏆 Fantastic! Your speech is very clear.',
        '💎 Wonderful! You expressed yourself well.',
        '⭐ Outstanding! Keep up the great work!'
      ];
    }
  }

  Future<Map<String, dynamic>> analyzeSpeech(String text) async {
    try {
      final wordCount = text.split(' ').length;
      final grammarScore = _calculateGrammarScore(text);
      final fluencyScore = _calculateFluencyScore(text);

      String feedback;
      if (wordCount > 8 && fluencyScore > 0.7) {
        feedback =
            'Excellent! Your speech is clear, fluent, and well-structured.';
      } else if (wordCount > 4 && fluencyScore > 0.5) {
        feedback = 'Very good! Your communication is clear and understandable.';
      } else if (wordCount > 2) {
        feedback =
            'Good effort! With practice, your speech will become even clearer.';
      } else {
        feedback =
            'Great start! Try to use more words to express your thoughts.';
      }

      return {
        'confidence':
            (grammarScore * 0.4 + fluencyScore * 0.4 + 0.2).clamp(0.0, 1.0),
        'grammarScore': grammarScore,
        'fluencyScore': fluencyScore,
        'wordCount': wordCount,
        'feedback': feedback,
      };
    } catch (e) {
      return {
        'confidence': 0.8,
        'grammarScore': 0.7,
        'fluencyScore': 0.7,
        'wordCount': text.split(' ').length,
        'feedback': 'Great effort! Your practice is making a difference.',
      };
    }
  }

  double _calculateGrammarScore(String text) {
    if (text.isEmpty) return 0.3;

    final words = text.split(' ');
    double score = 0.5;

    // Sentence structure points
    if (text.endsWith('.') || text.endsWith('!') || text.endsWith('?'))
      score += 0.2;
    if (words.length > 3) score += 0.2;
    if (text.isNotEmpty && text[0] == text[0].toUpperCase()) score += 0.1;

    return score.clamp(0.0, 1.0);
  }

  double _calculateFluencyScore(String text) {
    if (text.isEmpty) return 0.3;

    final words = text.split(' ');
    double score = 0.5;

    // Fluency indicators
    if (words.length >= 4) score += 0.2;
    if (!text.contains('  ')) score += 0.2; // No double spaces
    if (text.length > 10) score += 0.1;

    return score.clamp(0.0, 1.0);
  }
}
