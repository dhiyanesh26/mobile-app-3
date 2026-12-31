# CheckSafe

> **Platform:** Android & Web (Flutter)  
> **Package ID:** `com.example.checksafe`  
> **Latest Version:** `v1.0.0`  
> **Status:** Complete (UI & Offline-First Prototype)

---

## Description

**CheckSafe** is a clean, modern workplace safety inspection and checklist mobile application built with Flutter and Material 3. Designed for safety officers, site supervisors, and everyday teams, it streamlines daily safety routines, hazard reporting, and emergency readiness directly from a mobile device.

Users can sign in or register locally, run categorized workplace safety inspections (**Fire Safety**, **Electrical Safety**, **First Aid**, **Workplace Cleanliness**, and **Emergency Exits**) with **Yes / No / Not Applicable** options, track live completion progress, and receive **Safe**, **Needs Attention**, or **Critical** result evaluations. Failed or unanswered items automatically generate prioritized follow-up checklists (**High**, **Medium**, **Low**), while an offline **Emergency Guide**, **Emergency Contacts**, **Safety Tips**, **Inspection History**, and **Safety Report** keep critical information accessible at all times.

---

## Outcome

- **User Impact:** Simplifies workplace safety inspections, hazard flagging, and emergency response with a fast, offline-first mobile workflow.
- **Functional Deliverable:** Full Flutter prototype with Splash, Welcome, Login, Register, Home Dashboard, Safety Inspection, Checklist Management, Emergency Guide & Contacts, Safety Tips, Inspection History, Safety Report, and Profile screens.
- **Quality & Reliability:** Built with clean Material 3 light/dark themes, local persistence via `shared_preferences`, and unit/widget tests in `Source-Code/test/widget_test.dart`.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter, Dart (`sdk: ^3.14.3`) |
| **UI & Design** | Material 3 (`material_ui`, light/dark themes, custom `CustomPainter` logo) |
| **State Management** | `ChangeNotifier` (`CheckSafeController`) + `ListenableBuilder` |
| **Local Storage / DB** | `shared_preferences` (offline-first checklists, logs, profile & theme) |
| **Testing & Quality** | `flutter_test`, `flutter analyze` |

---

## Key Features

- **Splash & Welcome Onboarding:** Animated CheckSafe shield logo (`CheckSafeLogo`), safety-themed background, and *"Your Workplace Safety Partner"* welcome screen.
- **Local Authentication & Profile:** Login (with Forgot Password dialog), Registration (name, email, phone, password, confirm password), and Profile with user details, theme settings, help, and logout.
- **Home Dashboard:** Personalized user greeting, overall Safety Readiness score, live **Completed Inspections** and **Pending Safety Actions** counters, and color-coded Quick Access cards.
- **Workplace Safety Inspection:** 5 inspection categories with **Yes / No / Not Applicable** options, hazard notes, pinned completion progress bar, **Safe / Needs Attention / Critical** results, and automatic prioritized follow-up checklist generation.
- **Follow-Up Checklists:** Add, edit, delete, check, and flag safety tasks with **High**, **Medium**, and **Low** priority levels.
- **Emergency Guide & Contacts:** Step-by-step instructions for Fire, Medical, Electrical, and Evacuation (with assembly points & exit instructions), plus searchable workplace emergency contacts with one-tap copy.
- **Inspection History & Safety Report:** Searchable/filterable past inspection logs and a consolidated Safety Report showing inspection results, completed tasks, and pending actions.

---

## Project Structure

```text
.
├── Source-Code/
│   ├── lib/
│   │   ├── app.dart
│   │   ├── main.dart
│   │   ├── core/seed_data.dart
│   │   ├── models/safety_models.dart
│   │   ├── providers/checksafe_controller.dart
│   │   ├── screens/
│   │   ├── services/storage_service.dart
│   │   ├── theme/app_theme.dart
│   │   ├── utils/format_utils.dart
│   │   └── widgets/
│   ├── test/widget_test.dart
│   └── pubspec.yaml
├── apk/                # Release APK / AAB output folder
├── assets/             # Screenshots & optional app icon
└── README.md           # Project overview & documentation
```

---

## Getting Started (How to Run)

### Prerequisites
- Flutter SDK (latest stable)
- Android Studio / Android SDK & JDK (for Android builds)
- Chrome (for quick web preview)

### Run Locally
```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
```

### Build Release APK
```powershell
cd Source-Code
flutter build apk --release
```
