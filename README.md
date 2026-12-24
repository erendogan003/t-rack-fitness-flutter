# T-RACK — Cross-Platform Mobile Fitness & Biometrics Tracker

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.10+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platforms-Android_%7C_iOS_%7C_Web-16a34a?style=for-the-badge)]()

**T-RACK** is a lightweight, privacy-first, cross-platform mobile health and fitness tracking application built with **Flutter & Dart** during an **Erasmus+ exchange semester at the Polytechnic Institute of Castelo Branco (IPCB), Portugal**.

Unlike commercial ecosystems that lock historical health trends behind subscription paywalls or proprietary smartwatches, **T-RACK** delivers a fast (`60 FPS`), offline-first interface focused on daily consistency, biometric tracking, and visual progress analytics.

---

## Core Features

- **User Onboarding & Biometric Profile (`onboarding_screen.dart`):** Captures baseline height, body weight, age, and personal fitness targets with instant **BMI** calculation.
- **Interactive Daily Dashboard (`dashboard_screen.dart`):** Real-time overview and logging for daily **caloric intake**, **hydration (water consumption)**, **body weight updates**, and workout sessions.
- **Historical Trend Visualization (`history_screen.dart` & `fl_chart`):** Renders clean time-series progress charts and historical logs so users can identify long-term physical trends at a glance.
- **Offline-First Local Persistence (`preferences_service.dart`):** Zero cloud latency or account lock-in; data is persisted locally and reliably on-device via `shared_preferences`.

---

## Architecture & Tech Stack

```text
lib/
├── main.dart                  # Application entry point, theming & routing
├── onboarding_screen.dart     # Initial biometric setup & validation flow
├── dashboard_screen.dart      # Daily calorie, water, weight & activity hub
├── history_screen.dart        # Historical logs & fl_chart trend analytics
└── preferences_service.dart   # Local persistence & state storage layer
```

- **Framework:** Flutter (`Material 3` responsive UI)
- **Language:** Dart (`^3.10.1`)
- **Key Packages:** `fl_chart` (`^1.1.1`) for interactive charting, `shared_preferences` (`^2.5.3`) for persistent local storage

---

## Getting Started

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run on connected Android/iOS device, emulator, or web browser
flutter run
```

---

## Academic Context

Developed at **Escola Superior de Tecnologia — Instituto Politécnico de Castelo Branco (IPCB), Portugal** (`Spring 2026`) following structured software engineering phases: State-of-the-Art benchmarking, MoSCoW functional/non-functional requirements analysis, UI/UX prototyping, Flutter implementation, and usability validation.
