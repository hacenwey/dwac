// ignore_for_file: avoid_print
// One-shot helper: prints the JSON to paste in Firestore to provision an
// admin account.
//
//   dart run tool/create_admin.dart [phone] [password] [name]
//
// Defaults: phone=+22200000000, password=admin123, name="Administrateur".
import 'package:dwac/services/password_hasher.dart';

void main(List<String> args) {
  final phone = args.isNotEmpty ? args[0] : '+22200000000';
  final password = args.length > 1 ? args[1] : 'admin123';
  final name = args.length > 2 ? args[2] : 'Administrateur';

  final hash = PasswordHasher.hash(password);

  print('=== DWAC admin seed ===');
  print('phone:    $phone');
  print('password: $password');
  print('name:     $name');
  print('');
  print('Paste this document at Firestore → users → (auto-id) :');
  print('');
  print('{');
  print('  "name": "$name",');
  print('  "phone": "$phone",');
  print('  "role": "admin",');
  print('  "address": null,');
  print('  "passwordHash": "$hash",');
  print('  "createdAt": <server timestamp via console>');
  print('}');
}
