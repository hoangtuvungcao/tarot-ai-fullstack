import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tarot_models.dart';

class HistoryService {
  static const String _key = 'reading_history';

  Future<void> saveReading(
    String question,
    TarotReading reading, {
    String? userName,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_key) ?? [];

      final entry = {
        'question': question,
        'user_name': userName,
        'date': DateTime.now().toIso8601String(),
        'reading': {
          'cards': reading.cards
              .map(
                (c) => {
                  'name': c.name,
                  'number': c.number,
                  'arcana': c.arcana,
                  'suit': c.suit,
                  'img': c.img,
                },
              )
              .toList(),
          'interpretation': reading.interpretation,
        },
      };

      historyJson.insert(0, jsonEncode(entry));

      // Keep only last 20 readings
      if (historyJson.length > 20) {
        historyJson.removeRange(20, historyJson.length);
      }

      await prefs.setStringList(_key, historyJson);
    } catch (e) {
      debugPrint('Error saving reading: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_key) ?? [];
      return historyJson
          .map((s) => jsonDecode(s) as Map<String, dynamic>)
          .toList();
    } catch (e) {
      debugPrint('Error getting history: $e');
      return [];
    }
  }
}
