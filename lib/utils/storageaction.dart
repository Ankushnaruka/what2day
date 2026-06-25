import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String todosKey = "todos";

  static Future<void> saveTodos(
    List<Map<String, dynamic>> todos,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Calculate the date exactly 15 days ago from right now
    final cutoffDate = DateTime.now().subtract(const Duration(days: 15));

    final data = todos
        .where((todo) {
          final setAt = todo["setAt"] as DateTime;
          // Only include to-dos where setAt is newer than 15 days ago
          // Change to `setAt.isBefore(cutoffDate)` if you want older ones instead
          return setAt.isAfter(cutoffDate); 
        })
        .map((todo) {
          return {
            ...todo,
            "createdAt": (todo["createdAt"] as DateTime).toIso8601String(),
            "setAt": (todo["setAt"] as DateTime).toIso8601String(),
          };
        })
        .toList();

    await prefs.setString(
      todosKey,
      jsonEncode(data),
    );
  }

  static Future<List<Map<String, dynamic>>> loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(todosKey);

    if (jsonString == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(jsonString);
    final cutoffDate = DateTime.now().subtract(const Duration(days: 15));
    
    final validTodos = <Map<String, dynamic>>[];

    for (var item in decoded) {
      // Create a mutable copy of the map
      final todo = Map<String, dynamic>.from(item);
      final setAt = DateTime.parse(todo["setAt"]);

      // Filter out stale data that might still be in SharedPreferences
      if (setAt.isAfter(cutoffDate)) {
        todo["createdAt"] = DateTime.parse(todo["createdAt"]);
        todo["setAt"] = setAt;
        validTodos.add(todo);
      }
    }

    return validTodos;
  }

  static Future<void> clearTodos() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(todosKey);
  }
}