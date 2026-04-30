# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
flutter run                    # run on connected device / simulator
flutter run -d chrome          # run as web app
flutter test                   # run all tests
flutter test test/path/to_test.dart  # run a single test file
flutter analyze                # lint (uses flutter_lints)
flutter build appbundle        # build Android App Bundle (.aab) for Play Store
flutter build apk              # build Android APK for direct install / testing
flutter build ios              # build iOS release
```

> **Release signing**: `android/key.properties` and `android/upload-keystore.jks` are gitignored. Both files must be present locally for `flutter build appbundle --release` to succeed. Keep them backed up outside the repo.

## Architecture

Dishcovery is a Flutter recipe-discovery app backed by the free [TheMealDB API](https://www.themealdb.com/api.php) (no API key required).

### State management — Riverpod

All state lives in Riverpod providers. The app is wrapped in a `ProviderScope` in `main.dart`. `SharedPreferences` is pre-loaded at startup and injected via `sharedPreferencesProvider.overrideWith(...)` so the Favourites tab has no async loading state on first paint.

### Layer overview

| Layer | Location | Responsibility |
|---|---|---|
| Models | `lib/models/` | Plain Dart classes (`Meal`, `MealSummary`, `MealCategory`) with `fromJson` factories |
| Service | `lib/services/api_service.dart` | All HTTP calls to TheMealDB; accepts an injected `http.Client` for testability |
| Providers | `lib/providers/` | `api_providers.dart` exposes `FutureProvider`s for categories, search, category filter, and meal detail; `favourites_provider.dart` manages the persisted set of favourited meal IDs |
| Screens | `lib/screens/` | `MainNavScreen` (bottom nav shell with `IndexedStack`), `HomeScreen`, `SearchScreen`, `FavouritesScreen`, `RecipeDetailScreen` |
| Widgets | `lib/widgets/` | `MealCard`, `CategoryChip`, `ErrorRetry` — reusable building blocks |
| Core | `lib/core/` | `AppTheme` (Material 3, Poppins font, warm orange palette) and `ApiConstants` (URL builders) |

### Key data-flow patterns

- **Two meal types**: `MealSummary` (id, name, thumbnail — used in lists/search) vs `Meal` (full detail including instructions and up to 20 ingredient/measure pairs). List endpoints return summaries; the detail screen fetches the full `Meal` via `mealDetailProvider` (a `FutureProvider.family`).
- **Favourites persistence**: `FavouritesNotifier` stores a `Set<String>` of meal IDs in `SharedPreferences` under the key `dishcovery_favourites`. `favouriteMealsProvider` then fans out to `getMealById` calls in parallel to hydrate the full `Meal` objects for the Favourites tab.
- **Category filter**: `selectedCategoryProvider` (`StateProvider<String?>`) is shared between `HomeScreen` (category chips) and `categoryMealsProvider`. Setting it to `null` clears the filter.
- **Search**: `searchQueryProvider` drives `searchResultsProvider`; both live in `api_providers.dart`. An empty query short-circuits to `[]` without a network call.
