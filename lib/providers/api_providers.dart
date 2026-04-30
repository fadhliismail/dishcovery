import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/meal.dart';
import '../models/category.dart';

// ── Service singleton ──────────────────────────────────────────────────────

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

// ── Categories ─────────────────────────────────────────────────────────────

final categoriesProvider = FutureProvider<List<MealCategory>>((ref) {
  return ref.watch(apiServiceProvider).getCategories();
});

/// The currently selected category filter (null = no filter).
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// ── Search ─────────────────────────────────────────────────────────────────

/// The current text in the search bar.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Results for the active search query.
final searchResultsProvider =
    FutureProvider<List<MealSummary>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return [];
  return ref.watch(apiServiceProvider).searchMeals(query);
});

/// Results filtered by the selected category.
final categoryMealsProvider =
    FutureProvider<List<MealSummary>>((ref) async {
  final category = ref.watch(selectedCategoryProvider);
  if (category == null) return [];
  return ref.watch(apiServiceProvider).getMealsByCategory(category);
});

// ── Meal detail ────────────────────────────────────────────────────────────

final mealDetailProvider =
    FutureProvider.family<Meal?, String>((ref, id) async {
  return ref.watch(apiServiceProvider).getMealById(id);
});
