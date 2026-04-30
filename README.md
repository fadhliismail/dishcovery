# Dishcovery 🍽️

A recipe discovery app I built with Flutter. Browse meals by category, search for something specific, or just scroll until something looks good. Favourite anything you want to come back to — it's all saved locally, no account needed.

Data comes from [TheMealDB](https://www.themealdb.com/api.php), which is free and doesn't need an API key.

## Running it

```bash
flutter pub get
flutter run
```

For web: `flutter run -d chrome`

## Building for Play Store

```bash
flutter build appbundle
```

You'll need `android/key.properties` and `android/upload-keystore.jks` locally for release builds — these are gitignored so keep them backed up somewhere safe.

## Stack

Flutter + Riverpod for state, SharedPreferences for favourites, cached_network_image for... image caching.

## Privacy

No accounts, no analytics, no ads. Favourites stay on your device. [Full privacy policy](docs/privacy-policy.html).
