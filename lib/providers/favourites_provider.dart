import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';
import 'api_providers.dart';

// ── Persistence ────────────────────────────────────────────────────────────

const _kFavouritesKey = 'dishcovery_favourites';

/// Loads the set of saved meal IDs from SharedPreferences.
final sharedPreferencesProvider =
    FutureProvider<SharedPreferences>((ref) => SharedPreferences.getInstance());

// ── Notifier ───────────────────────────────────────────────────────────────

class FavouritesNotifier extends StateNotifier<Set<String>> {
  FavouritesNotifier(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;

  static Set<String> _load(SharedPreferences prefs) {
    final stored = prefs.getStringList(_kFavouritesKey) ?? [];
    return stored.toSet();
  }

  bool isFavourite(String mealId) => state.contains(mealId);

  Future<void> toggle(String mealId) async {
    if (state.contains(mealId)) {
      state = {...state}..remove(mealId);
    } else {
      state = {...state, mealId};
    }
    await _prefs.setStringList(_kFavouritesKey, state.toList());
  }
}

/// Provides the set of favourite meal IDs.
/// Returns null while SharedPreferences is loading.
final favouritesProvider =
    StateNotifierProvider<FavouritesNotifier, Set<String>>((ref) {
  // This will throw if prefs aren't ready — wrap your widget with
  // ProviderScope and call ref.watch(sharedPreferencesProvider) first.
  final prefs = ref.watch(sharedPreferencesProvider).requireValue;
  return FavouritesNotifier(prefs);
});

/// Fetches full Meal objects for all favourited IDs.
final favouriteMealsProvider =
    FutureProvider<List<Meal>>((ref) async {
  final ids = ref.watch(favouritesProvider);
  if (ids.isEmpty) return [];
  final api = ref.watch(apiServiceProvider);
  final meals = await Future.wait(
    ids.map((id) => api.getMealById(id)),
  );
  return meals.whereType<Meal>().toList();
});
