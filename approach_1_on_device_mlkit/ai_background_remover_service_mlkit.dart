import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_selfie_segmentation/google_mlkit_selfie_segmentation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

/// 100% Offline Google ML Kit On-Device Neural Segmentation Engine
class AiBackgroundRemoverService {
  AiBackgroundRemoverService._();

  static final SelfieSegmenter _segmenter = SelfieSegmenter(
    mode: SegmenterMode.single,
    enableRawSizeMask: true,
  );

  /// Isolates the handicraft / subject using Google ML Kit Deep Learning Neural Model
  static Future<Uint8List?> isolateSubject(Uint8List rawBytes, {String backdrop = 'white'}) async {
    try {
      // 1. Write to a temporary file for ML Kit processing
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/craft_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await tempFile.writeAsBytes(rawBytes);

      final inputImage = InputImage.fromFilePath(tempFile.path);
      final mask = await _segmenter.processImage(inputImage);

      // Clean up temporary image
      if (await tempFile.exists()) {
        await tempFile.delete();
      }

      if (mask == null) {
        return await compute(_processFallback, rawBytes);
      }

      // 2. Decode image and apply neural confidence map
      final decoded = img.decodeImage(rawBytes);
      if (decoded == null) return null;

      final baked = img.bakeOrientation(decoded);
      final imgWidth = baked.width;
      final imgHeight = baked.height;
      final maskWidth = mask.width;
      final maskHeight = mask.height;
      final confidences = mask.confidences;

      if (confidences.isEmpty) {
        return await compute(_processFallback, rawBytes);
      }

      // 3. Create transparent RGBA cutout
      final output = img.Image(width: imgWidth, height: imgHeight, numChannels: 4);

      for (int y = 0; y < imgHeight; y++) {
        final maskY = (y * maskHeight ~/ imgHeight).clamp(0, maskHeight - 1);
        for (int x = 0; x < imgWidth; x++) {
          final maskX = (x * maskWidth ~/ imgWidth).clamp(0, maskWidth - 1);
          final confIdx = maskY * maskWidth + maskX;
          final double conf = confidences[confIdx];

          final p = baked.getPixel(x, y);

          int alpha = 0;
          if (conf > 0.60) {
            alpha = 255;
          } else if (conf > 0.18) {
            final factor = (conf - 0.18) / 0.42;
            alpha = (255 * factor).round().clamp(0, 255);
          } else {
            alpha = 0;
          }

          if (alpha > 0) {
            final r = (p.r * 1.08 + 6).clamp(0, 255).toInt();
            final g = (p.g * 1.06 + 4).clamp(0, 255).toInt();
            final b = (p.b * 1.03 + 2).clamp(0, 255).toInt();
            output.setPixelRgba(x, y, r, g, b, alpha);
          } else {
            output.setPixelRgba(x, y, 0, 0, 0, 0);
          }
        }
      }

      return Uint8List.fromList(img.encodePng(output));
    } catch (e, st) {
      if (kDebugMode) {
        print('Google ML Kit Segmentation fallback: $e\n$st');
      }
      return await compute(_processFallback, rawBytes);
    }
  }

  // ---------------------------------------------------------------- Fallback

  static Uint8List? _processFallback(Uint8List inputBytes) {
    final decoded = img.decodeImage(inputBytes);
    if (decoded == null) return null;

    // 1. Fast downscale to 480px for instant sub-100ms execution
    img.Image image = decoded;
    const maxDim = 480;
    if (image.width > maxDim || image.height > maxDim) {
      image = image.width >= image.height
          ? img.copyResize(image, width: maxDim, interpolation: img.Interpolation.linear)
          : img.copyResize(image, height: maxDim, interpolation: img.Interpolation.linear);
    }

    image = img.bakeOrientation(image);

    final w = image.width;
    final h = image.height;

    // 2. Comprehensive Perimeter Background Sampling
    final bgSamples = <List<int>>[];
    final borderX = (w * 0.18).round().clamp(8, 60);
    final borderY = (h * 0.18).round().clamp(8, 60);

    // Sample top & bottom bands
    for (var x = 0; x < w; x += 4) {
      for (var y = 0; y < borderY; y += 4) {
        final p = image.getPixel(x, y);
        bgSamples.add([p.r.toInt(), p.g.toInt(), p.b.toInt()]);
      }
      for (var y = h - borderY; y < h; y += 4) {
        final p = image.getPixel(x, y);
        bgSamples.add([p.r.toInt(), p.g.toInt(), p.b.toInt()]);
      }
    }

    // Sample left & right bands
    for (var y = borderY; y < h - borderY; y += 4) {
      for (var x = 0; x < borderX; x += 4) {
        final p = image.getPixel(x, y);
        bgSamples.add([p.r.toInt(), p.g.toInt(), p.b.toInt()]);
      }
      for (var x = w - borderX; x < w; x += 4) {
        final p = image.getPixel(x, y);
        bgSamples.add([p.r.toInt(), p.g.toInt(), p.b.toInt()]);
      }
    }

    // Cluster into distinct background centroids (up to 8 clusters)
    final bgClusters = <List<int>>[];
    for (final s in bgSamples) {
      var matched = false;
      for (final c in bgClusters) {
        if (_colorDist(s[0], s[1], s[2], c[0], c[1], c[2]) < 22) {
          matched = true;
          break;
        }
      }
      if (!matched && bgClusters.length < 8) {
        bgClusters.add(s);
      }
    }

    // 3. Salient Radial & Chroma Segmentation Mask
    final alphaMask = Uint8List(w * h);
    final centerX = w / 2.0;
    final centerY = h / 2.0;
    final radiusX = w * 0.44;
    final radiusY = h * 0.44;

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final idx = y * w + x;
        final p = image.getPixel(x, y);
        final r = p.r.toInt();
        final g = p.g.toInt();
        final b = p.b.toInt();

        // Normalized radial distance from center (0 at center, 1 at edge ellipse)
        final dx = (x - centerX) / radiusX;
        final dy = (y - centerY) / radiusY;
        final distNorm = sqrt(dx * dx + dy * dy);

        // Find minimum distance to any background cluster
        var minBgDist = 999.0;
        for (final bg in bgClusters) {
          final d = _colorDist(r, g, b, bg[0], bg[1], bg[2]);
          if (d < minBgDist) minBgDist = d;
        }

        int alpha;
        if (distNorm >= 1.05) {
          // Unconditionally erase outer 15% frame perimeter
          alpha = 0;
        } else if (distNorm >= 0.75) {
          // Outer-middle ring: heavily erase anything resembling background
          if (minBgDist < 48) {
            alpha = 0;
          } else {
            final radialFade = ((1.05 - distNorm) / 0.30).clamp(0.0, 1.0);
            final colorStrength = ((minBgDist - 48) / 35).clamp(0.0, 1.0);
            alpha = (255 * radialFade * colorStrength).round();
          }
        } else if (distNorm >= 0.45) {
          // Mid-zone: erase clear background matches
          if (minBgDist < 35) {
            alpha = 0;
          } else if (minBgDist < 60) {
            final factor = ((minBgDist - 35) / 25).clamp(0.0, 1.0);
            alpha = (255 * factor).round();
          } else {
            alpha = 255;
          }
        } else {
          // Core subject zone: protect handicraft foreground
          if (minBgDist < 20 && distNorm > 0.30) {
            alpha = ((minBgDist / 20) * 255).round();
          } else {
            alpha = 255;
          }
        }

        alphaMask[idx] = alpha.clamp(0, 255);
      }
    }

    // 4. Soft Edge Feathering (Box Blur)
    final feathered = _boxBlurAlpha(alphaMask, w, h, radius: 2);

    // 5. Crop to Bounding Box with Padding
    var minX = w, maxX = 0, minY = h, maxY = 0;
    var fgCount = 0;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (feathered[y * w + x] > 25) {
          fgCount++;
          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }
    }

    // If subject not found, default to center 70% box
    if (fgCount < 50 || minX >= maxX || minY >= maxY) {
      minX = (w * 0.15).round();
      maxX = (w * 0.85).round();
      minY = (h * 0.15).round();
      maxY = (h * 0.85).round();
    }

    final padX = (w * 0.04).round();
    final padY = (h * 0.04).round();
    minX = (minX - padX).clamp(0, w - 1);
    maxX = (maxX + padX).clamp(0, w - 1);
    minY = (minY - padY).clamp(0, h - 1);
    maxY = (maxY + padY).clamp(0, h - 1);

    final cropW = maxX - minX + 1;
    final cropH = maxY - minY + 1;

    final output = img.Image(width: cropW, height: cropH, numChannels: 4);

    // 6. Output Generation with Color Vibrance Enhancement
    for (var y = 0; y < cropH; y++) {
      final srcY = minY + y;
      for (var x = 0; x < cropW; x++) {
        final srcX = minX + x;
        final p = image.getPixel(srcX, srcY);
        final a = feathered[srcY * w + srcX];

        if (a < 5) {
          output.setPixelRgba(x, y, 0, 0, 0, 0);
          continue;
        }

        // Color enrichment for craft pigments (warm clay, deep silk, dokra brass)
        final r = (p.r * 1.10 + 8).clamp(0, 255).toInt();
        final g = (p.g * 1.08 + 6).clamp(0, 255).toInt();
        final b = (p.b * 1.04 + 4).clamp(0, 255).toInt();

        output.setPixelRgba(x, y, r, g, b, a);
      }
    }

    return Uint8List.fromList(img.encodePng(output));
  }

  // ---------------------------------------------------------------- helpers

  static double _colorDist(int r1, int g1, int b1, int r2, int g2, int b2) {
    final dr = r1 - r2;
    final dg = g1 - g2;
    final db = b1 - b2;
    return sqrt(2 * dr * dr + 4 * dg * dg + 3 * db * db);
  }

  /// 1D separable box blur on the 8-bit alpha buffer for smooth edge feathering.
  static Uint8List _boxBlurAlpha(Uint8List src, int w, int h, {int radius = 2}) {
    final tmp = Uint8List(w * h);
    final dst = Uint8List(w * h);
    final size = 2 * radius + 1;

    // Horizontal pass
    for (var y = 0; y < h; y++) {
      final row = y * w;
      var sum = 0;
      for (var k = -radius; k <= radius; k++) {
        sum += src[row + k.clamp(0, w - 1)];
      }
      for (var x = 0; x < w; x++) {
        tmp[row + x] = (sum / size).round().clamp(0, 255);
        final left = (x - radius).clamp(0, w - 1);
        final right = (x + radius + 1).clamp(0, w - 1);
        sum += src[row + right] - src[row + left];
      }
    }

    // Vertical pass
    for (var x = 0; x < w; x++) {
      var sum = 0;
      for (var k = -radius; k <= radius; k++) {
        sum += tmp[k.clamp(0, h - 1) * w + x];
      }
      for (var y = 0; y < h; y++) {
        dst[y * w + x] = (sum / size).round().clamp(0, 255);
        final top = (y - radius).clamp(0, h - 1);
        final bottom = (y + radius + 1).clamp(0, h - 1);
        sum += tmp[bottom * w + x] - tmp[top * w + x];
      }
    }

    return dst;
  }
}

