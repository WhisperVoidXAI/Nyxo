import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../services/database_service.dart';

class AppLockProvider extends ChangeNotifier {
  final _db = DatabaseService();

  bool _enabled = false;

  /// Stored as `sha256$<salt>$<hash>`. PINs saved by older versions in plain text are
  /// still accepted once and re-saved in hashed form.
  String _storedPin = '';

  bool get isEnabled => _enabled;
  bool get hasPin => _storedPin.isNotEmpty;

  Future<void> load() async {
    _enabled = _db.getSetting<bool>(AppConstants.appLockEnabledKey, defaultValue: false) ?? false;
    _storedPin = _db.getSetting<String>(AppConstants.appLockPinKey, defaultValue: '') ?? '';
    notifyListeners();
  }

  Future<void> setPin(String pin) async {
    await _savePin(pin);
    if (!_enabled) {
      _enabled = true;
      await _db.saveSetting(AppConstants.appLockEnabledKey, true);
    }
    notifyListeners();
  }

  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    await _db.saveSetting(AppConstants.appLockEnabledKey, enabled);
    notifyListeners();
  }

  bool verify(String pin) {
    final ok = pinMatches(_storedPin, pin);
    if (ok && !isHashed(_storedPin)) {
      _savePin(pin); // migrate a legacy plain-text PIN
    }
    return ok;
  }

  Future<void> disableAndClear() async {
    _enabled = false;
    _storedPin = '';
    await _db.saveSetting(AppConstants.appLockEnabledKey, false);
    await _db.saveSetting(AppConstants.appLockPinKey, '');
    notifyListeners();
  }

  Future<void> _savePin(String pin) async {
    _storedPin = hashPin(pin);
    await _db.saveSetting(AppConstants.appLockPinKey, _storedPin);
  }

  // ─── PIN hashing ──────────────────────────────────────────────
  static const _prefix = r'sha256$';

  static bool isHashed(String stored) => stored.startsWith(_prefix);

  /// Salted SHA-256 of [pin]; a random 16-byte salt is generated unless one is given.
  static String hashPin(String pin, {String? salt}) {
    salt ??= base64UrlEncode(List<int>.generate(16, (_) => Random.secure().nextInt(256)));
    final digest = sha256.convert(utf8.encode('$salt:$pin'));
    return '$_prefix$salt\$$digest';
  }

  static bool pinMatches(String stored, String pin) {
    if (stored.isEmpty || pin.isEmpty) return false;
    if (!isHashed(stored)) return _constantTimeEquals(stored, pin);
    final parts = stored.substring(_prefix.length).split(r'$');
    if (parts.length != 2) return false;
    return _constantTimeEquals(hashPin(pin, salt: parts[0]), stored);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
