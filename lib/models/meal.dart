/// Represents a full meal returned by TheMealDB /lookup endpoint.
class Meal {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final String? youtubeUrl;
  final String? sourceUrl;
  final String? tags;
  final List<IngredientMeasure> ingredientMeasures;

  const Meal({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    this.youtubeUrl,
    this.sourceUrl,
    this.tags,
    required this.ingredientMeasures,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <IngredientMeasure>[];
    for (int i = 1; i <= 20; i++) {
      final ingredient = (json['strIngredient$i'] as String?)?.trim() ?? '';
      final measure = (json['strMeasure$i'] as String?)?.trim() ?? '';
      if (ingredient.isNotEmpty) {
        ingredients.add(IngredientMeasure(
          ingredient: ingredient,
          measure: measure,
        ));
      }
    }

    return Meal(
      id: json['idMeal'] as String,
      name: (json['strMeal'] as String?) ?? '',
      category: (json['strCategory'] as String?) ?? '',
      area: (json['strArea'] as String?) ?? '',
      instructions: (json['strInstructions'] as String?) ?? '',
      thumbnail: (json['strMealThumb'] as String?) ?? '',
      youtubeUrl: json['strYoutube'] as String?,
      sourceUrl: json['strSource'] as String?,
      tags: json['strTags'] as String?,
      ingredientMeasures: ingredients,
    );
  }

  /// Returns the YouTube video ID if a valid YouTube URL is present.
  String? get youtubeVideoId {
    if (youtubeUrl == null || youtubeUrl!.isEmpty) return null;
    final uri = Uri.tryParse(youtubeUrl!);
    return uri?.queryParameters['v'];
  }

  List<String> get tagList =>
      tags?.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList()
          ?? [];
}

/// A single ingredient + measurement pair.
class IngredientMeasure {
  final String ingredient;
  final String measure;

  const IngredientMeasure({required this.ingredient, required this.measure});

  String get thumbnailUrl =>
      'https://www.themealdb.com/images/ingredients/${Uri.encodeComponent(ingredient)}-Small.png';
}

/// Simplified meal used in list/search results (no instructions).
class MealSummary {
  final String id;
  final String name;
  final String thumbnail;

  const MealSummary({
    required this.id,
    required this.name,
    required this.thumbnail,
  });

  factory MealSummary.fromJson(Map<String, dynamic> json) => MealSummary(
        id: json['idMeal'] as String,
        name: (json['strMeal'] as String?) ?? '',
        thumbnail: (json['strMealThumb'] as String?) ?? '',
      );

  /// Build a MealSummary from a full Meal.
  factory MealSummary.fromMeal(Meal meal) => MealSummary(
        id: meal.id,
        name: meal.name,
        thumbnail: meal.thumbnail,
      );
}
