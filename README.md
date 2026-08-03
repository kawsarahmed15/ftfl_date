# FTFL Birds — Dynamic Dating App

A premium, feature-rich Flutter dating application built using **Clean Architecture** patterns, **BLoC State Management**, and a dynamic, persistent **Dark Mode** system.

---

## 📖 Project Overview

FTFL Birds is designed as a premium, fluid dating application. The app incorporates a custom card swipe layout, rich detail views, live event listings, and a set of 8 fully functional settings screens accessible from a side navigation drawer. 

To offer a high-fidelity visual experience, low-resolution profile photos from the RandomUser API are dynamically mapped to curated, high-resolution portrait photography based on gender. A persistent local storage service toggles the entire application seamlessly between a premium light cream-beige theme and a rich, custom dark mode.

---

## 🛠️ Architecture & Folder Structure

The project strictly follows **Clean Architecture** guidelines, isolating core logic, data layers, and visual controls to make the codebase modular, testable, and easy to maintain.

```
lib/
├── core/
│   ├── constants/       # App sizing, spacing, and color tokens (AppColors, AppSizes)
│   ├── services/        # Local storage (Hive) and networking services
│   └── theme/           # Typography configurations (AppTextStyles) and color gradients
├── data/
│   ├── datasource/      # API endpoints and network data retrieval logic
│   ├── model/           # Data models and JSON deserialization wrappers
│   └── repository/      # Repository implementations serving domain requirements
├── domain/
│   ├── entity/          # Pure business logic objects (UserEntity, EventEntity)
│   ├── repository/      # Repository interface definitions
│   └── usecase/         # Core application use cases (GetHomeUsers)
├── injection/           # Dependency injection container (GetIt setup)
├── presentation/
│   ├── bloc/            # State management Cubits and Blocs (Navigation, Home, Chat, Theme)
│   ├── screens/         # High-fidelity screen widgets (Home, Chat, Date Now, Sidebar screens)
│   └── widgets/         # Shared, reusable UI widgets (ProfileCard, EventCard, TopBar, BottomNav)
└── main.dart            # MultiBlocProvider configuration and app shell runner
```

---

## 🌟 Implemented Features

### 1. Adaptive Design System
* **Light Theme**: A warm, high-quality cream-beige canvas (`0xFFF3ECE4`) paired with rich rose accents (`0xFFC2185B`) and soft dividers.
* **Dark Theme**: An ultra-premium dark grey background (`0xFF121212` / `0xFF1E1E1E`) that eliminates high-contrast fatigue while maintaining brand consistency.
* **Live Theme Toggle**: Built on a dynamic `ThemeCubit` and `BlocBuilder` setup, users can toggle between light and dark modes instantly in **Settings**. The choice is saved to **Hive storage** so it persists across app restarts.

### 2. High-Resolution Home Screen
* **Live API Integration**: Loads profiles from the `https://randomuser.me/api/?results=20` endpoint.
* **Smart Image Mapping**: Automatically overrides low-resolution API thumbnails with curated, high-resolution Unsplash portrait photos dynamically matched to the profile's gender.
* **Interactive Profile Cards**: Smooth gestures reveal interactive buttons:
  * **Undo Button**: Instantly reverts the last profile swipe.
  * **More Button**: Pulls up the profile's deep biography below the fold.
  * **Interactive Rose Overlay**: Shows a dynamic badge pop-up.
  * **Swipe Actions**: Handles Swipe Left (Pass) and Swipe Right (Like).

### 3. Deep Profile Detail Sheets
* Interactive bottom sheets and sliver headers show a details overview:
  * **About / Bio**: Extended biographies.
  * **Interest & Hobbies**: Horizontal chip flows.
  * **Detailed Specifications**: Custom card summaries (Basics, Career, and Dream Quote cards).
  * **Direct Compliment Flow**: Allows users to open a compliment overlay directly from any detail segment.

### 4. Interactive Event Management
* A list of upcoming group outings, mixers, and dating plans.
* **Event Detail Sheets**: Tapping an event launches a sliding sheet containing an events banner, descriptive briefs, interactive directions buttons, attendee profiles, and maps.
* **Interactive Joined Status**: The RSVP button animates from **Join** to a premium **Joined ✓** layout on click, updating attendee tallies.

### 5. Fully Functional Sidebar screens
All drawer destinations are fully realized widgets with dedicated layouts:
1. **My Profile**: Completion gauges (circular progress), user statistics counters, action cards, and photo preview grids.
2. **Edit Profile**: Interactive form inputs, bio controls, photo grids, and goal selectors.
3. **Boosts & Coins**: Simulated coin purchases with fingerprint validation alerts.
4. **Premium Upgrade**: Benefits checklist and plan selector tiers.
5. **Preferences**: Gender toggles, distance limit selectors, and range sliders.
6. **Privacy & Safety**: Incognito toggles and safety guide accordions.
7. **Help & Support**: FAQ lists and support ticket forms.
8. **Settings**: Persistent dark mode toggles, account parameters, and a warning delete dialog.

---

## 📡 API Integration & State Management

### Network & Data Parsing
* Profiles are fetched via `GetHomeUsers` and parsed into clean `UserEntity` items.
* Location strings, age, registration timelines, and names are extracted from the nested JSON.

### State Pipeline (HomeBloc & ThemeCubit)
* **HomeBloc**: Emits `HomeLoading`, `HomeLoaded` (retains lists of parsed users), and `HomeError` states.
* **Pull to Refresh**: Refreshes the API dataset dynamically.
* **ThemeCubit**: Persists dark mode preferences to local disk, modifying static color getters across the app tree at runtime.

---

## 🚀 How to Run & Build the App

### 1. Prerequisites
Ensure you have the Flutter SDK installed (v3.19.0+ recommended) and a connected device/emulator.

### 2. Fetch Packages
Download the dependencies defined in `pubspec.yaml`:
```bash
flutter pub get
```

### 3. Code Analysis & Integrity Check
Run the static analyzer to verify code compilation and formatting:
```bash
flutter analyze
```

### 4. Run Locally
Execute the application in debug mode:
```bash
flutter run
```

### 5. Build Release APK
Compile a release bundle for installation on Android devices:
```bash
flutter build apk --release
```
The compiled APK will be generated at: `build/app/outputs/flutter-apk/app-release.apk`.
