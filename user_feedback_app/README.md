# User Feedback Application (Flutter)

A Flutter application that lets a single authenticated **device owner**
collect structured user feedback (descriptions + media), persist it
locally, and export it to CSV after biometric authentication.

---

## 1. Tech Stack & Architecture

| Concern              | Choice                                   |
|----------------------|-------------------------------------------|
| State management     | `flutter_bloc` (BLoC pattern)            |
| Dependency Injection | `get_it`                                  |
| Local persistence    | `sqflite` (raw SQL, via a `DatabaseService` layer) |
| Auth                 | Firebase Authentication + Google Sign-In  |
| Media capture        | `image_picker`                            |
| Biometric auth       | `local_auth`                              |
| CSV export           | `csv` package                             |
| Device info          | `device_info_plus`                        |

### Folder structure

```
lib/
├── main.dart                     # App entry point, DI + BLoC wiring, routing
├── core/
│   ├── di/injection.dart         # get_it service locator setup
│   └── theme/app_theme.dart      # Centralized Material 3 theme
├── data/
│   ├── models/feedback_entry.dart    # FeedbackEntry model (+ CSV mapping)
│   ├── database/app_database.dart    # sqflite schema + connection
│   └── services/
│       ├── auth_service.dart         # Firebase/Google auth wrapper
│       ├── database_service.dart     # CRUD operations on feedback table
│       ├── storage_service.dart      # Media capture + scoped storage
│       ├── export_service.dart       # Biometric auth + CSV writing
│       └── device_info_service.dart  # Reads device model/OS/version
├── blocs/
│   ├── auth/        # AuthBloc — sign-in / sign-out / session state
│   ├── feedback/     # FeedbackBloc — multi-step form draft + submission
│   └── export/       # ExportBloc — load entries + trigger CSV export
└── presentation/
    ├── screens/
    │   ├── login_screen.dart
    │   ├── user_details_screen.dart
    │   ├── bug_description_screen.dart
    │   ├── media_collection_screen.dart
    │   ├── thank_you_screen.dart
    │   └── export_screen.dart
    └── widgets/custom_widgets.dart  # Shared UI: step indicator, fields, buttons
```

### App flow

```
LoginScreen
   │  (Google Sign-In via Firebase Auth)
   ▼
UserDetailsScreen  ───────────────┐
   │  (name, email, contact)      │ "Export" icon (app bar)
   ▼                               ▼
BugDescriptionScreen          ExportScreen
   │  (title, description)        │ biometric auth -> write CSV
   ▼
MediaCollectionScreen
   │  (optional images/video, then "Submit")
   ▼
ThankYouScreen
   │  (auto-redirect after 3s)
   ▼
UserDetailsScreen (loop)
```

---

## 2. Design Decisions

- **Single `FeedbackBloc` for the whole multi-step form.** Rather than
  giving each screen its own bloc, one `FeedbackBloc` holds an immutable
  `FeedbackDraft` that is incrementally updated as the user moves through
  User Details → Bug Description → Media Collection. This avoids prop-drilling
  form state through navigation arguments and makes "back" navigation safe
  (data isn't lost).
- **Database access only through `DatabaseService`.** `AppDatabase` owns
  the raw `sqflite` connection and schema; `DatabaseService` exposes
  domain-level methods (`insertFeedback`, `getAllFeedback`, ...). BLoCs
  depend on `DatabaseService`, never on `sqflite` directly — this keeps the
  persistence layer swappable/testable.
- **`get_it` for DI.** All services (`AuthService`, `DatabaseService`,
  `StorageService`, `ExportService`, `DeviceInfoService`) are registered as
  lazy singletons in `core/di/injection.dart` and injected into BLoCs in
  `main.dart`.
- **Biometric gate before export.** `ExportService.exportToCsv()` first
  calls `local_auth`'s `authenticate()` (biometric with passcode fallback).
  Export is aborted if authentication fails or is cancelled.
- **Scoped storage for media + CSV.** Media files are copied into an
  app-specific external directory (`UserFeedbackMedia/`) via
  `getExternalStorageDirectory()`, and the exported CSV is written to the
  device's `Download` folder — both avoiding the need for broad
  "manage all files" permissions on modern Android.
- **CSV schema** matches the spec exactly:
  `Device Owner | User Details | Bug/Issue | User Device | Description and Media Links`.

---

## 3. Setup Instructions

1. **Install dependencies**
   ```bash
   flutter pub get
   ```

2. **Configure Firebase**
   - Create a Firebase project and register an Android app (and/or iOS app)
     with the package name used in `android/app/build.gradle`.
   - Enable **Google** as a sign-in provider under
     Firebase Console → Authentication → Sign-in method.
   - Download `google-services.json` and place it in `android/app/`.
   - Add the Google Services Gradle plugin to `android/build.gradle` and
     `android/app/build.gradle` (per the `firebase_core` setup docs).
   - For iOS, download `GoogleService-Info.plist` into `ios/Runner/`.

3. **Run the app**
   ```bash
   flutter run
   ```

---

## 4. Known Limitations / Possible Improvements

- The CSV export currently writes one CSV file per export; a future
  improvement could merge/append to a single running export file.
- Media thumbnails for videos currently show a placeholder icon rather than
  a generated thumbnail frame.
- `local_auth` behavior (biometric availability) varies by emulator/device —
  testing on a physical device with biometrics enrolled is recommended.
- No automated tests are included yet; `DatabaseService` and `ExportService`
  are structured to be easily mockable for unit tests.
