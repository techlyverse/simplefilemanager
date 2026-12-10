# Simple File Manager

[![Flutter](https://img.shields.io/badge/Flutter-3.x%20%7C%20Dart%20%5E3.10.0-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20Windows%20%7C%20Linux%20%7C%20macOS%20%7C%20iOS-blueviolet)](#platform-support)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

**Simple File Manager** is a fast, cross-platform, open-source file manager built with **Flutter** and **Dart**. It is designed with a clean, modular architecture using background Dart **Isolates** for non-blocking file operations, making it ideal both for everyday cross-platform use and as a learning/starter project for **developers and college students**.

> **Live on Google Play:** [Download File Manager on Google Play](https://play.google.com/store/apps/details?id=com.raghv042.filemanager)

---

## Screenshots

<p align="center">
  <img src="screenshots/ss_0.jpg" width="210" alt="Home Screen" />
  <img src="screenshots/ss_1.jpg" width="210" alt="Directory View" />
  <img src="screenshots/ss_2.jpg" width="210" alt="Grid View" />
  <img src="screenshots/ss_3.jpg" width="210" alt="Selection Mode" />
  <img src="screenshots/ss_4.jpg" width="210" alt="Dark Theme" />
  <img src="screenshots/ss_5.jpg" width="210" alt="Responsive Layout" />
</p>

---

## Table of Contents

- [Features](#features)
- [Platform Support](#platform-support)
- [Responsive Layout & UI Design](#responsive-layout--ui-design)
- [Architecture & Project Structure](#architecture--project-structure)
- [Getting Started (Download, Install & Run)](#getting-started-download-install--run)
- [Keyboard Shortcuts (Desktop)](#keyboard-shortcuts-desktop)
- [Testing & Code Quality](#testing--code-quality)
- [Known Issues & Limitations](#known-issues--limitations)
- [Missing Features & Roadmap (Great for Contributors & Students)](#missing-features--roadmap-great-for-contributors--students)
- [Contributing](#contributing)
- [License](#license)

---

## Features

### Core File Management
- **Full CRUD Operations**: Create folders, create files, rename items (with invalid-character validation and case-only rename support on Windows/macOS), and delete single or multiple items with confirmation dialogs.
- **Copy, Cut & Paste Across Drives**: Full clipboard workflow with conflict resolution (**Replace**, **Keep Both** with automatic `(1)` numbering, or **Skip Existing**), self-nesting prevention (prevents copying/moving a folder into itself), and automatic copy+delete fallback when moving across different physical drives.
- **Multi-Selection Mode**: Long-press on mobile or use selection actions / `Ctrl+A` on desktop to select items, copy, cut, rename, inspect properties, or batch delete.
- **File & Folder Info (Properties)**: Displays file type, copyable full path, timestamps (`Modified`, `Accessed`), permissions mode string, and asynchronous recursive size + file/folder counts for directories.
- **Open Files Natively**: Opens files with the host OS default application via `open_file`.

### Performance & Media
- **Isolate-Backed Directory Listing**: `DirectoryListingService` runs `listSync` and `statSync` inside `Isolate.run(...)` and caches metadata in `FileItemModel`, keeping scrolling smooth even in large directories.
- **Fast Thumbnail Pipeline**: `ThumbnailHelper` generates cached image thumbnails using deterministic FNV-1a cache keys, an in-memory LRU cache (`300` entries), a 40 MB safety cap, and a bounded worker pool (max `3` concurrent tasks).
- **Rich File-Type Icons**: Dedicated icons for folders, images, GIFs, SVGs, audio, video, PDFs, Word/Excel/PowerPoint docs, code files, APKs, executables, fonts, and archives.

### Browsing, Search & Customization
- **Multi-Drive & Storage Detection**:
  - **Windows**: Lists all mounted drives (Local disks, USB/Removable drives, Network drives, Optical, RAM disks) via `Win32_LogicalDisk` with capacity bars (`free` / `total`) while filtering out system reserved partitions (`System Reserved`, `Recovery`, `EFI`, `ESP`).
  - **Android**: Detects Internal Storage and external SD cards / USB OTG roots.
  - **Linux & macOS**: Lists Home, root (`/`), and mounted external volumes (`/media`, `/run/media`, `/mnt`, `/Volumes`) with disk space info via `df`.
  - **iOS**: Exposes the app's sandboxed `Documents` directory.
- **Interactive Breadcrumbs & History**: Clickable breadcrumb path bar plus **Back**, **Forward**, **Up**, and **Refresh** navigation.
- **Quick Access Sidebar / Grid**: One-tap access to `Downloads`, `Documents`, `Pictures/Images`, `Videos`, and `Music`.
- **Search & Sorting**: Debounced in-folder search with an optional **Subfolders** recursive toggle; sort by **Name**, **Date Modified**, **Size**, or **Type** (ascending/descending) with directories grouped first.
- **Hidden Files Toggle**: Show or hide dotfiles and OS system entries from Settings.
- **Theming & Localization**: **System**, **Light**, and **Dark** themes, plus localization support for **English (`en`)**, **Spanish (`es`)**, **French (`fr`)**, **German (`de`)**, **Hindi (`hi`)**, **Arabic (`ar`)**, and **System Default**.

---

## Platform Support

| Platform | Storage Root Detection | Quick Access | File Operations | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Android** | Internal + SD/USB (`path_provider`) | Download, Documents, Movies, Music, DCIM | Full CRUD + `permission_handler` | Supported (Published on Play Store) |
| **Windows** | All mounted drives via PowerShell (`Win32_LogicalDisk`) + `A:\-Z:\` fallback | Downloads, Documents, Pictures, Videos, Music | Full CRUD + Context Menu + Shortcuts | Supported & Actively Tested |
| **Linux** | `$HOME`, `/`, `/media/$USER`, `/run/media/$USER`, `/mnt` | Downloads, Documents, Pictures, Videos, Music | Full CRUD + Context Menu + Shortcuts | Supported (needs community testing across distros) |
| **macOS** | `$HOME`, `/`, `/Volumes` | Downloads, Documents, Pictures, Movies, Music | Full CRUD + Cmd Shortcuts | Implemented (needs community testing on macOS hardware) |
| **iOS** | App `Documents` directory (`getApplicationDocumentsDirectory`) | App `Documents` | App-sandboxed CRUD | Basic sandbox support (needs Files app / external picker integration) |
| **Web** | Not supported (`dart:io` filesystem) | — | — | Not supported (browsers cannot access local filesystems directly) |

---

## Responsive Layout & UI Design

The UI adapts automatically using breakpoints defined in `lib/data/constants.dart` and `lib/data/extensions/context_extension.dart`:

| Layout | Screen Width | Navigation & Layout Behavior |
| :--- | :--- | :--- |
| **Mobile** | `<= 480 px` | Single-column body; **Quick Access** appears as a 2-column grid at the top of the Home screen; FAB SpeedDial for creating folders/files and pasting; breadcrumbs displayed above directory items. |
| **Tablet** | `481 px – 760 px` | Persistent **Quick Access** sidebar (`175 px`) on the left; breadcrumbs displayed above directory items. |
| **Desktop** | `> 760 px` | Full **Quick Access** sidebar (`220 px`); Back / Forward / Up / Refresh controls and **BreadCrumbBar** integrated directly into the top `AppBar`; right-click context menus on items and folder backgrounds; keyboard shortcuts enabled. |

---

## Architecture & Project Structure

The codebase follows a clean separation between **Data**, **Models**, **Services**, **Helpers/State**, and **Presentation**—making it easy for students and first-time contributors to navigate:

```text
simplefilemanager/
├── assets/                     # File type, folder, storage, and quick-access PNG icons
├── screenshots/                # App screenshots used in README
├── test/                       # Unit & widget tests
│   ├── file_operations_test.dart
│   └── widget_test.dart
└── lib/
    ├── main.dart               # App entry point, permissions (Android), theme & locale wiring
    ├── data/
    │   ├── constants.dart      # Responsive layout breakpoints
    │   ├── enums.dart          # LayoutType, EntityType, DriveKind, SortField, ClipboardMode, etc.
    │   ├── media_icons.dart    # File extension -> asset icon mapping
    │   └── extensions/         # BuildContext & FileSystemEntity helper extensions
    ├── helper/
    │   ├── app_controller.dart # Singleton reactive state (ValueNotifiers, navigation stacks, clipboard, selection)
    │   ├── directory_helper.dart    # Cross-platform storage volume & drive enumeration
    │   ├── file_utils.dart          # Byte/date formatting, name validation, subpath checks
    │   ├── permission_helper.dart   # Android SDK-aware storage permission logic
    │   ├── quick_access_helper.dart # Cross-platform standard user folders
    │   └── thumbnail_helper.dart    # Bounded-concurrency isolate thumbnail generator + LRU cache
    ├── l10n/                   # ARB localization files (en, es, fr, de, hi, ar) + generated classes
    ├── model/                  # FileItemModel, StorageVolumeModel, FolderPropertiesModel, QuickAccessModel
    ├── preferences/            # SharedPreferences wrapper (view mode, sort, hidden files, theme, language)
    ├── services/
    │   ├── directory_listing_service.dart # Isolate-backed listing, sorting, filtering, recursive search
    │   └── file_operations_service.dart   # Isolate-backed copy/move, folder stats, CRUD operations
    ├── theme/                  # Material 3 light & dark themes (Poppins typography)
    └── presentation/
        ├── main_screen.dart    # Root scaffold, sidebar + content split, desktop keyboard shortcuts
        ├── homepage.dart       # Quick Access (mobile) + Storage Drives list/grid
        ├── directory_page.dart # Directory browser, status bar, SpeedDial, empty/error states
        ├── actions/            # Shared UI action flows (FileUiActions)
        ├── dialogs/            # Name input, delete confirmation, properties, conflict, settings dialogs
        └── components/         # AppBar, BreadCrumbBar, EntityListTile, EntityGridTile, StorageVolumeCard, QuickAccess
```

### How Key Flows Work (Quick Guide for Students)
1. **State Management (`AppController`)**: Instead of heavy third-party state libraries, the app uses Flutter's built-in `ValueNotifier` and `ValueListenableBuilder` so widgets only rebuild the exact part of the tree that changed (e.g., `selectedPaths` only updates selection state).
2. **Non-Blocking I/O (`Isolate.run`)**: Operations that scan directories or copy/move large directory trees run inside `Isolate.run(...)` in `lib/services/` so the UI thread stays at 60/120 FPS.
3. **Cross-Drive Moves**: `Directory.rename()` fails across different drives/partitions on OSes. `FileOperationsService._moveEntitySync` tries `renameSync` first and automatically falls back to recursive copy + delete when moving between drives (e.g. `C:\` to a USB drive `E:\`).

---

## Getting Started (Download, Install & Run)

### Prerequisites
- **Flutter SDK** (Dart SDK `^3.10.0` — check `flutter --version`)
- **Git**
- Platform-specific build tools depending on your target:
  - **Android**: Android Studio + Android SDK + NDK `28.2.13676358` (see `android/app/build.gradle.kts`)
  - **Windows**: Visual Studio 2022 with **"Desktop development with C++"** workload
  - **Linux**: `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`
  - **macOS / iOS**: Xcode + CocoaPods (macOS host required)

### Installation Steps

1. **Fork & Clone the Repository**
   ```bash
   git clone https://github.com/Techlyverse/simplefilemanager.git
   cd simplefilemanager
   ```

2. **Install Dependencies & Generate Localizations**
   ```bash
   flutter pub get
   flutter gen-l10n
   ```

3. **Run on Your Target Platform**
   ```bash
   # Windows Desktop
   flutter run -d windows

   # Linux Desktop
   flutter run -d linux

   # macOS Desktop
   flutter run -d macos

   # Android Device / Emulator
   flutter run -d android

   # iOS Simulator / Device (macOS only)
   flutter run -d ios
   ```

> **Note for Android Release Builds:** `android/app/build.gradle.kts` reads signing credentials from `android/key.properties` (not committed to Git). Debug builds (`flutter run` / `flutter build apk --debug`) work out of the box without `key.properties`.

---

## Keyboard Shortcuts (Desktop)

| Shortcut | Action |
| :--- | :--- |
| `Ctrl + A` / `Cmd + A` | Select all items in current folder |
| `Ctrl + C` / `Cmd + C` | Copy selected items |
| `Ctrl + X` / `Cmd + X` | Cut selected items |
| `Ctrl + V` / `Cmd + V` | Paste clipboard items into current folder |
| `Ctrl + F` / `Cmd + F` | Toggle search bar |
| `Ctrl + Shift + N` / `Cmd + Shift + N` | Create new folder |
| `F2` | Rename selected item (when 1 item is selected) |
| `F5` | Refresh current directory / drives |
| `Delete` | Delete selected items |
| `Backspace` | Navigate up to parent directory |
| `Alt + Left` / `Alt + Right` | Navigate Back / Forward in history |
| `Esc` | Clear selection or close search bar |

---

## Testing & Code Quality

Run static analysis and the automated test suite before opening a Pull Request:

```bash
# Static analyzer (must pass with 0 issues)
flutter analyze

# Run unit and widget tests
flutter test
```

> **Windows Proxy Tip:** If `flutter test` fails to connect to `127.0.0.1` due to a local HTTP proxy (`WebSocketException ... 403`), set `NO_PROXY=127.0.0.1,localhost` in your shell before running `flutter test`.

---

## Known Issues & Limitations

We believe in transparent open-source documentation. Here are current known issues where help is welcome:

1. **Unlocalized Newer UI Strings**: Older core labels use `AppLocalizations` (`lib/l10n/*.arb`), while several newer dialogs, tooltips, and status bar labels still have hardcoded English strings and need to be moved into the `.arb` files.
2. **Android Storage Permission UX**: On Android 11+, if a user declines `MANAGE_EXTERNAL_STORAGE` on startup, `main.dart` redirects to settings without an in-app explanatory rationale screen or retry banner inside `HomePage`.
3. **iOS File Access Scope**: iOS currently only browses the app's own `Documents` sandbox directory; external cloud/Files providers (`UIDocumentPickerViewController` / security-scoped bookmarks) are not yet integrated.
4. **Windows Drive Enumeration Speed / Edge Cases**: `_getWindowsVolumes()` invokes PowerShell (`Get-CimInstance Win32_LogicalDisk`) on startup/refresh; while reliable, replacing it with a native Win32 FFI call (`GetLogicalDriveStrings` + `GetDriveType` + `GetDiskFreeSpaceEx`) would make startup instantaneous without spawning a subprocess.
5. **Thumbnail Cache Cleanup**: Cached image thumbnails in `cacheDir` are not automatically evicted when they exceed a disk budget.
6. **Large File Progress Streaming**: Copy/move runs cleanly in a background isolate with a spinner dialog, but does not yet stream byte-by-byte progress percentages or support cancellation mid-transfer.
7. **Unused Legacy Files**: `lib/helper/permission_helper.dart` and `lib/model/popup_menu_model.dart` remain in the repo from earlier iterations and can be consolidated or removed.

---

## Missing Features & Roadmap (Great for Contributors & Students)

Looking for a **Good First Issue**, a **college mini-project / capstone feature**, or a meaningful open-source PR? Pick any item below:

- [ ] **Archive Support (ZIP / TAR / 7z)**: Compress selected files/folders into `.zip` and extract archives directly in the app.
- [ ] **Built-in File Previews**: Lightweight internal viewers for images (zoom/swipe gallery), text/code files (with optional editor), audio, and PDFs.
- [ ] **Trash / Recycle Bin**: Soft-delete option with restore support instead of immediate permanent deletion.
- [ ] **Bookmarks / Favorites & Recent Files**: Pin custom folders to Quick Access and track recently opened files.
- [ ] **Drag & Drop Support**: Drag files between folders or drop external files from the OS file explorer into the app on Desktop.
- [ ] **Transfer Progress & Cancel**: Stream progress (`X MB / Y MB`, current filename) and allow cancelling long copy/move operations.
- [ ] **Batch Rename**: Rename multiple files at once with prefix/suffix/numbering patterns.
- [ ] **Duplicate File Finder & Storage Analyzer**: Visual storage breakdown (by file category/size) and duplicate detection via hashing.
- [ ] **Complete Localization (`l10n`)**: Move all remaining hardcoded UI strings into `lib/l10n/app_*.arb` and add new community languages.
- [ ] **TV / D-Pad Focus Support**: Full keyboard/remote D-pad focus highlights for Android TV & Google TV devices.
- [ ] **Native Windows FFI Drive Reader**: Replace PowerShell subprocess in `directory_helper.dart` with `dart:ffi` Win32 calls.
- [ ] **Automated Releases (CI/CD)**: GitHub Actions workflows to build and attach Android APK, Windows ZIP/MSIX, and Linux AppImage artifacts on tagged releases.

---

## Contributing

Contributions of all skill levels are welcome—whether it's fixing a typo, translating strings, writing tests, or building a major feature!

Please read our [Contributing Guide](CONTRIBUTING.md) and [Code of Conduct](CODE_OF_CONDUCT.md) before getting started:
1. Fork the repository and create a branch (`git checkout -b feat/your-feature` or `fix/your-bug`).
2. Keep code modular and clean, following existing folder conventions.
3. Run `flutter analyze` and `flutter test` before pushing.
4. Open a Pull Request describing what you changed and why.

---

## License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.
