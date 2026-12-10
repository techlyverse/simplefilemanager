# Contributing to Simple File Manager

Thank you for your interest in contributing to **Simple File Manager**! Whether you are an experienced Flutter developer, a first-time open-source contributor, or a college student building your portfolio, we are thrilled to have you here.

---

## Ways to Contribute

- **Fix bugs** reported in GitHub Issues or listed in [README.md](README.md#known-issues--limitations).
- **Build missing features** from the [Roadmap](README.md#missing-features--roadmap-great-for-contributors--students).
- **Add or update translations** in `lib/l10n/*.arb`.
- **Improve tests** in `test/` for file operations, edge cases, and responsive UI.
- **Test on different platforms** (especially Linux distros, macOS, and iOS) and share findings.
- **Improve documentation** and code comments where logic is non-obvious.

---

## Development Setup

1. **Fork** the repository on GitHub (`Techlyverse/simplefilemanager`).
2. **Clone** your fork locally:
   ```bash
   git clone https://github.com/<your-username>/simplefilemanager.git
   cd simplefilemanager
   ```
3. **Add the upstream remote** so you can stay synced:
   ```bash
   git remote add upstream https://github.com/Techlyverse/simplefilemanager.git
   ```
4. **Install dependencies & generate localizations**:
   ```bash
   flutter pub get
   flutter gen-l10n
   ```
5. **Run the app**:
   ```bash
   flutter run
   ```

---

## Coding Standards & Project Conventions

- **Package imports**: This project uses `package:material_ui/material_ui.dart` for Material widgets/theming (matching `analysis_options.yaml` and the Flutter SDK setup). Do not mix `package:flutter/material.dart` with `package:material_ui/material_ui.dart`.
- **Keep UI non-blocking**: Heavy filesystem traversal, recursive size calculations, and bulk copy/move operations should run in a background Dart `Isolate` (`lib/services/`), never on the main UI thread.
- **Keep code modular**:
  - Put new data models in `lib/model/`.
  - Put filesystem/background services in `lib/services/`.
  - Put reusable dialogs in `lib/presentation/dialogs/`.
  - Put shared UI action handlers in `lib/presentation/actions/`.
- **Cross-platform paths**: Always use `package:path` (`p.join`, `p.basename`, `p.equals`, `p.normalize`) instead of hardcoded `/` or `\` separators.
- **Localization**: When adding user-facing text, prefer adding keys to `lib/l10n/app_en.arb` (and corresponding `.arb` files) and running `flutter gen-l10n`.

---

## Branch & Commit Guidelines

1. Create a descriptive branch from `main`:
   - Feature: `git checkout -b feat/zip-extraction`
   - Bug fix: `git checkout -b fix/windows-drive-refresh`
   - Docs/Tests: `git checkout -b docs/update-readme` or `test/add-sorting-tests`
2. Write clear, concise commit messages:
   - `feat: add zip archive extraction dialog`
   - `fix: handle permission denied when listing root folders`
   - `docs: add architecture diagram to README`

---

## Before Submitting a Pull Request

Run both checks locally and ensure they pass with zero warnings/errors:

```bash
flutter analyze
flutter test
```

When opening your Pull Request:
- Link the related Issue (e.g. `Closes #12`) if applicable.
- Summarize **what** changed, **why**, and **which platforms** you tested on.
- Attach screenshots or screen recordings for any UI changes.
