import 'package:flutter_test/flutter_test.dart';
import 'package:informes_ut5/logic/nice_scale.dart';

void main() {
  test('la escala del eje Y usa valores redondos por encima del máximo', () {
    expect(niceTicks(7340), [0, 2000, 4000, 6000, 8000]);
    expect(niceTicks(950), [0, 200, 400, 600, 800, 1000]);
    expect(niceTicks(0), [0, 1]);
  });
}
