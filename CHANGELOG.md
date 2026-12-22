# Changelog

## Unreleased

- Add an action that switches the MacBook display between two chosen positions
  around an external display (left, right, above or below) with one shortcut.
- Copy text out of saved images with on-device recognition.
- Copy text as uppercase, lowercase or a single line, links without tracking
  parameters, and JSON with indentation.
- Filter history by text, links, images or files.
- Add Keep Mac Awake to the panel menu and to actions.
- Reduce idle wakeups, disk writes and image decoding.

## 0.3.1

- Show live login registration status and pending approval.
- Prevent enabling login startup from temporary or mounted-image copies.
- Avoid re-registering an unchanged global shortcut.
- Verify panel and Game Mode shortcut persistence across reloads.

## 0.3.0 — release candidate

- Add graphical local action editing, persistence, per-action global shortcuts,
  app launch/quit, confirmed Bash execution, and paired ON/OFF scripts.
- Add assisted Game Mode with manual keyboard confirmation and LinearMouse ownership.
- Add GameMode.command delegating to the installed app.
- Separate global hotkey event IDs; reject unrelated events.
- Preserve corrupt action files and report shortcut/storage errors.
- Add action persistence and script validation tests, installation/uninstallation docs.
- Automatic function-key switching is not implemented; manual validation remains open.

## 0.2.0

- Clipboard history, drag and paste, quick app launcher, configurable appearance.
- Retention, compact age labels, settings titlebar background, universal DMG packaging.
