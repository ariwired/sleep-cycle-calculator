// Generates the app icon PNGs with Flutter's own canvas (no image editor).
//
// Run:  flutter test tool/generate_icon_test.dart
// Then: dart run flutter_launcher_icons
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = 1024.0;
const _bgTop = Color(0xFF1A2140);
const _bgBottom = Color(0xFF0B0F1A);
const _moon = Color(0xFFC5CDFF);
const _ring = Color(0xFF8C9EFF);

/// Draws the moon, stars and the "cycle" ring. [scale] shrinks the artwork
/// towards the center (adaptive icons need a safe zone of ~66%).
void _paintArtwork(Canvas canvas, {double scale = 1}) {
  canvas.save();
  canvas.translate(_size / 2, _size / 2);
  canvas.scale(scale);
  canvas.translate(-_size / 2, -_size / 2);

  const center = Offset(_size / 2, _size / 2);

  // Cycle ring: an almost-closed arc with a dot at its end.
  final ring = Paint()
    ..color = _ring
    ..style = PaintingStyle.stroke
    ..strokeWidth = 44
    ..strokeCap = StrokeCap.round;
  const radius = 330.0;
  const start = -math.pi / 2 + 0.35;
  const sweep = 2 * math.pi - 0.9;
  canvas.drawArc(
    Rect.fromCircle(center: center, radius: radius),
    start,
    sweep,
    false,
    ring,
  );
  final end =
      center +
      Offset(math.cos(start + sweep), math.sin(start + sweep)) * radius;
  canvas.drawCircle(end, 44, Paint()..color = _moon);

  // Crescent moon: a full circle minus an offset circle.
  final moonPath = Path.combine(
    PathOperation.difference,
    Path()..addOval(Rect.fromCircle(center: center, radius: 190)),
    Path()..addOval(
      Rect.fromCircle(center: center + const Offset(95, -70), radius: 165),
    ),
  );
  canvas.drawPath(moonPath, Paint()..color = _moon);

  // Stars.
  final star = Paint()..color = _moon;
  for (final (offset, r) in [
    (const Offset(610, 395), 22.0),
    (const Offset(680, 500), 14.0),
    (const Offset(585, 520), 10.0),
  ]) {
    canvas.drawCircle(offset, r, star);
  }
  canvas.restore();
}

void _paintBackground(Canvas canvas) {
  const rect = Rect.fromLTWH(0, 0, _size, _size);
  canvas.drawRect(
    rect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_bgTop, _bgBottom],
      ).createShader(rect),
  );
}

Future<void> _render(String path, void Function(Canvas) paint) async {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder));
  final image = await recorder.endRecording().toImage(
    _size.toInt(),
    _size.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path)..createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('generate icons', (tester) async {
    await tester.runAsync(() async {
      await _render('assets/icon/icon.png', (c) {
        _paintBackground(c);
        _paintArtwork(c);
      });
      await _render(
        'assets/icon/icon_foreground.png',
        (c) => _paintArtwork(c, scale: 0.62),
      );
    });
    expect(File('assets/icon/icon.png').existsSync(), isTrue);
  });
}
