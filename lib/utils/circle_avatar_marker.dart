import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<Uint8List?> loadCircleAvatarMarker(
  String url, {
  double size = 120,
  double border = 6,
}) async {
  if (url.isEmpty) return null;
  try {
    final data = await NetworkAssetBundle(Uri.parse(url)).load(url);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final image = (await codec.getNextFrame()).image;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final circle = Rect.fromLTWH(
      border,
      border,
      size - border * 2,
      size - border * 2,
    );

    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2,
      Paint()..color = Colors.white,
    );
    canvas.clipPath(Path()..addOval(circle));
    paintImage(canvas: canvas, rect: circle, image: image, fit: BoxFit.cover);

    final result = await recorder.endRecording().toImage(
      size.toInt(),
      size.toInt(),
    );
    final png = await result.toByteData(format: ui.ImageByteFormat.png);
    return png?.buffer.asUint8List();
  } catch (_) {
    return null;
  }
}
