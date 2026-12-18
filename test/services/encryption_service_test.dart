import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nyxo/services/encryption_service.dart';

void main() {
  final service = EncryptionService();

  setUp(() => service.initializeWithKey(List<int>.generate(32, (i) => i * 7 % 256)));

  group('encryptSecure / decryptSecure', () {
    test('round-trips Arabic and English text', () {
      const text = 'ملاحظة سرية — secret note ✨';
      final encrypted = service.encryptSecure(text);
      expect(encrypted, isNot(contains('secret')));
      expect(service.decryptSecure(encrypted), text);
    });

    test('uses a fresh random IV for every value', () {
      final a = service.encryptSecure('same text');
      final b = service.encryptSecure('same text');
      expect(a, isNot(b));
      expect(base64Decode(a.split(':').first), hasLength(16));
    });

    test('still reads notes written with the legacy fixed-IV format', () {
      final legacy = service.encrypt('old note');
      expect(legacy, isNot(contains(':')));
      expect(service.decryptSecure(legacy), 'old note');
    });

    test('returns unencrypted text unchanged, even when it contains a colon', () {
      expect(service.decryptSecure('Meeting: 3pm with Sara'), 'Meeting: 3pm with Sara');
      expect(service.decryptSecure(''), '');
    });
  });

  group('hashing', () {
    test('sha256 hash verifies content', () {
      final hash = service.hashContent('hello');
      expect(hash, '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824');
      expect(service.verifyContent('hello', hash), isTrue);
      expect(service.verifyContent('hello!', hash), isFalse);
      expect(service.shortHash('hello'), hash.substring(0, 8));
    });
  });

  test('generated passwords have the requested length and vary', () {
    final a = EncryptionService.generateSecurePassword(length: 32);
    expect(a, hasLength(32));
    expect(EncryptionService.generateSecurePassword(length: 32), isNot(a));
  });
}
