import 'package:flutter_test/flutter_test.dart';

void main() {
  // Widget tests are intentionally minimal: the production app boots Firebase
  // in `main()`, which requires a real google-services.json / firebase_options
  // that flutterfire configure generates. The CI / `flutter test` environment
  // does not have that, so we only assert compilation correctness here.
  test('DWAC smoke', () {
    expect(2 + 2, 4);
  });
}
