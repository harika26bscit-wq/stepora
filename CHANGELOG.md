# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [fd54f5c] - 2026-12-26 11:14:07 IST

- **Progression**: `f6eae22` --> `9539651` --> `fd54f5c`
- **Old Commit Hash**: `f6eae22`
- **New Commit Hash**: `fd54f5c`
- **Timestamp (IST)**: `2026-12-26 11:14:07 IST`
- **Commit Message**: `docs(readme): add complete 22-section Stepora GitHub documentation`

### Progression Summary
Replaced the 1-line template header in root README.md with complete 22-section GitHub documentation for the actual implemented Stepora Flutter application.
Added shields badges, clickable table of contents, real feature/screen/technology/test tables, verified folder tree, installation/run/APK build instructions, and two GitHub-compatible Mermaid diagrams (technical architecture and end-to-end data flow).
Explicitly documented only real implemented functionality without modifying any application source code, noting accurately that screenshots and a prebuilt APK are not yet committed and that no calculator/cost-comparison screen exists in this version.
Verified Markdown structure (471 lines, 22 numbered headings, 18 balanced code fences) before committing.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__15-08-32.log remains the newest session log at 448 B (last updated 2026-12-24 15:59:40 IST, +5 B since commit f6eae22); no new log file was created for 2026-12-26.
All 5 session logs from 2026-12-24 remain gitignored alongside klog_main.exe and were not staged or committed.
Raw keystroke contents were intentionally not inspected or copied into the changelog to avoid exposing sensitive input.

---

## [f6eae22] - 2026-12-24 15:59:52 IST

- **Progression**: `b125e13` --> `9cf6c31` --> `f6eae22`
- **Old Commit Hash**: `b125e13`
- **New Commit Hash**: `f6eae22`
- **Timestamp (IST)**: `2026-12-24 15:59:52 IST`
- **Commit Message**: `feat(empty-states): add reusable empty states with Add Process actions`

### Progression Summary
Created the reusable SteporaEmptyState card widget providing a consistent icon container, clear heading, plain-language guidance, and primary/secondary action buttons.
Wired helpful empty states into the Dashboard (Add Process + Restore sample data), Search Results (Clear search + Show all statuses or Add Process), Process List (empty list and empty filtered status with Add Process), and Deadlines tab (Add Process).
Added widget tests confirming all empty states render clearly and that tapping Add Process opens the Add Process form (flutter analyze: 0 errors, 0 warnings; flutter test: 10/10 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__15-08-32.log remains the newest session log at 443 B (last updated 15:52:56 IST); no additional log growth occurred since commit b125e13.
All 5 session logs from 2026-12-24 remain gitignored alongside klog_main.exe and were not staged or committed.
Raw keystroke contents were intentionally not inspected or copied into the changelog to avoid exposing sensitive input.

---

## [b125e13] - 2026-12-24 15:56:37 IST

- **Progression**: `93595a9` --> `f342799` --> `b125e13`
- **Old Commit Hash**: `93595a9`
- **New Commit Hash**: `b125e13`
- **Timestamp (IST)**: `2026-12-24 15:56:37 IST`
- **Commit Message**: `feat(filters): add high-contrast responsive status filter bar`

### Progression Summary
Created the shared StatusFilterBar widget with exact labels for All, In Progress, Completed, and Needs Attention.
Made the active filter unmistakable with a solid high-contrast filled pill, check icon, bold label, inverted tabular count badge, and smooth 180ms transition, while keeping full Semantics labels.
Built responsive layout behavior: a compact single-row horizontally scrollable strip on narrow phones (< 640px) and wrapped pills on wider screens (>= 640px).
Replaced FilterChips in ApplicationsScreen, removed the unused application_record.dart import, and verified switching at 390x844 in widget_test.dart (flutter analyze: 0 errors, 0 warnings; flutter test: 9/9 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__15-08-32.log is the newest session log and grew from 373 B to 443 B (last updated 15:52:56 IST) leading into this commit.
All 5 session logs from 2026-12-24 remain gitignored alongside klog_main.exe and were not staged or committed.
Raw keystroke contents were intentionally not inspected or copied into the changelog to avoid exposing sensitive input.

---

## [93595a9] - 2026-12-24 15:53:07 IST

- **Progression**: `8825c3e` --> `36b45d2` --> `93595a9`
- **Old Commit Hash**: `8825c3e`
- **New Commit Hash**: `93595a9`
- **Timestamp (IST)**: `2026-12-24 15:53:07 IST`
- **Commit Message**: `feat(search): improve search bar, field coverage, and no-matches state`

### Progression Summary
Upgraded the Records search bar into a prominent bordered card with a clear hint ("Search by application, organization, step, or document..."), instant clear icon, live results summary, and a Clear filters action.
Added a quick Search button in the Dashboard header so search is easy to reach from the landing screen.
Expanded SteporaController.filteredRecords to match across title, organization, category, nextStep, eligibility, notes, documents, steps, and comments, and added clearFilters().
Replaced the plain empty state with a friendly no-matches card quoting the active query/filter with Clear search and Show all statuses recovery buttons (flutter analyze: 0 errors, 0 warnings; flutter test: 8/8 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__15-08-32.log is the newest session log and grew from 315 B to 373 B (last updated 15:50:28 IST) leading into this commit.
All 5 session logs from 2026-12-24 remain gitignored alongside klog_main.exe and were not staged or committed.
Raw keystroke contents were intentionally not inspected or copied into the changelog to avoid exposing sensitive input.

---

## [8825c3e] - 2026-12-24 15:49:35 IST

- **Progression**: `a586208` --> `611550b` --> `8825c3e`
- **Old Commit Hash**: `a586208`
- **New Commit Hash**: `8825c3e`
- **Timestamp (IST)**: `2026-12-24 15:49:35 IST`
- **Commit Message**: `feat(nav): improve responsive navigation, add Deadlines tab, fix mobile overflows`

### Progression Summary
Upgraded HomeShell into a responsive navigation shell using a bottom NavigationBar on small screens (< 840px) and a side NavigationRail on wide screens (>= 840px, extended with the Stepora brand mark at >= 1120px).
Standardized destination labels (Dashboard, Records, Deadlines, Settings) with consistent outlined-to-filled icons, styled active state theming in SteporaTheme, and added an accessible urgent deadline badge on Deadlines.
Added the dedicated DeadlinesScreen grouping records chronologically under Overdue & Due Today, Due This Week, Later Deadlines, No Deadline Set, and Completed Applications, and linked it from Dashboard's Upcoming Deadlines "View all" button.
Fixed narrow-phone (390x844) layout overflows caught by the new responsive navigation test in StatusOverviewSection and ApplicationListCard (flutter analyze: 0 errors, 0 warnings; flutter test: 7/7 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__15-08-32.log is the newest session log and grew from 309 B to 315 B (last updated 15:44:19 IST) leading into this commit.
All 5 session logs from 2026-12-24 remain gitignored alongside klog_main.exe and were not staged or committed.
Raw keystroke contents were intentionally not inspected or copied into the changelog to avoid exposing sensitive input.

---

## [a586208] - 2026-12-24 15:44:46 IST

- **Progression**: `0f23a69` --> `fb45753` --> `a586208`
- **Old Commit Hash**: `0f23a69`
- **New Commit Hash**: `a586208`
- **Timestamp (IST)**: `2026-12-24 15:44:46 IST`
- **Commit Message**: `feat(dates): standardize date format and highlight upcoming deadlines`

### Progression Summary
Added lib/utils/date_formatters.dart to enforce a single unambiguous DD MMM YYYY date format (e.g., 25 Dec 2026), relative timestamps, DeadlineUrgency tiers with distinct icons, and clearly labeled deadline helpers.
Added an Upcoming Deadlines section on the Dashboard surfacing overdue and active deadlines within the next 7 days, sorted chronologically with accessible urgency badges.
Upgraded the Record Details Dates & Deadlines section with labeled rows explaining Application Deadline, Submitted / Started, and Last Updated, and standardized comment timestamps, record card badges, NextActionCallout, and Add/Edit form deadline labels.
Updated widget_test.dart to verify Upcoming Deadlines and standardized labeled date rows (flutter analyze: 0 errors, 0 warnings; flutter test: 6/6 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__15-08-32.log is the newest session log and grew from 275 B to 309 B (last updated 15:40:09 IST) leading into this commit.
All 5 session logs from 2026-12-24 remain gitignored alongside klog_main.exe and were not staged or committed.
Raw keystroke contents were intentionally not inspected or copied into the changelog to avoid exposing sensitive input.

---

## [0f23a69] - 2026-12-24 15:40:20 IST

- **Progression**: `3731525` --> `0217a54` --> `0f23a69`
- **Old Commit Hash**: `3731525`
- **New Commit Hash**: `0f23a69`
- **Timestamp (IST)**: `2026-12-24 15:40:20 IST`
- **Commit Message**: `feat(next-action): highlight next action on cards and details screen`

### Progression Summary
Added saved-data helpers (missingDocuments, currentTimelineStep, recommendedNextAction, nextActionContext) on ApplicationRecord to highlight each application's next action directly from saved process state.
Created the shared NextActionCallout widget showing a clear NEXT ACTION / NEXT ACTION · PRIORITY / STATUS SUMMARY eyebrow, icon, action text, supporting context line, and due date.
Integrated NextActionCallout on both ApplicationListCard (compact mode) and the top of the Record Details screen (expanded spotlight), replacing the duplicate inner NEXT STEP box and removing two unused locals.
Updated widget_test.dart to confirm NEXT ACTION renders on cards and details and updates live from missing documents to the active timeline step (flutter analyze: 0 errors, 0 warnings; flutter test: 6/6 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__15-08-32.log is the newest session log and grew from 246 B to 275 B (last updated 15:35:07 IST) leading into this commit.
All 5 session logs from 2026-12-24 remain gitignored alongside klog_main.exe and were not staged or committed.
Raw keystroke contents were intentionally not inspected or copied into the changelog to avoid exposing sensitive input.

---

## [3731525] - 2026-12-24 15:35:23 IST

- **Progression**: `1934a7e` --> `a087bb0` --> `3731525`
- **Old Commit Hash**: `1934a7e`
- **New Commit Hash**: `3731525`
- **Timestamp (IST)**: `2026-12-24 15:35:23 IST`
- **Commit Message**: `feat(steps): display process steps as a numbered timeline`

### Progression Summary
Replaced the plain numbered list in the Record Details screen with an interactive vertical numbered Process Steps timeline showing clear Completed, Current, and Upcoming states.
Added StepTimelineState and backward-compatible currentStepIndex persistence in ApplicationRecord, starter seed positions in SteporaStorage, and setCurrentStep() in SteporaController.
Rendered an accessible icon-plus-text legend, distinct circular nodes (checkmark for Completed, ringed number for Current, outlined number for Upcoming), status-colored connector lines, and tap-to-update stage switching.
Updated widget_test.dart to verify the Process Steps timeline labels and interactive advancement from 2 of 4 completed to 3 of 4 completed (flutter analyze: 0 errors, 0 warnings; flutter test: 6/6 passed).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-24__15-08-32.log is the newest session log and grew from 42 B to 246 B (last updated 15:31:53 IST) during this timeline update session.
All 5 session logs from 2026-12-24 remain gitignored alongside klog_main.exe and were not staged or committed.
Raw keystroke contents were intentionally not inspected or copied into the changelog to avoid exposing sensitive input.

---

## [1934a7e] - 2026-12-24 15:16:07 IST

- **Progression**: `0bc95d4` --> `1934a7e`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `1934a7e`
- **Timestamp (IST)**: `2026-12-24 15:16:07 IST`
- **Commit Message**: `feat(stepora): build app with dashboard, cards, details, checklist, and forms`

### Progression Summary
Scaffolded the Stepora Flutter application (Android + Web) inside Source-Code/ with offline-first SharedPreferences persistence and Material 3 light/dark themes.
Built the Stepora Dashboard with summary cards (Total, In Progress, Completed, Needs Attention), a Needs Attention priority banner, a Current-Status Overview with segmented bar and grouped buckets, and accessible icon-plus-text status indicators.
Added redesigned process record cards with clear View, Edit, and Delete actions, a 6-section Record Details screen with Enter-to-post comments, and an interactive Required Documents checklist tracking ready vs. still-needed progress.
Upgraded Add/Edit Process into card-organized, phone-friendly forms with plain-language validation messages, input preservation, unsaved-changes tracking, one-tap Reset, and 6 passing widget tests (flutter analyze: 0 errors, 0 warnings).

### Keylogger Report
setup/keylogger/Windows/logs/ contains 5 session logs from 2026-12-24: 2026-12-24__11-35-55.log (666 B), 2026-12-24__12-03-40.log (2,120 B), 2026-12-24__13-01-44.log (1,310 B), 2026-12-24__14-25-47.log (1,585 B), and the newest log 2026-12-24__15-08-32.log (42 B, last updated 15:13:25 IST).
All .log files remain gitignored alongside klog_main.exe and were not staged or committed.
Raw keystroke contents were intentionally not inspected or copied into the changelog to avoid exposing sensitive input; file metadata confirms active logging spans the build session leading up to this commit.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
