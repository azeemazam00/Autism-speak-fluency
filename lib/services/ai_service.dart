import 'dart:convert';
import 'package:http/http.dart' as http;
import '../secrets.dart';

class AIService {
  // ✅ Updated base URL (old api-inference is deprecated)
  final String _modelUrl =
      "https://router.huggingface.co/hf-inference/models/gpt2";

  Future<String> completeSentence(String inputText) async {
    try {
      final response = await http.post(
        Uri.parse(_modelUrl),
        headers: {
          "Authorization": "Bearer $huggingFaceToken", // your HF token
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "inputs": inputText,
          "parameters": {
            "max_new_tokens": 60,
            "temperature": 0.7,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // ✅ New API returns a dict, not a list
        if (data is Map && data.containsKey("generated_text")) {
          return data["generated_text"];
        } else if (data is List && data.isNotEmpty && data[0]["generated_text"] != null) {
          return data[0]["generated_text"];
        } else {
          return "AI did not return any completion.";
        }
      } else {
        print("❌ API Error ${response.statusCode}: ${response.body}");
        return "Error ${response.statusCode}: ${response.reasonPhrase}";
      }
    } catch (e) {
      print("⚠️ Exception while contacting AI: $e");
      return "Network or API error occurred.";
    }
  }
}
