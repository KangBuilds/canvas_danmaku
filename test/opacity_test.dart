import 'dart:ui' as ui;

import 'package:canvas_danmaku/base_danmaku_painter.dart';
import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:canvas_danmaku/scroll_danmaku_painter.dart';
import 'package:canvas_danmaku/static_danmaku_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records the alpha of every image drawn.
final class _Canvas implements Canvas {
  final alphas = <double>[];

  @override
  void drawImage(ui.Image image, Offset offset, Paint paint) =>
      alphas.add(paint.color.a);

  @override
  void drawImageRect(ui.Image image, Rect src, Rect dst, Paint paint) =>
      alphas.add(paint.color.a);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('${invocation.memberName}');
}

DanmakuItem _item() {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    const Rect.fromLTWH(0, 0, 40, 20),
    Paint()..color = Colors.white,
  );
  final picture = recorder.endRecording();
  final image = picture.toImageSync(40, 20);
  picture.dispose();
  return DanmakuItem(
    content: DanmakuContentItem('弹幕'),
    width: 40,
    height: 20,
    image: image,
  );
}

void main() {
  test('each danmaku is drawn with the opacity, no layer around it', () {
    final scroll = _item();
    final static_ = _item();
    final canvas = _Canvas();

    ScrollDanmakuPainter(
      length: 1,
      trackHeight: 20,
      danmakuItems: [
        [scroll],
      ],
      durationInMilliseconds: 7000,
      fontSize: 16,
      fontWeight: 4,
      strokeWidth: 1,
      running: true,
      tick: 0,
      opacity: 0.4,
    ).paint(canvas, const Size(400, 200));
    StaticDanmakuPainter(
      count: 1,
      trackHeight: 20,
      danmakuItems: [static_],
      staticDurationInMilliseconds: 4000,
      fontSize: 16,
      fontWeight: 4,
      strokeWidth: 1,
      tick: 0,
      opacity: 0.4,
    ).paint(canvas, const Size(400, 200));
    // The shared paint goes back to opaque for a painter without opacity
    BaseDanmakuPainter.paintImg(canvas, scroll, 0, 0);

    expect(canvas.alphas, hasLength(3));
    expect(canvas.alphas[0], closeTo(0.4, 0.01));
    expect(canvas.alphas[1], closeTo(0.4, 0.01));
    expect(canvas.alphas[2], 1.0);
    scroll.dispose();
    static_.dispose();
  });

  test('a new opacity repaints', () {
    StaticDanmakuPainter painter(double opacity) => StaticDanmakuPainter(
          count: 0,
          trackHeight: 20,
          danmakuItems: const [],
          staticDurationInMilliseconds: 4000,
          fontSize: 16,
          fontWeight: 4,
          strokeWidth: 1,
          tick: 0,
          opacity: opacity,
        );
    expect(painter(0.5).shouldRepaint(painter(1)), isTrue);
    expect(painter(0.5).shouldRepaint(painter(0.5)), isFalse);
  });

  testWidgets('scrolls a danmaku away and stops ticking', (tester) async {
    late DanmakuController<void> controller;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DanmakuScreen<void>(
          createdController: (c) => controller = c,
          option: const DanmakuOption(duration: 1),
          size: const Size(400, 200),
          opacity: 0.5,
        ),
      ),
    );

    expect(controller.addDanmaku(DanmakuContentItem('弹幕')), isTrue);
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.binding.hasScheduledFrame, isTrue);
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(controller.scrollDanmaku.expand((track) => track), isEmpty);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
