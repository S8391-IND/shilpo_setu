import 'dart:collection';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Offline salient-subject isolation for handicraft photos.
///
/// Pipeline (runs entirely inside a background isolate):
///  1. Decode + bake EXIF orientation (camera portrait shots!) + downscale.
///  2. Sample border strips (walls/floor) and greedily cluster them into a
///     small background palette.
///  3. Flood-fill from every border pixel through anything that matches the
///     palette -> "connected background". Craft pixels that merely *resemble*
///     the wall but sit inside the subject are never reached, so they survive.
///  4. Kill small disconnected background islands near the frame corners.
///  5. Feather the alpha edge (box blur) so the cutout composites softly.
///  6. Micro-contrast + saturation lift on surviving craft pixels.
///  7. Crop to the subject's bounding box (+padding) and encode RGBA PNG.
class AiBackgroundRemoverService {
  AiBackgroundRemoverService._();

  static Future<Uint8List?> isolateSubject(Uint8List rawBytes) async {
    try {
      return await compute(_process, rawBytes);
    } catch (e, st) {
      if (kDebugMode) {
        print('Background removal failed: $e\n$st');
      }
      return null;
    }
  }

  // ---------------------------------------------------------------- isolate

  static Uint8List? _process(Uint8List inputBytes) {
    final decoded = img.decodeImage(inputBytes);
    if (decoded == null) return null;

    // Camera JPEGs carry EXIF rotation; without baking it, portrait crafts
    // get segmented sideways.
    img.Image image = img.bakeOrientation(decoded);

    const maxDim = 720;
    if (image.width > maxDim || image.height > maxDim) {
      image = image.width >= image.height
          ? img.copyResize(image, width: maxDim, interpolation: img.Interpolation.average)
          : img.copyResize(image, height: maxDim, interpolation: img.Interpolation.average);
    }

    final w = image.width;
    final h = image.height;

    // -- 1. Perimeter sampling -------------------------------------------
    final samples = <List<int>>[];
    final bx = (w * 0.10).round().clamp(4, 48);
    final by = (h * 0.10).round().clamp(4, 48);

    void sample(int x, int y) {
      final p = image.getPixel(x, y);
      samples.add([p.r.toInt(), p.g.toInt(), p.b.toInt()]);
    }

    for (int x = 0; x < w; x += 4) {
      for (int y = 0; y < by; y += 4) sample(x, y);            // ceiling/wall
      for (int y = h - by; y < h; y += 4) sample(x, y);        // floor
    }
    for (int y = by; y < h - by; y += 4) {
      for (int x = 0; x < bx; x += 4) sample(x, y);            // left wall
      for (int x = w - bx; x < w; x += 4) sample(x, y);        // right wall
    }

    // -- 2. Greedy clustering into a compact background palette -----------
    final clusters = <_Cluster>[];
    for (final s in samples) {
      _Cluster? best;
      double bestD = double.infinity;
      for (final c in clusters) {
        final d = c.distanceTo(s[0], s[1], s[2]);
        if (d < bestD) {
          bestD = d;
          best = c;
        }
      }
      if (best != null && bestD < 30) {
        best.absorb(s[0], s[1], s[2]);
      } else {
        clusters.add(_Cluster(s[0], s[1], s[2]));
      }
    }
    clusters.sort((a, b) => b.count.compareTo(a.count));
    final palette = clusters.take(8).toList(); // dominant wall/floor tones

    // -- 3. Per-pixel distance to nearest background tone ------------------
    final bgDist = Float32List(w * h);
    for (int y = 0; y < h; y++) {
      final row = y * w;
      for (int x = 0; x < w; x++) {
        final p = image.getPixel(x, y);
        final r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt();
        double min = double.infinity;
        for (final c in palette) {
          final d = c.distanceTo(r, g, b);
          if (d < min) min = d;
        }
        bgDist[row + x] = min;
      }
    }

    // -- 4. Border-connected flood fill ------------------------------------
    // 0 = unknown, 1 = background, 2 = foreground
    const tolFill = 46.0;   // pixels this close to palette can be flooded
    const tolSoft = 78.0;   // feather band upper bound
    final mask = Uint8List(w * h);
    final queue = Queue<int>();

    void seed(int x, int y) {
      final i = y * w + x;
      if (mask[i] == 0 && bgDist[i] < tolFill) {
        mask[i] = 1;
        queue.add(i);
      }
    }

    for (int x = 0; x < w; x++) {
      seed(x, 0);
      seed(x, h - 1);
    }
    for (int y = 0; y < h; y++) {
      seed(0, y);
      seed(w - 1, y);
    }

    while (queue.isNotEmpty) {
      final i = queue.removeFirst();
      final x = i % w, y = i ~/ w;
      if (x > 0) seed(x - 1, y);
      if (x < w - 1) seed(x + 1, y);
      if (y > 0) seed(x, y - 1);
      if (y < h - 1) seed(x, y + 1);
    }

    // Catch disconnected bg patches in the outer ring (shelf gaps, corners).
    final cx = w / 2.0, cy = h / 2.0;
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final i = y * w + x;
        if (mask[i] != 0) continue;
        final dx = (x - cx) / (w * 0.5);
        final dy = (y - cy) / (h * 0.5);
        if (sqrt(dx * dx + dy * dy) > 0.88 && bgDist[i] < tolFill) {
          mask[i] = 1;
        }
      }
    }

    // -- 5. Build alpha with a soft band, then feather ----------------------
    final alpha = Uint8List(w * h);
    for (int i = 0; i < w * h; i++) {
      if (mask[i] == 1) {
        alpha[i] = 0;
      } else {
        final d = bgDist[i];
        // Only soften pixels that are borderline AND touch flooded background.
        alpha[i] = d >= tolSoft
            ? 255
            : (255 * ((d - tolFill) / (tolSoft - tolFill)).clamp(0.35, 1.0)).round();
      }
    }
    _boxBlurAlpha(alpha, w, h);
    _boxBlurAlpha(alpha, w, h); // two passes ≈ gaussian-ish 5px feather

    // -- 6. Compose RGBA output with pigment enhancement --------------------
    final out = img.Image(width: w, height: h, numChannels: 4);
    int minX = w, minY = h, maxX = -1, maxY = -1;

    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final i = y * w + x;
        final a = alpha[i];
        if (a == 0) {
          out.setPixelRgba(x, y, 0, 0, 0, 0);
          continue;
        }
        final p = image.getPixel(x, y);
        int r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt();

        // Micro-contrast around midpoint + gentle saturation lift.
        final lum = 0.299 * r + 0.587 * g + 0.114 * b;
        r = (lum + (r - lum) * 1.14).round();
        g = (lum + (g - lum) * 1.14).round();
        b = (lum + (b - lum) * 1.14).round();
        r = ((r - 128) * 1.06 + 132).round().clamp(0, 255);
        g = ((g - 128) * 1.06 + 130).round().clamp(0, 255);
        b = ((b - 128) * 1.06 + 128).round().clamp(0, 255);

        out.setPixelRgba(x, y, r, g, b, a);
        if (a > 24) {
          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }
    }

    if (maxX < 0) return null; // nothing survived: treat as failure upstream

    // -- 7. Crop to subject with 4% breathing room ---------------------------
    final padX = ((maxX - minX) * 0.04).round() + 2;
    final padY = ((maxY - minY) * 0.04).round() + 2;
    final cropped = img.copyCrop(
      out,
      x: (minX - padX).clamp(0, w - 1),
      y: (minY - padY).clamp(0, h - 1),
      width: (maxX - minX + 2 * padX).clamp(1, w),
      height: (maxY - minY + 2 * padY).clamp(1, h),
    );

    return Uint8List.fromList(img.encodePng(cropped));
  }

  static void _boxBlurAlpha(Uint8List a, int w, int h) {
    final src = Uint8List.fromList(a);
    for (int y = 1; y < h - 1; y++) {
      for (int x = 1; x < w - 1; x++) {
        final i = y * w + x;
        a[i] = ((src[i - w - 1] + src[i - w] + src[i - w + 1] +
                 src[i - 1] + src[i] + src[i + 1] +
                 src[i + w - 1] + src[i + w] + src[i + w + 1]) ~/ 9);
      }
    }
  }
}

class _Cluster {
  double r, g, b;
  int count = 1;
  _Cluster(int r0, int g0, int b0) : r = r0.toDouble(), g = g0.toDouble(), b = b0.toDouble();

  double distanceTo(int pr, int pg, int pb) =>
      sqrt((pr - r) * (pr - r) + (pg - g) * (pg - g) + (pb - b) * (pb - b));

  void absorb(int pr, int pg, int pb) {
    count++;
    r += (pr - r) / count;
    g += (pg - g) / count;
    b += (pb - b) / count;
  }
}
