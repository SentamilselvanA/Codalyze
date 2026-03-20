# 📋 Personal Task & Goal Tracker

A feature-rich Flutter application for managing personal tasks, tracking coding progress, and staying productive. Built with a clean architecture using Provider for state management and Hive for local persistence.

---

## ✨ Features

### 🗂️ Task Management
- Create, edit, and delete tasks with **priorities** (Low, Medium, High) and **categories** (Daily, Weekly, Monthly, Milestone)
- Add **subtasks** with individual completion tracking
- Set **due dates** with smart **local notifications** (reminders at 1 day, 12 hours, and 3 hours before due)
- Filter tasks by **Today**, **All**, **Pending**, **Completed**, and more
- Support for **recurring tasks** (daily, weekly, monthly)
- Visual status indicators and priority badges

### 📊 Analytics Dashboard
- Visual breakdown of task completion rates
- **Heatmap calendar** showing activity over time
- Category-wise and priority-wise progress charts powered by `fl_chart`
- Streak tracking and productivity insights
- **PDF export** of analytics reports

### 💻 LeetCode Tracker
- Log solved LeetCode questions with **difficulty**, **tags**, and **notes**
- Track **contest history** and ratings
- View **statistics** and difficulty distribution charts
- Sync with the LeetCode API via a local proxy server (`leetcode_proxy/`)

### 🏆 Coding Profile Dashboard
- Aggregate stats from multiple coding platforms (LeetCode, Codeforces, etc.)
- Fetch live data via `coding_api_service`
- Detailed profile view with solved counts and ranking

### 🎯 Focus Timer
- Pomodoro-style focus timer with **vibration feedback**
- Track focus sessions linked to specific tasks or focus areas

### 🌗 Theming & UX
- Full **light / dark mode** support with dynamic theming via `ThemeProvider`
- Google Fonts integration for modern typography
- Smooth animations with `flutter_animate`
- Share progress via `share_plus`

### 💾 Data & Backup
- All data stored **locally** using **Hive** (no internet required for core features)
- Backup and restore support via `backup_service`
- Image picker support for profile customization

---

## 🏗️ Project Structure

```
lib/
├── main.dart                  # App entry point, Hive & provider initialization
├── models/                    # Hive data models
│   ├── task_model.dart
│   ├── leetcode_model.dart
│   ├── coding_profile_model.dart
│   └── focus_area_model.dart
├── providers/                 # State management (Provider)
│   ├── task_provider.dart
│   ├── leetcode_provider.dart
│   ├── coding_profile_provider.dart
│   ├── timer_provider.dart
│   ├── theme_provider.dart
│   └── user_provider.dart
├── screens/                   # UI screens
│   ├── dashboard_screen.dart
│   ├── task_list_screen.dart
│   ├── analytics_screen.dart
│   ├── focus_timer_screen.dart
│   ├── leetcode_dashboard_screen.dart
│   ├── leetcode_question_log_screen.dart
│   ├── leetcode_analytics_screen.dart
│   ├── leetcode_contest_screen.dart
│   ├── coding_profile_detail_screen.dart
│   ├── coding_analytics_page.dart
│   ├── profile_page.dart
│   └── main_nav_page.dart
├── services/                  # Business logic & external integrations
│   ├── notification_service.dart
│   ├── backup_service.dart
│   ├── leetcode_api_service.dart
│   └── coding_api_service.dart
├── repositories/              # Data access layer
├── utils/                     # Helpers, colors, constants
└── widgets/                   # Reusable UI components
leetcode_proxy/                # Local Node.js proxy for LeetCode API
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) `^3.11.0`
- Dart SDK (comes with Flutter)
- Android Studio / VS Code with Flutter plugin

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd personal_task_tracker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters** (if modifying models)
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### LeetCode Proxy (Optional)

To enable live LeetCode data fetching, start the local proxy server:

```bash
cd leetcode_proxy
npm install
node index.js
```

---

## 📦 Key Dependencies

| Package | Purpose |
|---|---|
| `hive` / `hive_flutter` | Local offline database |
| `provider` | State management |
| `fl_chart` | Charts and graphs |
| `flutter_local_notifications` | Task reminder notifications |
| `flutter_heatmap_calendar` | Activity heatmap |
| `flutter_animate` | Smooth UI animations |
| `google_fonts` | Modern typography |
| `pdf` / `printing` | PDF export |
| `share_plus` | Share analytics/reports |
| `timezone` | Accurate notification scheduling |
| `vibration` | Haptic feedback for focus timer |

---

## 🛠️ Development

### Running Tests
```bash
flutter test
```

### Building for Release
```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

---

## 📄 License

This project is for personal use. Feel free to fork and adapt it for your own productivity needs.
