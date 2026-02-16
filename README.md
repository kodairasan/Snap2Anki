# Snap2Anki

Snap2Anki is a macOS menu bar app that captures two screenshots and creates an Anki card automatically.

## Features

- Menu bar resident app
- Global hotkey trigger
- Two-step capture flow (front first, back later)
- Clipboard-based screenshot ingestion (`screencapture -i -c -x`)
- Auto copy to Anki media folder
- Add note via AnkiConnect (`http://localhost:8765`)
- Local settings and logs

## Requirements

- macOS 13+
- Anki installed
- AnkiConnect add-on enabled
- Screen Recording permission

## How It Works

1. Trigger `Start Capture` (or your hotkey) to capture the front image.
2. Reveal your answer/content.
3. Trigger capture again to capture the back image.
4. Snap2Anki copies images into Anki media and sends `addNote`.

## Settings

- Deck Name / Model Name
- Front/Back field names
- Hotkey
- Allow duplicate
- Cancel behavior
- Anki profile and media path
- Dock icon visibility

## Notes

- This project currently targets local/offline workflow with localhost AnkiConnect.
- If profile names are localized (for example `ユーザー 1`), Snap2Anki auto-detects valid profile directories.
