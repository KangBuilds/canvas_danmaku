import 'package:flutter/foundation.dart';

/// One danmaku layer's tick. Its value is always the current tick, but its
/// listeners, the layer's painter, hear of it only while the layer has
/// danmaku to draw, and once more when it empties, to clear what it drew
/// last: an empty layer repainted every frame for nothing.
final class LayerTick extends ChangeNotifier
    implements ValueListenable<double> {
  LayerTick([this._value = 0]);

  double _value;
  bool _drawing = false;

  @override
  double get value => _value;

  void update(double tick, {required bool drawing}) {
    _value = tick;
    if (drawing || _drawing) {
      _drawing = drawing;
      notifyListeners();
    }
  }

  /// Repaints the layer as it is now, after its danmaku were cleared.
  void refresh() => notifyListeners();
}
