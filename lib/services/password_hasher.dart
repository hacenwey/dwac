import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// PBKDF2-HMAC-SHA256 with a random per-user salt.
///
/// Storage format: `pbkdf2$<iterations>$<salt_b64>$<hash_b64>`.
/// 10 000 iterations is small by 2026 standards but fast enough for a phone
/// and miles better than a raw SHA-256. Bump it if you ever migrate the
/// hashes server-side.
class PasswordHasher {
  static const int _iterations = 10000;
  static const int _saltLength = 16;
  static const int _keyLength = 32;

  static String hash(String password) {
    final salt = _randomBytes(_saltLength);
    final key = _pbkdf2(password, salt, _iterations, _keyLength);
    return 'pbkdf2\$$_iterations\$${base64Url.encode(salt)}\$${base64Url.encode(key)}';
  }

  static bool verify(String password, String stored) {
    final parts = stored.split('\$');
    if (parts.length != 4 || parts[0] != 'pbkdf2') return false;
    final iterations = int.tryParse(parts[1]);
    if (iterations == null || iterations <= 0) return false;
    final salt = base64Url.decode(parts[2]);
    final expected = base64Url.decode(parts[3]);
    final candidate = _pbkdf2(password, salt, iterations, expected.length);
    return _constantTimeEquals(candidate, expected);
  }

  static List<int> _pbkdf2(
    String password,
    List<int> salt,
    int iterations,
    int keyLength,
  ) {
    final hmac = Hmac(sha256, utf8.encode(password));
    final blocks = (keyLength / 32).ceil();
    final out = <int>[];
    for (var b = 1; b <= blocks; b++) {
      final block = <int>[...salt, ...(_intToBytes(b))];
      var u = hmac.convert(block).bytes;
      final t = List<int>.from(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var k = 0; k < t.length; k++) {
          t[k] ^= u[k];
        }
      }
      out.addAll(t);
    }
    return out.sublist(0, keyLength);
  }

  static List<int> _intToBytes(int v) =>
      [(v >> 24) & 0xff, (v >> 16) & 0xff, (v >> 8) & 0xff, v & 0xff];

  static List<int> _randomBytes(int n) {
    final rand = Random.secure();
    return List<int>.generate(n, (_) => rand.nextInt(256));
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
