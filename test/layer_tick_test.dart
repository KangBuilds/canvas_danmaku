import 'package:canvas_danmaku/layer_tick.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('repaints only while drawing, and once more after emptying', () {
    var repaints = 0;
    // Empty: the value follows, the layer is not repainted
    final tick = LayerTick()
      ..addListener(() => repaints++)
      ..update(1, drawing: false);
    expect((tick.value, repaints), (1, 0));

    tick
      ..update(2, drawing: true)
      ..update(3, drawing: true);
    expect((tick.value, repaints), (3, 2));

    // Emptied: once more, to clear what it drew last
    tick.update(4, drawing: false);
    expect((tick.value, repaints), (4, 3));
    tick.update(5, drawing: false);
    expect((tick.value, repaints), (5, 3));

    tick.refresh();
    expect(repaints, 4);
    tick.dispose();
  });
}
