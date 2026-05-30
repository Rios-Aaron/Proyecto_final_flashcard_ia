import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static const String _apiKey = 'API IA';

  static const String _apiUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  Future<List<Map<String, String>>> generateFlashcards(
    String topic,
    int cantidad,
  ) async {
    final prompt =
        '''
Genera exactamente $cantidad flashcards sobre:
"$topic"

Responde únicamente con JSON válido, sin markdown.

Formato exacto:
{
  "flashcards": [
    {
      "question": "Pregunta",
      "answer": "Respuesta"
    }
  ]
}
''';

    try {
      final response = await http
          .post(
            Uri.parse(_apiUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_apiKey',
            },
            body: jsonEncode({
              "model": "llama-3.1-8b-instant",
              "messages": [
                {
                  "role": "system",
                  "content":
                      "Eres un experto educativo. Siempre respondes solo con JSON válido.",
                },
                {"role": "user", "content": prompt},
              ],
              "temperature": 0.4,
              "max_tokens": 2000,
            }),
          )
          .timeout(const Duration(seconds: 40));

      print("STATUS GROQ: ${response.statusCode}");
      print("BODY GROQ: ${response.body}");

      if (response.statusCode == 429) {
        throw Exception('Límite de uso excedido. Intenta más tarde.');
      }

      if (response.statusCode != 200) {
        throw Exception('Error API ${response.statusCode}: ${response.body}');
      }

      final data = jsonDecode(response.body);
      final text = data['choices'][0]['message']['content'];

      final cleanText = text
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      final parsed = jsonDecode(cleanText);
      final flashcards = parsed['flashcards'] as List;

      return flashcards
          .map<Map<String, String>>(
            (f) => {
              'question': f['question'].toString(),
              'answer': f['answer'].toString(),
            },
          )
          .toList();
    } catch (e) {
      print("ERROR REAL EN GROQ:");
      print(e);
      throw Exception(e.toString());
    }
  }
}
