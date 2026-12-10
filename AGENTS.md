# Repository Guidelines

## Project Structure & Module Organization

This repository contains a small Omarchy bar-widget plugin. `manifest.json` declares the plugin ID, metadata, and QML entry point. `BarWidget.qml` implements the timer, bar button, popup controls, and notifications. `i18n/en.json` contains English translation strings. Keep new user-facing strings in the translation files and reference them through `strings.t()`.

## Development & Validation

There is no standalone build system, dependency manifest, or automated test suite in this repository. The widget runs inside the Omarchy shell and depends on its `qs.Commons` and `qs.Ui` modules.

- `python3 -m json.tool manifest.json` validates the plugin manifest syntax.
- `python3 -m json.tool i18n/en.json` validates the English translation file.
- Load the plugin in an Omarchy shell and exercise the bar button and popup to check QML changes in their intended environment.

## Coding Style & Naming

Follow the existing QML style: four-space indentation, camelCase properties and functions, descriptive IDs, and double-quoted strings. Keep the plugin ID in `manifest.json` consistent with `moduleName` in `BarWidget.qml`. Use lower camelCase translation keys such as `workMinutes`; preserve placeholders such as `%1` when editing translated text. Follow existing formatting when changing JSON; no formatter or linter is configured.

## Testing Guidelines

For timer changes, manually check start, pause, resume, reset, and both work-to-break and break-to-work transitions. Verify the countdown, duration controls, popup behavior, and completion notifications in the shell. Check changed translation strings in the UI. Add automated tests when introducing a suitable test harness, and document how to run them.

## Commits & Pull Requests

Start commit subjects with a Git emoji shortcode followed by a concise, descriptive summary, for example `:sparkles: Add timer presets`. Choose the emoji that best describes the change:

- `:sparkles:` for new features.
- `:bug:` for bug fixes.
- `:art:` for formatting or visual improvements.
- `:recycle:` for refactoring.
- `:memo:` for documentation.
- `:white_check_mark:` for tests.
- `:wrench:` for configuration changes.
- `:fire:` for removing code or files.

Pull requests should explain the behavior changed, identify any related issue, and describe validation performed. Include a screenshot or short recording for visible widget changes.
