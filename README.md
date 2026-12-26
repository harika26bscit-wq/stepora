# 1. STEPORA

> **An offline-first Flutter application for tracking applications, processes, deadlines, required documents, and next actions with calm, accessible design.**

![Flutter](https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14.3-0175C2?logo=dart&logoColor=white)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20Web-3B7A57)
![Persistence](https://img.shields.io/badge/Storage-SharedPreferences%20(Offline--First)-4B5B82)
![Tests](https://img.shields.io/badge/Widget%20Tests-10%2F10%20Passing-255E3F)

---

## Table of Contents

1. [Project Title – STEPORA](#1-stepora)
2. [App Name and APK File Name](#2-app-name-and-apk-file-name)
3. [Tagline](#3-tagline)
4. [Project Overview](#4-project-overview)
5. [Problem Statement](#5-problem-statement)
6. [Proposed Solution](#6-proposed-solution)
7. [Objectives](#7-objectives)
8. [Key Features](#8-key-features)
9. [Target End Users](#9-target-end-users)
10. [User Roles and Use Cases](#10-user-roles-and-use-cases)
11. [Useful UI Layouts](#11-useful-ui-layouts)
12. [Technical Architecture](#12-technical-architecture)
13. [Technical Flow](#13-technical-flow)
14. [Technologies Used](#14-technologies-used)
15. [Project Folder Structure](#15-project-folder-structure)
16. [Installation and Setup Instructions](#16-installation-and-setup-instructions)
17. [How to Run the Application](#17-how-to-run-the-application)
18. [APK Build and Installation Instructions](#18-apk-build-and-installation-instructions)
19. [Testing and Validation](#19-testing-and-validation)
20. [Future Enhancements](#20-future-enhancements)
21. [Project Benefits](#21-project-benefits)
22. [Conclusion](#22-conclusion)

---

## 2. App Name and APK File Name

| Attribute | Value |
| --- | --- |
| **App Name** | **Stepora** |
| **Dart Package Name** | `stepora` (`Source-Code/pubspec.yaml`) |
| **Android Application ID** | `com.example.stepora` (`Source-Code/android/app/build.gradle.kts`) |
| **Version** | `1.0.0+1` |
| **Platforms Configured** | Android, Web |
| **Target APK File Name** | `apk/stepora-1.0.0.apk` *(convention from `apk/README.md`)* |
| **Current APK Status** | **Not yet built or committed** (`apk/` contains `README.md` only; build locally using Section 18) |
| **GitHub Repository** | [harika26bscit-wq/stepora](https://github.com/harika26bscit-wq/stepora) |

---

## 3. Tagline

> **"Calculate Smarter. Choose Better."**

*Project tagline applied to Stepora's implemented domain: organizing application statuses, document readiness, deadline timelines, and recommended next actions so users can make clearer decisions about what to do next.*

---

## 4. Project Overview

**Stepora** is a cross-platform, offline-first mobile and web application built with **Flutter** and **Dart** under `Source-Code/`. It helps users keep all of their applications and multi-step processes—such as internships, fellowships, scholarships, grants, research roles, and mentorship programs—organized in one calm, accessible workspace.

Every record is stored locally on the device using `SharedPreferences` (JSON serialization), so the app works immediately without accounts, login screens, or internet connectivity.

> **Documentation Scope Note:** Every feature, screen, dependency, and diagram below reflects the **actual implemented code** in `Source-Code/`. There is currently no calculator screen, service-cost comparison engine, backend server, or prebuilt `.apk` in this repository.

---

## 5. Problem Statement

People managing multiple applications or multi-step processes often rely on scattered notes, emails, spreadsheets, and reminders. This commonly leads to:

- **Missed deadlines** because due dates are buried across portals and messages.
- **Unclear next actions** when users forget which document is missing or which step is active.
- **Status confusion** when interfaces rely on color alone instead of clear text and icons.
- **Lost context** when comments, eligibility rules, and update history are not kept together with each record.
- **Connectivity barriers** with cloud-only tools that require accounts or constant internet access.

---

## 6. Proposed Solution

Stepora solves these problems with a focused, offline-first Flutter application that brings every detail of each process into one structured experience:

- A **Dashboard** highlighting summary counts, overdue/upcoming deadlines, a proportional current-status breakdown, and recent updates.
- Consistent **accessible status indicators** combining readable text, distinct icons, high-contrast calm colors, and semantic labels.
- **Scannable record cards** showing application name, status badge, highlighted next action, due date urgency, document progress, and clear `View`, `Edit`, and `Delete` actions.
- A **6-section Record Details screen** containing application details, eligibility, an interactive required-documents checklist, a numbered process-steps timeline, labeled dates and deadlines, and notes with **Enter-to-post comments**.
- Responsive **phone and wide-screen navigation** with dedicated **Dashboard**, **Records**, **Deadlines**, and **Settings** destinations.

---

## 7. Objectives

1. Provide a single, calm, offline-first place to record and track applications and processes.
2. Surface the **most urgent and actionable information first**—needs-attention items, upcoming deadlines, missing documents, and next actions.
3. Ensure every status and deadline indicator is **accessible** (text + icon + contrast + `Semantics`, never color alone).
4. Use one unambiguous, consistent date format (**`DD MMM YYYY`**, e.g., `25 Dec 2026`) everywhere in the app.
5. Make adding, editing, validating, searching, and filtering records comfortable on **both small phone screens and wide web/desktop screens**.
6. Keep code clean, modular, and covered by automated Flutter widget tests.

---

## 8. Key Features

All features below are implemented and verified in `Source-Code/lib/`:

| Feature | Description | Primary File(s) |
| --- | --- | --- |
| **Dashboard & Welcome Header** | Clear `Stepora Dashboard` title, welcome message, quick `Search` and `Add Application` actions, and consistent `DashboardSectionHeader` spacing. | `screens/dashboard_screen.dart`, `widgets/dashboard_section_header.dart` |
| **Summary KPI Cards** | Equal-height cards for **Total**, **In Progress**, **Completed**, and **Needs Attention** with large tabular counts, distinct icons, calm colors, and tap-to-filter navigation. | `widgets/summary_cards_grid.dart` |
| **Needs Attention Priority Banner** | Calm amber callout displayed whenever active records require follow-up, linking directly to the filtered **Needs Attention** list. | `screens/dashboard_screen.dart` |
| **Upcoming Deadlines Section** | Chronological list on the dashboard surfacing overdue and active deadlines within the next 7 days, plus a `View all` shortcut to the **Deadlines** tab. | `screens/dashboard_screen.dart`, `utils/date_formatters.dart` |
| **Current-Status Overview** | Proportional segmented progress bar, icon-plus-text legend with counts and percentages, and equal-height grouped buckets (**Needs Attention**, **Active**, **Completed**). | `widgets/status_overview_section.dart` |
| **Accessible Status Labels** | Distinct icons (`timelapse_rounded`, `check_circle_outline_rounded`, `warning_amber_rounded`), WCAG-friendly light/dark contrast, short descriptions, and `Semantics` labels across every view. | `models/application_record.dart`, `theme/stepora_theme.dart` |
| **Highlighted Next Action** | Shared `NextActionCallout` shown on both record cards (compact) and the top of Record Details (expanded), derived strictly from saved `nextStep`, missing documents, active timeline step, and deadline. | `widgets/next_action_callout.dart`, `models/application_record.dart` |
| **Redesigned Record Cards** | Left status stripe, bold title, status badge, next-action callout, deadline pill, document progress (`ready/total`), comment count, relative `Updated` time, and labeled `View` / `Edit` / `Delete` buttons. | `widgets/application_list_card.dart` |
| **6-Section Record Details Screen** | Full scrollable screen organizing **Application Details**, **Eligibility**, **Required Documents**, **Process Steps**, **Dates & Deadlines**, and **Notes** (with **Enter-to-post** comments). | `widgets/application_detail_sheet.dart` |
| **Interactive Required Documents Checklist** | Mark each document as **Ready** or **Still needed** via checkboxes/tappable rows with a live progress bar, percentage, `X of Y ready` badge, and persisted state. | `widgets/application_detail_sheet.dart`, `state/stepora_controller.dart` |
| **Numbered Process Steps Timeline** | Vertical numbered timeline with visually distinct **Completed** (check circle), **Current** (ringed number), and **Upcoming** (outlined number) states; tap any step to move the current stage. | `widgets/application_detail_sheet.dart`, `models/application_record.dart` |
| **Standardized Dates & Deadlines** | Unambiguous `DD MMM YYYY` format, `DeadlineUrgency` tiers (`Overdue`, `Due today`, `Upcoming`, `Scheduled`, `Closed`, `No deadline`), and clear descriptions of each date's meaning. | `utils/date_formatters.dart` |
| **Dedicated Deadlines Screen** | Organizes records chronologically under **Overdue & Due Today**, **Due This Week (Next 7 Days)**, **Later Deadlines**, **No Deadline Set**, and **Completed Applications**. | `screens/deadlines_screen.dart` |
| **Phone-Friendly Add / Edit Forms** | Full-screen, card-organized forms (**Basic Information**, **Status & Next Step**, **Additional Details**), `CURRENT RECORD` banner, live `Unsaved changes` badge, one-tap `Reset`, sticky Save/Cancel actions, and optional date picker. | `widgets/application_form_dialog.dart` |
| **Plain-Language Form Validation** | Explains how to fix invalid inputs directly near each field (name required / ≥3 chars, org ≥2 chars if entered, next step required when `Needs Attention`), keeps all entered values intact, scrolls to the first error, and clears errors as you type. | `widgets/application_form_dialog.dart` |
| **Prominent Search & Broad Matching** | Bordered search card with clear hint (`Search by application, organization, step, or document...`), live result summary, `Clear filters`, and matching across title, organization, category, next step, eligibility, notes, documents, steps, and comments. | `screens/applications_screen.dart`, `state/stepora_controller.dart` |
| **Responsive Status Filter Bar** | High-contrast filled active pill with check icon and count badge for **All**, **In Progress**, **Completed**, and **Needs Attention** (horizontal scroll on `< 640px`, wrapped on wider screens). | `widgets/status_filter_bar.dart` |
| **Reusable Empty States** | Consistent `SteporaEmptyState` cards for Dashboard, Search Results, Records (empty/filtered), and Deadlines explaining next steps with clear **Add Process**, **Clear search**, **Show all statuses**, or **Restore sample data** buttons. | `widgets/stepora_empty_state.dart` |
| **Responsive Main Navigation** | Bottom `NavigationBar` on small screens (`< 840px`) and side `NavigationRail` on wide screens (`≥ 840px`, extended with brand mark at `≥ 1120px`), with an urgent-deadline badge on **Deadlines**. | `screens/home_shell.dart` |
| **Offline Persistence & Theme Settings** | `SharedPreferences` JSON storage with 6 first-launch sample records, backward-compatible deserialization, `System` / `Light` / `Dark` Material 3 theme switching, and sample data restore. | `services/stepora_storage.dart`, `screens/settings_screen.dart` |
| **Enter-to-Post Comments** | Each record supports timestamped comments; pressing the **Enter** / Send key posts and saves immediately (plus a Send icon button for touch users). | `widgets/application_detail_sheet.dart` |

---

## 9. Target End Users

Stepora is designed for anyone tracking multiple structured applications, tasks, or processes offline:

- **Citizens & Applicants** keeping track of formal applications, renewals, required documents, and submission deadlines.
- **Students & Graduates** organizing scholarships, fellowships, internships, and assistantship timelines.
- **Customers & Individuals Comparing Options** managing multiple program, grant, or service-related applications side by side so they can track statuses, missing paperwork, and next actions before choosing or following up.

---

## 10. User Roles and Use Cases

Stepora is a single-user, offline-first app with no login or role-based backend.

| User Role | Core Use Cases |
| --- | --- |
| **Primary User / Applicant** | Review overall progress on the **Dashboard**; spot overdue or upcoming deadlines; create, edit, and delete process records; update status (`In Progress`, `Completed`, `Needs Attention`); check off required documents as **Ready** or **Still needed**; advance steps along the numbered **Process Steps** timeline; post comments by pressing **Enter**; search across all fields and filter by status; switch between **System**, **Light**, and **Dark** themes; restore sample data. |

---

## 11. Useful UI Layouts

| Screen / View | Purpose & Key Elements | Source File |
| --- | --- | --- |
| **Dashboard** | Clear page title, welcome message, `Search` & `Add Application` actions, 4 equal-height summary cards, priority banner, **Upcoming Deadlines**, **Current-Status Overview** (segmented bar + 3 buckets), and **Recent Updates**. | `Source-Code/lib/screens/dashboard_screen.dart` |
| **Records (Process List)** | Prominent search bar card, high-contrast **Status Filter Bar** (`All`, `In Progress`, `Completed`, `Needs Attention`), live results summary, redesigned process record cards with `View` / `Edit` / `Delete`, and friendly empty/no-matches states. | `Source-Code/lib/screens/applications_screen.dart` |
| **Deadlines** | Chronological grouping under **Overdue & Due Today**, **Due This Week (Next 7 Days)**, **Later Deadlines**, **No Deadline Set**, and **Completed Applications**. | `Source-Code/lib/screens/deadlines_screen.dart` |
| **Record Details** | Full-screen view with **Next Action** spotlight and 6 organized cards: **Application Details**, **Eligibility**, **Required Documents** checklist, numbered **Process Steps** timeline, **Dates & Deadlines**, and **Notes** with **Enter-to-post** comments. | `Source-Code/lib/widgets/application_detail_sheet.dart` |
| **Add / Edit Process Form** | Phone-friendly full-screen form grouped into **Basic Information**, **Status & Next Step**, and **Additional Details** cards, `CURRENT RECORD` banner, `Unsaved changes` indicator, `Reset`, plain-language validation, due-date picker, and sticky **Save / Cancel** bar. | `Source-Code/lib/widgets/application_form_dialog.dart` |
| **Settings** | Material 3 appearance selector (`System`, `Light`, `Dark`), offline record count summary, and **Restore sample data** confirmation dialog. | `Source-Code/lib/screens/settings_screen.dart` |

> **Screenshots:** `assets/screenshots/` currently contains `.gitkeep` only—no development screenshots have been captured yet. To add screenshots, run the app in Chrome (`flutter run -d chrome --web-port=8080`) and save captures into `assets/screenshots/01-dashboard.png`, etc., as described in `assets/README.md`.
>
> **Note on Requested Layout Names:** No separate **calculator screen** or **service-cost comparison results screen** is implemented in this repository.

---

## 12. Technical Architecture

Stepora follows a clean, lightweight **layered Flutter architecture** with reactive `ChangeNotifier` state management and offline-first local JSON persistence—no external state-management frameworks or backend APIs required.

```mermaid
flowchart TD
    UI["UI Layer (Screens & Reusable Widgets)"] -->|"User Actions & Events"| CTRL["State Layer: SteporaController (ChangeNotifier)"]
    CTRL -->|"notifyListeners()"| UI
    CTRL -->|"Read / Write JSON"| STORE["Service Layer: SteporaStorage"]
    STORE -->|"Key-Value Persistence"| PREFS["SharedPreferences (Android & Web)"]
    MODEL["Domain Models: ApplicationRecord, ApplicationStatus, ApplicationComment, StepTimelineState"] -.->|"Shared Data Structures"| UI
    MODEL -.-> CTRL
    MODEL -.-> STORE
    UTIL["Utilities: date_formatters.dart (DD MMM YYYY & DeadlineUrgency)"] -.-> UI
    THEME["Theme: SteporaTheme & SteporaStatusPalette (Material 3 Light / Dark)"] -.-> UI
```

| Layer | Responsibility | Key Files |
| --- | --- | --- |
| **Entry Point** | Initializes Flutter bindings, loads saved records & theme via `SteporaController`, launches `SteporaApp`. | `lib/main.dart` |
| **Theme** | Material 3 light & dark themes plus `SteporaStatusPalette` (`ThemeExtension`) for calm, accessible semantic colors. | `lib/theme/stepora_theme.dart` |
| **Models** | Immutable data classes, enums, JSON serialization (`toJson` / `fromJson`), backward-compatible defaults, and derived helpers (`missingDocuments`, `recommendedNextAction`, `stepStateAt`, `documentsProgress`). | `lib/models/application_record.dart` |
| **Utilities** | Single source of truth for `DD MMM YYYY` date formatting, relative times, and `DeadlineUrgency` classification. | `lib/utils/date_formatters.dart` |
| **Storage Service** | Offline-first load/save of JSON records and `ThemeMode` in `SharedPreferences`; seeds 6 starter records on first launch only. | `lib/services/stepora_storage.dart` |
| **State Controller** | Manages records list, search query, active status filter, tab index, theme mode, CRUD, comments, document checklist toggles, and step progression. | `lib/state/stepora_controller.dart` |
| **Screens & Widgets** | Responsive UI components across Dashboard, Records, Deadlines, Record Details, Add/Edit Forms, and Settings. | `lib/screens/*`, `lib/widgets/*` |

---

## 13. Technical Flow

The diagram below traces the complete end-to-end flow from user input to validation, persistence, derived metrics, and live UI updates across all views:

```mermaid
flowchart LR
    A["User Input (Add/Edit Form, Checklist, Timeline, Comment, Search, Filter)"] --> B{"Form Validation (Plain-Language Checks)"}
    B -->|"Invalid"| C["Show Inline Error & Summary Banner; Keep All Entered Data; Scroll to First Issue"]
    B -->|"Valid / Direct Action"| D["SteporaController Updates In-Memory State"]
    D --> E["SteporaStorage Serializes JSON to SharedPreferences"]
    D --> F["Compute Derived Insights (KPI Counts, Status %, Deadline Urgency, Doc Progress, Next Action)"]
    F --> G["notifyListeners() Rebuilds Active Screens"]
    G --> H["Dashboard (Cards, Priority Banner, Upcoming Deadlines, Status Overview)"]
    G --> I["Records & Deadlines (Live Search, Status Filter Pills, Chronological Groups)"]
    G --> J["Record Details (Checklist Progress, Timeline Stage, Comments)"]
```

### Derived Metrics & Computations (Implemented in Code)

Instead of a cost calculator, Stepora performs live **client-side progress and priority calculations** from saved record data:

1. **KPI & Status Breakdown**: Computes `totalCount`, `inProgressCount`, `completedCount`, `needsAttentionCount`, and rounded percentages for the segmented status overview bar.
2. **Document Readiness**: Computes `readyDocumentsCount`, `missingDocuments`, and `documentsProgress` (`ready / total`) driving the checklist progress bar and card counter.
3. **Timeline Progression**: Computes `effectiveCurrentStepIndex`, `completedStepsCount`, and per-step `StepTimelineState` (`Completed`, `Current`, `Upcoming`); records marked `Completed` automatically complete all steps.
4. **Deadline Urgency**: Compares `dueDate` against local today (`daysUntilDue`) to assign `Overdue`, `Due today`, `Upcoming` (1–3 days), `Scheduled` (> 3 days), `Closed`, or `No deadline`, and filters the 7-day **Upcoming Deadlines** list.
5. **Recommended Next Action**: Derives `recommendedNextAction` and `nextActionContext` directly from saved `nextStep`, missing documents, active timeline step, and completion status.

---

## 14. Technologies Used

Every technology listed below is directly verified in `Source-Code/pubspec.yaml` and the repository environment:

| Technology / Package | Version | Purpose |
| --- | --- | --- |
| **Flutter SDK** | `3.50.3` (stable) | Cross-platform UI toolkit targeting Android and Web |
| **Dart SDK** | `3.14.3` (`^3.14.3`) | Programming language for models, state, persistence, and UI |
| **Material 3 (`material_ui`)** | `^1.1.0` | Material Design 3 component library and theming |
| **`shared_preferences`** | `^2.5.6` | Offline-first local key-value persistence on Android and Web |
| **`cupertino_icons`** | `^1.0.8` | Bundled Flutter icon dependency from project template |
| **`flutter_test`** | SDK | Automated widget testing framework (`test/widget_test.dart`) |
| **`flutter_lints`** | `^6.0.0` | Recommended static analysis rules (`analysis_options.yaml`) |
| **Gradle (Kotlin DSL) & Kotlin** | Java 17 / JVM 17 | Android build configuration (`android/app/build.gradle.kts`) |
| **Git & GitHub** | Git `2.56.1` | Version control, changelog progression workflow, and remote hosting |

---

## 15. Project Folder Structure

Verified against tracked repository files (`git ls-files`):

```text
Common-Template/
├── .gitignore
├── CHANGELOG.md                          # Commit-by-commit progression log
├── PROMPT.md                             # Project build prompt & standing rules
├── README.md                             # Root project documentation (this file)
├── opencode.json                         # OpenCode agent & /commit command config
├── apk/
│   └── README.md                         # Release APK build/install instructions
├── assets/
│   ├── README.md
│   └── screenshots/
│       └── .gitkeep                      # Placeholder for development screenshots
├── setup/                                # Commit progression skill & helper scripts
│   ├── AGENTS.md
│   ├── COMMIT_COMMAND.md
│   ├── README.md
│   ├── .agents/skills/commit-progression-changelog-builder/
│   │   ├── SKILL.md
│   │   └── scripts/update_changelog.py
│   └── keylogger/
│       ├── README.md
│       └── Windows/                      # Local session logging scripts & source
└── Source-Code/                          # Flutter application root
    ├── .gitignore
    ├── .metadata
    ├── README.md
    ├── analysis_options.yaml
    ├── pubspec.yaml
    ├── pubspec.lock
    ├── android/                          # Android platform project (com.example.stepora)
    ├── web/                              # Web platform files, icons & manifest.json
    ├── test/
    │   └── widget_test.dart              # 10 automated widget tests
    └── lib/
        ├── main.dart                     # App entry point & SteporaApp widget
        ├── models/
        │   └── application_record.dart   # ApplicationRecord, status, comments & timeline models
        ├── services/
        │   └── stepora_storage.dart      # SharedPreferences JSON storage & first-run seeds
        ├── state/
        │   └── stepora_controller.dart   # ChangeNotifier state, search, filter & CRUD logic
        ├── theme/
        │   └── stepora_theme.dart        # Material 3 light/dark themes & SteporaStatusPalette
        ├── utils/
        │   └── date_formatters.dart      # DD MMM YYYY formatter & DeadlineUrgency helpers
        ├── screens/
        │   ├── home_shell.dart           # Responsive NavigationBar / NavigationRail shell
        │   ├── dashboard_screen.dart     # Dashboard with KPIs, deadlines & overview
        │   ├── applications_screen.dart  # Records screen with search & status filter bar
        │   ├── deadlines_screen.dart     # Chronological Deadlines tab
        │   └── settings_screen.dart      # Theme switcher & offline data management
        └── widgets/
            ├── application_detail_sheet.dart   # 6-section Record Details, checklist & timeline
            ├── application_form_dialog.dart    # Card-organized Add/Edit form & validation
            ├── application_list_card.dart      # Redesigned card with View / Edit / Delete
            ├── dashboard_section_header.dart   # Shared section heading component
            ├── next_action_callout.dart        # Highlighted next action from saved data
            ├── status_filter_bar.dart          # High-contrast responsive status filter bar
            ├── status_overview_section.dart    # Segmented progress bar & grouped buckets
            ├── stepora_empty_state.dart        # Reusable empty-state cards with CTAs
            └── summary_cards_grid.dart         # Equal-height KPI summary cards grid
```

---

## 16. Installation and Setup Instructions

### Prerequisites

- **Flutter SDK** `3.50.x` or compatible stable release (with Dart `^3.14.3`)
- **Git** installed and on `PATH`
- **Google Chrome** (for quick Web preview) and/or **Android Studio + Android SDK** (for Android emulator or APK builds)

### Steps

1. **Clone the repository:**
   ```powershell
   git clone https://github.com/harika26bscit-wq/stepora.git
   cd stepora
   ```

2. **Move into the Flutter project folder:**
   ```powershell
   cd Source-Code
   ```

3. **Install dependencies:**
   ```powershell
   flutter pub get
   ```

4. **Verify your Flutter environment (optional):**
   ```powershell
   flutter doctor
   ```

---

## 17. How to Run the Application

Run all `flutter` commands from `Source-Code/`:

```powershell
# Run in Google Chrome (recommended quick preview)
flutter run -d chrome --web-port=8080

# Run on a connected Android device or running emulator
flutter run

# List available target devices
flutter devices
```

---

## 18. APK Build and Installation Instructions

> **Note:** No prebuilt `.apk` binary is committed to this repository (see `apk/README.md`). Release builds currently use Flutter's debug signing config (`Source-Code/android/app/build.gradle.kts`); configure a production keystore before publishing to a store.

### Build Release APK

```powershell
cd Source-Code
flutter build apk --release
```

Copy the generated APK to `apk/` following the repository convention:

```powershell
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\stepora-1.0.0.apk
```

### Build Release App Bundle (AAB)

```powershell
cd Source-Code
flutter build appbundle --release
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\stepora-1.0.0.aab
```

### Install APK on an Android Device

```powershell
# Using adb
adb install -r apk\stepora-1.0.0.apk

# Or directly from Source-Code/
cd Source-Code
flutter install
```

*(Large `.apk` and `.aab` binaries should remain uncommitted unless Git LFS rules are explicitly configured.)*

---

## 19. Testing and Validation

### Commands

```powershell
cd Source-Code
flutter analyze
flutter test
```

### Latest Verified Results

- **`flutter analyze`**: **0 errors, 0 warnings** *(21 Flutter 3.50 `info` notices recommending `package:material_ui/material_ui.dart` instead of deprecated `package:flutter/material.dart`; `package:flutter/material.dart` is currently retained to match Flutter's scaffold).*
- **`flutter test`**: **10 / 10 widget tests passed** (`Source-Code/test/widget_test.dart`):

| # | Test Case | Status |
| --- | --- | --- |
| 1 | Dashboard shows title, welcome message, summary cards, and status overview | PASS |
| 2 | Tapping a summary card filters Applications/Records tab | PASS |
| 3 | Pressing Enter posts a comment and persists it (plus details sections, checklist & timeline checks) | PASS |
| 4 | Changing status updates counts and overview dynamically | PASS |
| 5 | Record cards expose clear `View`, `Edit`, and `Delete` actions and improved forms (including `Unsaved changes` & `Reset`) | PASS |
| 6 | Validation shows plain-language errors and preserves entered values | PASS |
| 7 | Main navigation switches cleanly across Dashboard, Records, Deadlines, and Settings on small screens (`390×844`) | PASS |
| 8 | Search field shows clear hint, live matches, and friendly no-matches state | PASS |
| 9 | Status filter bar switches between `All`, `In Progress`, `Completed`, and `Needs Attention` | PASS |
| 10 | Empty states guide next steps and expose `Add Process` action | PASS |

---

## 20. Future Enhancements

Planned ideas that are **not yet implemented** in this version:

- **Cost & Fee Comparison Module**: Optional calculator / side-by-side comparison screen if extending Stepora to evaluate service fees or program expenses.
- **Screenshots & Visual Tour**: Capture development screenshots in Chrome and embed them inside `assets/screenshots/` and Section 11.
- **Local Reminders / Notifications**: Optional push alerts for overdue and upcoming (`≤ 3 days`) deadlines.
- **Export / Backup**: JSON or CSV export/import so users can back up saved records between devices.
- **Production Release Signing & APK**: Configure a release keystore and publish versioned `stepora-1.0.0.apk` via GitHub Releases (instead of committing large binaries to Git).
- **Material Package Migration**: Migrate imports from `package:flutter/material.dart` to `package:material_ui/material_ui.dart` to eliminate Flutter 3.50 deprecation `info` notices.

---

## 21. Project Benefits

- **Always Available Offline**: Works instantly on Android and Web without accounts, logins, or internet access.
- **Action-First Clarity**: Automatically surfaces overdue deadlines, missing documents, active timeline stages, and recommended next actions.
- **Accessible by Design**: Every status, deadline tier, and checklist item combines text, distinct icons, high-contrast calm colors, and semantic labels.
- **Consistent Date Reading**: Eliminates ambiguous numeric dates using one standardized **`DD MMM YYYY`** format across every screen.
- **Comfortable Across Devices**: Adapts cleanly between compact phones (`390×844` verified overflow-free) and wide desktop/web displays.
- **Maintainable Codebase**: Small, focused Dart files with clear separation of models, storage, state, theme, utils, screens, and widgets backed by 10 automated widget tests.

---

## 22. Conclusion

**Stepora** provides a calm, accessible, offline-first Flutter application for managing applications, multi-step processes, required documents, deadlines, and notes in one unified workspace. Every feature documented in this README reflects real, verified code inside `Source-Code/` backed by `SharedPreferences` persistence, responsive Material 3 light/dark theming, zero analyzer errors/warnings, and **10/10 passing widget tests**.

---

*Built with Flutter & Dart • Maintained in [harika26bscit-wq/stepora](https://github.com/harika26bscit-wq/stepora)*
