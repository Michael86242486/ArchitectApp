import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/plan_model.dart';

class GeminiService {
  static const String _apiKeyKey = 'gemini_api_key';

  static Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_apiKeyKey);
  }

  static Future<void> saveApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyKey, key);
  }

  static Future<void> clearApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_apiKeyKey);
  }

  static Future<List<RoomSize>> generateBlueprint({
    required double landArea,
    required int rooms,
    required int floors,
    required String buildingType,
  }) async {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('No Gemini API key configured');
    }

    final prompt = '''
You are an architect. Given a land area of $landArea square meters, $rooms rooms, $floors floors, and building type $buildingType, 
suggest a room layout. Respond ONLY with a JSON array of objects, each with "name", "width" (meters), "height" (meters).
Include: Living Room, Kitchen, bedrooms, bathrooms, and a toilet. Total should fit within ${landArea * 0.35} sq meters.
Example: [{"name":"Living Room","width":5.0,"height":4.0},{"name":"Kitchen","width":3.5,"height":3.0}]
''';

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=$apiKey',
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ]
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gemini API error: ${response.statusCode} ${response.body}');
    }

    final data = jsonDecode(response.body);
    final text = data['candidates'][0]['content']['parts'][0]['text'] as String;

    // Extract JSON array from response (may be wrapped in markdown)
    final jsonMatch = RegExp(r'\[.*\]', dotAll: true).firstMatch(text);
    if (jsonMatch == null) {
      throw Exception('No JSON array found in Gemini response');
    }

    final List<dynamic> parsed = jsonDecode(jsonMatch.group(0)!);
    return parsed.map((e) {
      return RoomSize(
        name: e['name'] as String,
        width: (e['width'] as num).toDouble(),
        height: (e['height'] as num).toDouble(),
      );
    }).toList();
  }
}
EOF
echo "created"