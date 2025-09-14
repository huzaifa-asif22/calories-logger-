import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/food_entry.dart';

class OpenAIService {
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';

  final String apiKey;

  OpenAIService({required this.apiKey});

  Future<FoodEntry> analyzeText(String text) async {
    if (apiKey.isEmpty) {
      throw Exception('API key not configured');
    }

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'user',
              'content':
                  'Analyze this food: "$text" and provide the total calories, protein (g), carbs (g), and fat (g). Respond in this exact JSON format: {"name": "food description", "calories": number, "protein": number, "carbs": number, "fat": number}',
            },
          ],
          'max_tokens': 200,
        }),
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Failed to analyze food: $e');
    }
  }

  Future<FoodEntry> analyzeImage(File imageFile) async {
    if (apiKey.isEmpty) {
      throw Exception('API key not configured');
    }

    try {
      List<int> imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4-vision-preview',
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'text',
                  'text':
                      'Analyze this food image and provide the total calories, protein (g), carbs (g), and fat (g). Also identify the main food items. Respond in this exact JSON format: {"name": "food description", "calories": number, "protein": number, "carbs": number, "fat": number}',
                },
                {
                  'type': 'image_url',
                  'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
                },
              ],
            },
          ],
          'max_tokens': 300,
        }),
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Failed to analyze image: $e');
    }
  }

  FoodEntry _handleResponse(http.Response response) {
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data['choices'][0]['message']['content'];

      try {
        final foodData = jsonDecode(content);
        return FoodEntry.fromJson(foodData);
      } catch (e) {
        throw Exception('Failed to parse nutrition data');
      }
    } else if (response.statusCode == 429) {
      throw Exception('API rate limit reached. Please try again in a few moments.');
    } else if (response.statusCode == 401) {
      throw Exception('Invalid API key. Please check your OpenAI API configuration.');
    } else if (response.statusCode == 500 || response.statusCode == 503) {
      throw Exception('OpenAI service is temporarily unavailable. Please try again later.');
    } else {
      throw Exception('API Error: ${response.statusCode}');
    }
  }
}