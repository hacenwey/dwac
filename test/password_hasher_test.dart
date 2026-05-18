import 'package:dwac/services/password_hasher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PasswordHasher', () {
    test('verify returns true for the right password', () {
      final h = PasswordHasher.hash('pharma123');
      expect(PasswordHasher.verify('pharma123', h), isTrue);
    });

    test('verify returns false for the wrong password', () {
      final h = PasswordHasher.hash('pharma123');
      expect(PasswordHasher.verify('pharma124', h), isFalse);
      expect(PasswordHasher.verify('', h), isFalse);
    });

    test('two hashes of the same password differ (salt is random)', () {
      final a = PasswordHasher.hash('same');
      final b = PasswordHasher.hash('same');
      expect(a, isNot(equals(b)));
      expect(PasswordHasher.verify('same', a), isTrue);
      expect(PasswordHasher.verify('same', b), isTrue);
    });

    test('verify rejects malformed stored hashes', () {
      expect(PasswordHasher.verify('x', 'not-a-hash'), isFalse);
      expect(PasswordHasher.verify('x', r'pbkdf2$abc$def'), isFalse);
    });
  });
}
