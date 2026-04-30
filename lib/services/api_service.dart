import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants.dart';
import '../models/meal.dart';
import '../models/category.dart';

/// All network calls to TheMealDB.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  // ── Meals ──────────────────────────────────────────────────────────────

  /// Search meals by name. Returns an empty list when nothing matches.
  Future<List<MealSummary>> searchMeals(String query) async {
    if (query.trim().isEmpty) return [];
    final response =
        await _client.get(Uri.parse(ApiConstants.searchByName(query)));
    _checkStatus(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'];
    if (meals == null) return [];
    return (meals as List)
        .map((m) => MealSummary.fromJson(m as Map<String, dynamic>))
        .toList();
  }

  /// Filter meals by category name.
  Future<List<MealSummary>> getMealsByCategory(String category) async {
    final response = await _client
        .get(Uri.parse(ApiConstants.filterByCategory(category)));
    _checkStatus(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'];
    if (meals == null) return [];
    return (meals as List)
        .map((m) => MealSummary.fromJson(m as Map<String, dynamic>))
        .toList();
  }

  /// Fetch full meal details by ID.
  Future<Meal?> getMealById(String id) async {
    final response =
        await _client.get(Uri.parse(ApiConstants.mealById(id)));
    _checkStatus(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'];
    if (meals == null || (meals as List).isEmpty) return null;
    return Meal.fromJson(meals.first as Map<String, dynamic>);
  }

  // ── Categories ─────────────────────────────────────────────────────────

  /// Fetch all meal categories.
  Future<List<MealCategory>> getCategories() async {
    final response =
        await _client.get(Uri.parse(ApiConstants.categories));
    _checkStatus(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final cats = data['categories'];
    if (cats == null) return [];
    return (cats as List)
        .map((c) => MealCategory.fromJson(c as Map<String, dynamic>))
        .toList();
  }

  // ── Helpers ────────────────────────────────────────────────────────────

  void _checkStatus(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Request failed: ${response.statusCode}',
      );
    }
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  const ApiException({required this.statusCode, required this.message});

  @override
  String toString() => 'ApiException($statusCode): $message';
}
