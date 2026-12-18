# Security Policy

## Supported versions

Only the latest release on the `main` branch receives security fixes.

## Reporting a vulnerability

Please **do not open a public issue** for security problems. Report them privately through
GitHub's [private vulnerability reporting](https://github.com/WhisperVoidXAI/Nyxo/security/advisories/new)
with steps to reproduce and the affected platform/version. You can expect an initial response within 7 days.

## Security model

- Nyxo has no backend and no accounts; the only network access is the one-time download of the AI model.
- Note titles and contents are encrypted at rest with AES-256-CBC using a random IV per value. The key is
  generated on the device and stored in the platform keystore (Android Keystore / iOS Keychain).
- The optional app-lock PIN is stored as a salted SHA-256 hash.
- Chat history, tasks and settings are stored locally (not encrypted) inside the app's private storage.
