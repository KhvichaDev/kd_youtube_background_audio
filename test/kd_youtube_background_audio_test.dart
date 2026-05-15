import 'package:flutter_test/flutter_test.dart';

import 'package:kd_youtube_background_audio/kd_youtube_background_audio.dart';

void main() {
  test('adds one to input values', () {
    final calculator = Calculator();
    expect(calculator.addOne(2), 3);
    expect(calculator.addOne(-7), -6);
    expect(calculator.addOne(0), 1);
  });
}
