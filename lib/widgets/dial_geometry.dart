import 'dart:math';

import 'package:flutter/material.dart';

bool dialCenterHoveredAt(Offset position) {
  const center = Offset(88, 122);
  const dialRadius = 87.0;
  const ringWidth = dialRadius * 0.34;
  return (position - center).distance < dialRadius - ringWidth;
}

int? dialIndexAt(Offset position, int segmentCount) {
  const center = Offset(88, 122);
  const dialRadius = 87.0;
  const ringWidth = dialRadius * 0.34;
  final delta = position - center;
  if (delta.distance < dialRadius - ringWidth || delta.distance > dialRadius) {
    return null;
  }
  final step = 2 * pi / segmentCount;
  final startAngle = pi / 2 - step / 2;
  final angle = atan2(delta.dy, delta.dx);
  var relativeAngle = (angle - startAngle) % (2 * pi);
  if (relativeAngle < 0) relativeAngle += 2 * pi;
  return (relativeAngle / step).floor().clamp(0, segmentCount - 1);
}
