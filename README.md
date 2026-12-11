# Shoply — Online Store Application

Final project for the **Mobile Computing** course. A complete Flutter application that loads real
products from a free public API (`https://dummyjson.com/products`, no key needed) and includes six
screens, named routes, two validated forms, six animations, and full handling of the loading and
error states.

---

## 1. Requirements

| Requirement | Details |
| --- | --- |
| Flutter SDK | **3.22 or newer** (stable). Built and verified on **3.50.3** |
| Dart SDK | 3.3 or newer (ships with Flutter) |
| Android Studio | For the Android SDK and build tools |
| Device / emulator | An Android phone with USB debugging, or an Android Studio emulator |

Check the environment first:

```bash
flutter doctor
```

---

## 2. Running the app

The project ships with the `android/` and `ios/` folders already generated, so no extra setup step is needed.

```bash
cd shoply
flutter pub get
flutter run
```

On a specific device:

```bash
flutter devices
flutter run -d <device_id>
```

> The **internet permission** is already declared in `android/app/src/main/AndroidManifest.xml`.
> It is required for release builds, because Flutter only adds it to debug builds by default.

A step-by-step Windows guide for a machine with no Flutter installed is provided separately
(`Shoply_Run_Guide_Windows_AR.pdf`).

---

## 3. Building the APK

```bash
flutter build apk --release
```

Output:

```
build/app/outputs/flutter-apk/app-release.apk
```

Optional, one smaller file per CPU architecture:

```bash
flutter build apk --release --split-per-abi
```

---

## 4. Tests

Ten automated tests cover app start-up, tab navigation, form validation, the product grid with fixed
data, and layout overflow on a small phone.

```bash
flutter test
flutter analyze
```

---

## 5. Project structure

```
shoply/
├── pubspec.yaml                  # project name and packages (http)
├── analysis_options.yaml         # lint rules
├── android/  ios/                # platform folders (already generated)
├── test/                         # 10 automated tests
├── docs/                         # work distribution and requirements checklist
└── lib/
    ├── main.dart                 # entry point
    ├── app.dart                  # MaterialApp, theme, routes, favourites service
    ├── models/
    │   └── product.dart          # model + fromJson
    ├── services/
    │   ├── api_service.dart      # dummyjson access through package:http
    │   └── favorites_service.dart# favourites state (ChangeNotifier)
    ├── state/
    │   └── favorites_scope.dart  # shares the favourites service with every screen
    ├── routes/
    │   └── app_routes.dart       # named routes and data passing
    ├── theme/
    │   ├── app_colors.dart       # shared colour palette
    │   └── app_theme.dart        # theme, text scale, input decoration
    ├── utils/
    │   ├── app_strings.dart      # all user-facing text
    │   └── app_feedback.dart     # shared SnackBar messages
    ├── screens/
    │   ├── splash_screen.dart    # 1) splash
    │   ├── main_shell.dart       # shell: AppBar + Drawer + BottomNavigationBar
    │   ├── home_screen.dart      # 2) home (GridView + API)
    │   ├── product_details_screen.dart # 3) details (Hero)
    │   ├── search_screen.dart    # 4) search (Form + validation)
    │   ├── favorites_screen.dart # 5) favourites (ListView)
    │   └── profile_screen.dart   # 6) profile (Form + statistics)
    └── widgets/
        ├── product_card.dart     # product card in the grid
        ├── product_list_tile.dart# product row in lists
        ├── favorite_button.dart  # animated heart button
        ├── product_image.dart    # network image with loading and error states
        ├── store_app_bar.dart    # shared app bar
        ├── section_header.dart   # section heading
        ├── price_text.dart       # price display
        ├── rating_badge.dart     # rating badge
        ├── loading_view.dart     # loading indicator
        ├── error_view.dart       # error state with retry
        └── empty_state_view.dart # empty state
```

---

## 6. Screens

| # | Screen | File | What it shows |
| --- | --- | --- | --- |
| 1 | Splash | `screens/splash_screen.dart` | Animated logo, then automatic navigation to home |
| 2 | Home | `screens/home_screen.dart` | Product grid from the API, categories, sorting |
| 3 | Details | `screens/product_details_screen.dart` | Large image, price, description, specifications, gallery |
| 4 | Search | `screens/search_screen.dart` | Validated search form and API results |
| 5 | Favorites | `screens/favorites_screen.dart` | Saved products |
| 6 | Profile | `screens/profile_screen.dart` | User details and a validated edit form |

---

## 7. Notes

* **Favourites are in memory only.** They are kept while the app runs and lost when it closes.
  Persisting them would need `shared_preferences`, which is not used here to keep the project simple.
* **Language and direction:** the interface is in English and lays out left to right.
* **Images** are loaded from the internet, so the app needs a network connection.
* **A note on `flutter analyze`:** on Flutter 3.50 the analyser reports advisory notices that
  `package:flutter/material.dart` is being split into a separate `material_ui` package. We kept
  `material.dart` deliberately, because it is the version that works on every Flutter release from
  3.22 to current. There are no errors and no other warnings.
* **If the Android build fails** on a machine because of a Gradle version conflict, delete the
  `android` folder and regenerate it:

```bash
rm -rf android
flutter create --platforms=android .
```

---

## 8. Licence and origin

This project was written from scratch for the course. It does not copy code from another repository.
No third-party source was adapted, because the candidate base repositories reviewed during planning
carried no licence at all, which means all rights reserved by default.

Third-party components used:

| Component | Licence |
| --- | --- |
| Flutter and the Material library | BSD 3-Clause (Google) |
| `http` package | BSD 3-Clause (Dart team) |
| Product data and images | dummyjson.com, free public test data |

---

## 9. Verification status

### Verified

| Check | Result |
| --- | --- |
| `flutter analyze` | No errors, no warnings (only advisory notices about `material.dart`) |
| `flutter test` | 10 tests, all passing |
| App start-up and navigation | ✓ automated test |
| Form validation | ✓ automated test |
| Layout overflow | ✓ none at 360×640 |
| Product grid with fixed data | ✓ automated test |
| dummyjson endpoints | ✓ live request to both the products and the search endpoints |

### Not verified

1. **APK build:** not built, because the preparation environment has no Android SDK. This is the first thing to try.
2. **Running on a real Android device:** the tests run in a test environment, not on hardware.
3. **Screenshots:** none taken; the documentation keeps labelled placeholder frames.
4. **iOS:** not tested.
