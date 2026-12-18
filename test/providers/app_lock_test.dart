import 'package:flutter_test/flutter_test.dart';
import 'package:nyxo/providers/app_lock_provider.dart';

void main() {
  group('PIN hashing', () {
    test('stores a salted hash, never the PIN itself', () {
      final stored = AppLockProvider.hashPin('4826');
      expect(stored, startsWith(r'sha256$'));
      expect(stored, isNot(contains('4826')));
      expect(AppLockProvider.hashPin('4826'), isNot(stored)); // different salt every time
    });

    test('verifies the right PIN and rejects others', () {
      final stored = AppLockProvider.hashPin('4826');
      expect(AppLockProvider.pinMatches(stored, '4826'), isTrue);
      expect(AppLockProvider.pinMatches(stored, '4827'), isFalse);
      expect(AppLockProvider.pinMatches(stored, ''), isFalse);
      expect(AppLockProvider.pinMatches('', '4826'), isFalse);
    });

    test('accepts legacy plain-text PINs so existing users can unlock and migrate', () {
      expect(AppLockProvider.isHashed('1234'), isFalse);
      expect(AppLockProvider.pinMatches('1234', '1234'), isTrue);
      expect(AppLockProvider.pinMatches('1234', '0000'), isFalse);
    });

    test('rejects malformed hashed values', () {
      expect(AppLockProvider.pinMatches(r'sha256$only-one-part', '1234'), isFalse);
    });
  });
}
