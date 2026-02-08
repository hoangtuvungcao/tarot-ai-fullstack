import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tarot_models.dart';

class ApiService {
  static const String baseUrl =
      'https://3fe568.vutrungocrong.fun'; // Change to actual IP for mobile

  Future<TarotReading> getReading(
    String question, {
    int cardCount = 3,
    DateTime? dateOfBirth,
    List<int>? selectedCards,
    String? userName,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/read'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'question': question,
        'card_count': cardCount,
        'birth_date': dateOfBirth?.toIso8601String(),
        'selected_cards': selectedCards,
        'user_name': userName,
      }),
    );

    if (response.statusCode == 200) {
      // Handle potentially non-UTF8 responses if needed, but FastAPI defaults to UTF8
      return TarotReading.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to load reading: ${response.body}');
    }
  }

  String getImageUrl(String imgPath) {
    return '$baseUrl$imgPath';
  }
}
