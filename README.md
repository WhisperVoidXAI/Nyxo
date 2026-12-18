# Nyxo — Private AI Notes

[![CI](https://github.com/WhisperVoidXAI/Nyxo/actions/workflows/ci.yml/badge.svg)](https://github.com/WhisperVoidXAI/Nyxo/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.22%2B-02569B?logo=flutter)
![On-device AI](https://img.shields.io/badge/AI-on--device-7C3AED)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20Windows%20%7C%20iOS%20%7C%20macOS%20%7C%20Linux-informational)

**Nyxo** is a privacy-first notes app with an AI assistant that runs **entirely on your device**.
Write and organise notes, chat with an assistant about them, summarise or improve text, and manage
tasks — without your notes ever leaving the phone. The language model (Qwen 2.5 1.5B Instruct, GGUF
Q4_K_M, ~1 GB) is downloaded once on first launch; after that the app works fully offline.

<div dir="rtl">

**Nyxo** تطبيق ملاحظات يضع الخصوصية أولاً، مع مساعد ذكاء اصطناعي يعمل **بالكامل على جهازك**: اكتب ملاحظاتك ونظّمها،
وتحدث مع المساعد عنها، ولخّص النصوص أو حسّنها، وأدر مهامك حسب الأولوية — دون أن تغادر ملاحظاتك هاتفك.
يُحمَّل النموذج (Qwen 2.5 بحجم ~1 جيجابايت) مرة واحدة عند أول تشغيل، وبعدها يعمل التطبيق دون إنترنت. يدعم العربية والإنجليزية.

</div>

## Features

| | |
|---|---|
| 📝 **Notes** | Markdown notes with categories, tags, mood, colours, pinning, favourites, search, word count and reading time |
| 🤖 **On-device AI chat** | Ask questions about your notes; streaming answers from a local LLM via `llama.cpp` (`llamadart`) |
| ✨ **AI writing tools** | Summarise a note, improve its text, suggest a title and tags |
| ✅ **Tasks** | Priorities, due dates, overdue/today views, links to notes |
| 🔒 **Privacy** | No account, no analytics, no cloud: notes encrypted at rest (AES-256, key in the OS keystore), optional PIN lock |
| 📥 **Robust model download** | Chunked, resumable download with retries, mirror fallback and progress |
| 🌍 **Arabic & English** | Full RTL support, switchable in-app; dark and light themes |
| 💻 **Cross-platform** | Android and Windows as primary targets; iOS, macOS and Linux projects included |

## Screenshots

### 📝 Notes List
![photo_8_2026-03-28_03-21-21](https://github.com/user-attachments/assets/ed61521d-03ef-4cfe-a9ea-a2495aa90e0f)
![photo_7_2026-03-28_03-21-21](https://github.com/user-attachments/assets/f6ba40c3-431a-49d8-a752-f14262093d04)

### 🤖 AI Chat with Notes
![photo_6_2026-03-28_03-21-21](https://github.com/user-attachments/assets/5a44ba09-538d-402c-a6f4-d6b13dadc800)

### 🕖 Task list
![photo_4_2026-03-28_03-21-21](https://github.com/user-attachments/assets/7861c165-5c86-479b-ac4a-5c5bebe06cfc)
![photo_3_2026-03-28_03-21-21](https://github.com/user-attachments/assets/61d0c940-ed9a-482a-955f-6de295caf189)
![photo_5_2026-03-28_03-21-21](https://github.com/user-attachments/assets/6d47b305-4592-46e7-9364-002c20f5ecf6)

### ⚙️ Settings
![photo_1_2026-03-28_03-21-21](https://github.com/user-attachments/assets/3a0d14ba-8183-45c8-88d1-721f4ab25483)

## Architecture

```
lib/
├── core/        theme, gradients, localisation (ar/en), routing, responsive helpers, constants
├── models/      Note, Task, ChatMessage (Hive types), AiModelInfo
├── services/    ai_service (local LLM), database_service (Hive), encryption_service (AES),
│                download_service (resumable model download)
├── providers/   state (provider): notes, tasks, chat, model, theme, locale, app lock
├── screens/     splash, download, home, note editor/detail, chat, tasks
└── widgets/     note & task cards, message bubbles, progress bar, empty states
```

- **Storage:** Hive boxes for notes, tasks, chats and settings. Note titles and bodies are encrypted with
  AES-256-CBC and a random IV per value; the key lives in Android Keystore / iOS Keychain
  (`flutter_secure_storage`).
- **AI:** `llamadart` loads the GGUF model from app storage; prompts are language-aware (Arabic/English),
  responses stream token by token and can be stopped.
- **App lock:** the PIN is stored as a salted SHA-256 hash and compared in constant time.

## Getting started

```bash
git clone https://github.com/WhisperVoidXAI/Nyxo.git
cd Nyxo
flutter pub get
flutter run                     # Android device/emulator, or: flutter run -d windows
```

Requirements: Flutter 3.22+ (Dart 3.4+), Android SDK 24+ for Android, Visual Studio with C++ for Windows.
On first launch the app downloads the model (~1 GB, Wi-Fi recommended). Release build: `flutter build apk --release`.

## Development

```bash
flutter analyze
flutter test
```

CI runs both on every push.

## Changes in this version

- **Fixed:** opening the notes list reset every note's "last modified" time (decryption went through `copyWith`,
  which stamped `now`), so sorting by last edit was meaningless
- **Security:** notes are now encrypted with a random IV per value instead of a fixed IV derived from the key
  (older notes are still read transparently)
- **Security:** the app-lock PIN was stored in plain text; it is now a salted hash (existing PINs migrate on the next unlock)
- Consistent app identity: name **Nyxo** everywhere (the UI said "Beyond Silence"), package `nyxo`,
  application id `com.whispervoidxai.nyxo` instead of the template `com.example.my_app`
- Replaced the commented-out template test with unit tests for notes, tasks, encryption and the PIN lock; added CI
- Removed a committed Gradle build report and ignored build outputs; real security policy instead of the template

## Contact

[LinkedIn — Ibrahim](https://www.linkedin.com/in/ibrahim-ai-eng/)

© 2026 Ibrahim AbdRabbo. All rights reserved. Any reproduction, distribution, or commercial use of this project
without explicit permission is prohibited.
