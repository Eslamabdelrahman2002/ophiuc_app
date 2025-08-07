import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  final String _apiKey = 'AIzaSyDIW2qepKYFY2KNEd0CM8hop6nFPNxtSvQ';

  Future<String> sendMessage(String userMessage) async {
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$_apiKey',
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {
                "text": "أنت تتحدث مع دكتور مختص في اضطرابات النوم. استخدم لغة طبية بسيطة في الردود."
              },
              {
                "text": userMessage
              }
            ]
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final text = data['candidates'][0]['content']['parts'][0]['text'];
      return text;
    } else {
      throw Exception('API Error: ${response.body}');
    }
  }
}
