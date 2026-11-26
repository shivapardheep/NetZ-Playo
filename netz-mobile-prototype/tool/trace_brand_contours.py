"""Recreate Flutter animation masks from the owner's unchanged logo.

Development only: requires opencv-python. Run from any directory, then dart
format lib/brand_contours.dart. Does not modify or rasterize the source image.
"""
from pathlib import Path
import cv2

root = Path(__file__).resolve().parents[1]
source = root / 'assets/net-z-original-wordmark.png'
image = cv2.imread(str(source))
assert image.shape[:2] == (724, 2172)
mask = (image.min(axis=2) < 180).astype('uint8') * 255
contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
contours = sorted((c for c in contours if cv2.contourArea(c) > 100),
                  key=lambda c: cv2.boundingRect(c)[0])
assert len(contours) == 7
output = """// Traced from the owner's original 2172 x 724 artwork, without modifying it.
// Contour threshold min RGB < 180; 0.8 source-pixel approximation.
// Seven paths: N, E outer, E bar, T, Z left, Z spine, Z right.
import 'package:flutter/material.dart';

class BrandContours {
  static const width = 2172.0, height = 724.0;
  static final List<Path> paths = coordinates.map((points) {
    final path = Path()..moveTo(points[0], points[1]);
    for (var i = 2; i < points.length; i += 2) {
      path.lineTo(points[i], points[i + 1]);
    }
    return path..close();
  }).toList(growable: false);
  static const List<List<double>> coordinates = [
"""
for contour in contours:
    points = cv2.approxPolyDP(contour, 0.8, True).flatten()
    output += '    [' + ', '.join(str(int(v)) for v in points) + '],\n'
output += '  ];\n}\n'
(root / 'lib/brand_contours.dart').write_text(output, encoding='utf-8')
