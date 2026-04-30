/// TheMealDB API – free tier, no key required.
/// Docs: https://www.themealdb.com/api.php
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// Search meals by name  e.g. ?s=chicken
  static String searchByName(String query) =>
      '$baseUrl/search.php?s=${Uri.encodeComponent(query)}';

  /// Filter meals by category  e.g. ?c=Seafood
  static String filterByCategory(String category) =>
      '$baseUrl/filter.php?c=${Uri.encodeComponent(category)}';

  /// Fetch a single meal by ID
  static String mealById(String id) => '$baseUrl/lookup.php?i=$id';

  /// All categories
  static const String categories = '$baseUrl/categories.php';
}
