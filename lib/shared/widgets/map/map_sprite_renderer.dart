import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

abstract final class MapSpriteRenderer {
  static const double _scale = 3.0;

  static Future<Uint8List> iconToPng(
    IconData icon, {
    required double size,
    required Color color,
    bool fill = false,
  }) {
    final px = (size * _scale).ceil();

    return _toPng(px, (canvas) {
      final painter = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontSize: size * _scale,
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            color: color,
            fontVariations: [
              FontVariation('FILL', fill ? 1 : 0),
              const FontVariation('wght', 400),
              FontVariation('opsz', size),
            ],
          ),
        ),
      )..layout();

      painter.paint(
        canvas,
        ui.Offset((px - painter.width) / 2, (px - painter.height) / 2),
      );
    });
  }

  static Future<Uint8List> gradientCircleToPng({
    required double radius,
    required double strokeWidth,
    required Gradient gradient,
    required Color outlineColor,
  }) {
    final r = radius * _scale;
    final stroke = strokeWidth * _scale;
    final diameter = ((r + stroke) * 2).ceil();
    final center = ui.Offset(diameter / 2, diameter / 2);

    return _toPng(diameter, (canvas) {
      canvas.drawCircle(
        center,
        r,
        ui.Paint()
          ..shader = gradient.createShader(
            ui.Rect.fromCircle(center: center, radius: r),
          ),
      );
      canvas.drawCircle(
        center,
        r,
        ui.Paint()
          ..color = outlineColor
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    });
  }

  static Future<Uint8List> _toPng(
    int size,
    void Function(ui.Canvas canvas) draw,
  ) async {
    final recorder = ui.PictureRecorder();
    draw(ui.Canvas(recorder));
    final image = await recorder.endRecording().toImage(size, size);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }
}
