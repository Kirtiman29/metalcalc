import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/metal_shape_model.dart';

/// 3D isometric extruded cross-section illustration for a [MetalShapeType].
///
/// Renders a steel-shaded 3D extruded body with a high-visibility crimson red
/// cutting face so workers can immediately distinguish solid bars, hollow pipes,
/// tubes, beams, channels, angles, plates, and rebars at a glance.
class ShapeSchematicIcon extends StatelessWidget {
  const ShapeSchematicIcon({
    required this.shapeType,
    this.size = 48,
    this.isSelected = false,
    this.compact = false,
    super.key,
  });

  final MetalShapeType shapeType;
  final double size;
  final bool isSelected;

  /// When true, renders tightly without outer card padding (ideal inside chips).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Industrial crimson cut face contrasts cleanly against steel body & blue UI.
    final faceFillColor = isDark
        ? const Color(0xFFEF5350)
        : const Color(0xFFD32F2F);
    final bodyTopColor = isDark
        ? const Color(0xFF4B5B70)
        : const Color(0xFFE6ECF4);
    final bodySideColor = isDark
        ? const Color(0xFF344254)
        : const Color(0xFFCBD5E1);
    final cavityColor = isDark
        ? const Color(0xFF1A222D)
        : const Color(0xFFF8FAFC);
    final outlineColor = isDark
        ? const Color(0xFFE2E8F0)
        : const Color(0xFF1E293B);

    final painterWidget = CustomPaint(
      size: Size.square(compact ? size : size - 8),
      painter: _Shape3DPainter(
        shapeType: shapeType,
        faceFillColor: faceFillColor,
        bodyTopColor: bodyTopColor,
        bodySideColor: bodySideColor,
        cavityColor: cavityColor,
        outlineColor: outlineColor,
        strokeWidth: compact ? 1.15 : (size >= 64 ? 1.85 : 1.45),
        showHighlightBorder: isSelected && !compact,
        highlightColor: scheme.primary,
      ),
    );

    if (compact) {
      return SizedBox(width: size, height: size, child: painterWidget);
    }

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isSelected
            ? metrology.primaryFixed.withValues(alpha: 0.45)
            : metrology.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
        border: isSelected
            ? Border.all(color: scheme.primary.withValues(alpha: 0.35), width: 1)
            : null,
      ),
      child: painterWidget,
    );
  }
}

class _ExtrudedQuad {
  const _ExtrudedQuad({
    required this.a,
    required this.b,
    required this.c,
    required this.d,
    required this.isTopLit,
    required this.sortDepth,
  });

  final Offset a;
  final Offset b;
  final Offset c;
  final Offset d;
  final bool isTopLit;
  final double sortDepth;
}

class _Shape3DPainter extends CustomPainter {
  const _Shape3DPainter({
    required this.shapeType,
    required this.faceFillColor,
    required this.bodyTopColor,
    required this.bodySideColor,
    required this.cavityColor,
    required this.outlineColor,
    required this.strokeWidth,
    required this.showHighlightBorder,
    required this.highlightColor,
  });

  final MetalShapeType shapeType;
  final Color faceFillColor;
  final Color bodyTopColor;
  final Color bodySideColor;
  final Color cavityColor;
  final Color outlineColor;
  final double strokeWidth;
  final bool showHighlightBorder;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final minDim = math.min(size.width, size.height);
    final longDepth = Offset(minDim * 0.28, -minDim * 0.19);
    final shortDepth = Offset(minDim * 0.12, -minDim * 0.08);

    // Center shifted down-left so top-right 3D extrusion stays well-balanced.
    Offset centeredOrigin(Offset depth) => Offset(
          (size.width / 2) - (depth.dx * 0.45),
          (size.height / 2) - (depth.dy * 0.45),
        );

    switch (shapeType) {
      case MetalShapeType.roundBar:
        _drawCylinder(
          canvas,
          center: centeredOrigin(longDepth),
          outerR: minDim * 0.25,
          depth: longDepth,
        );
      case MetalShapeType.roundPipe:
        _drawCylinder(
          canvas,
          center: centeredOrigin(longDepth),
          outerR: minDim * 0.27,
          innerR: minDim * 0.16,
          depth: longDepth,
        );
      case MetalShapeType.roundRing:
        _drawCylinder(
          canvas,
          center: centeredOrigin(shortDepth),
          outerR: minDim * 0.34,
          innerR: minDim * 0.17,
          depth: shortDepth,
        );
      case MetalShapeType.circularPlate:
        _drawCylinder(
          canvas,
          center: centeredOrigin(shortDepth),
          outerR: minDim * 0.34,
          depth: shortDepth,
        );
      case MetalShapeType.rebar:
        _drawCylinder(
          canvas,
          center: centeredOrigin(longDepth),
          outerR: minDim * 0.24,
          depth: longDepth,
          isRebar: true,
        );
      case MetalShapeType.squareBar:
        final c = centeredOrigin(longDepth);
        final half = minDim * 0.23;
        _drawPolygon(
          canvas,
          pts: _rectPts(c, half * 2, half * 2),
          depth: longDepth,
        );
      case MetalShapeType.rectangularBar:
        final c = centeredOrigin(longDepth);
        _drawPolygon(
          canvas,
          pts: _rectPts(c, minDim * 0.46, minDim * 0.28),
          depth: longDepth,
        );
      case MetalShapeType.flatBar:
        final c = centeredOrigin(longDepth);
        _drawPolygon(
          canvas,
          pts: _rectPts(c, minDim * 0.50, minDim * 0.16),
          depth: longDepth,
        );
      case MetalShapeType.metalPlate:
        final c = centeredOrigin(longDepth * 0.85);
        _drawPolygon(
          canvas,
          pts: _rectPts(c, minDim * 0.56, minDim * 0.14),
          depth: longDepth * 0.85,
        );
      case MetalShapeType.metalSheet:
        final c = centeredOrigin(longDepth * 0.9);
        _drawPolygon(
          canvas,
          pts: _rectPts(c, minDim * 0.58, minDim * 0.08),
          depth: longDepth * 0.9,
        );
      case MetalShapeType.squareTube:
        final c = centeredOrigin(longDepth);
        _drawPolygon(
          canvas,
          pts: _rectPts(c, minDim * 0.48, minDim * 0.48),
          innerHole: _rectPts(c, minDim * 0.28, minDim * 0.28),
          depth: longDepth,
        );
      case MetalShapeType.rectangularTube:
        final c = centeredOrigin(longDepth);
        _drawPolygon(
          canvas,
          pts: _rectPts(c, minDim * 0.54, minDim * 0.38),
          innerHole: _rectPts(c, minDim * 0.34, minDim * 0.20),
          depth: longDepth,
        );
      case MetalShapeType.hexagonalBar:
        final c = centeredOrigin(longDepth);
        final r = minDim * 0.27;
        final pts = <Offset>[];
        // Start at top-right (-pi/3) clockwise so polygon orientation matches helper.
        for (var i = 0; i < 6; i++) {
          final angle = -(math.pi / 3) + (math.pi / 3) * i;
          pts.add(Offset(c.dx + r * math.cos(angle), c.dy + r * math.sin(angle)));
        }
        _drawPolygon(canvas, pts: pts, depth: longDepth);
      case MetalShapeType.equalAngle:
      case MetalShapeType.unequalAngle:
        final c = centeredOrigin(longDepth);
        final w = minDim * (shapeType == MetalShapeType.equalAngle ? 0.48 : 0.56);
        final h = minDim * 0.48;
        final t = minDim * 0.12;
        final left = c.dx - w / 2;
        final top = c.dy - h / 2;
        final right = c.dx + w / 2;
        final bottom = c.dy + h / 2;
        _drawPolygon(
          canvas,
          pts: [
            Offset(left, top),
            Offset(left + t, top),
            Offset(left + t, bottom - t),
            Offset(right, bottom - t),
            Offset(right, bottom),
            Offset(left, bottom),
          ],
          depth: longDepth,
        );
      case MetalShapeType.iBeam:
      case MetalShapeType.hBeam:
        final c = centeredOrigin(longDepth);
        final w = minDim * (shapeType == MetalShapeType.hBeam ? 0.48 : 0.38);
        final h = minDim * 0.52;
        final tf = minDim * 0.10;
        final tw = minDim * 0.10;
        _drawPolygon(
          canvas,
          pts: [
            Offset(c.dx - w / 2, c.dy - h / 2),
            Offset(c.dx + w / 2, c.dy - h / 2),
            Offset(c.dx + w / 2, c.dy - h / 2 + tf),
            Offset(c.dx + tw / 2, c.dy - h / 2 + tf),
            Offset(c.dx + tw / 2, c.dy + h / 2 - tf),
            Offset(c.dx + w / 2, c.dy + h / 2 - tf),
            Offset(c.dx + w / 2, c.dy + h / 2),
            Offset(c.dx - w / 2, c.dy + h / 2),
            Offset(c.dx - w / 2, c.dy + h / 2 - tf),
            Offset(c.dx - tw / 2, c.dy + h / 2 - tf),
            Offset(c.dx - tw / 2, c.dy - h / 2 + tf),
            Offset(c.dx - w / 2, c.dy - h / 2 + tf),
          ],
          depth: longDepth,
        );
      case MetalShapeType.cChannel:
        final c = centeredOrigin(longDepth);
        final w = minDim * 0.38;
        final h = minDim * 0.52;
        final t = minDim * 0.10;
        _drawPolygon(
          canvas,
          pts: [
            Offset(c.dx - w / 2, c.dy - h / 2),
            Offset(c.dx + w / 2, c.dy - h / 2),
            Offset(c.dx + w / 2, c.dy - h / 2 + t),
            Offset(c.dx - w / 2 + t, c.dy - h / 2 + t),
            Offset(c.dx - w / 2 + t, c.dy + h / 2 - t),
            Offset(c.dx + w / 2, c.dy + h / 2 - t),
            Offset(c.dx + w / 2, c.dy + h / 2),
            Offset(c.dx - w / 2, c.dy + h / 2),
          ],
          depth: longDepth,
        );
      case MetalShapeType.tSection:
        final c = centeredOrigin(longDepth);
        final w = minDim * 0.48;
        final h = minDim * 0.46;
        final t = minDim * 0.11;
        _drawPolygon(
          canvas,
          pts: [
            Offset(c.dx - w / 2, c.dy - h / 2),
            Offset(c.dx + w / 2, c.dy - h / 2),
            Offset(c.dx + w / 2, c.dy - h / 2 + t),
            Offset(c.dx + t / 2, c.dy - h / 2 + t),
            Offset(c.dx + t / 2, c.dy + h / 2),
            Offset(c.dx - t / 2, c.dy + h / 2),
            Offset(c.dx - t / 2, c.dy - h / 2 + t),
            Offset(c.dx - w / 2, c.dy - h / 2 + t),
          ],
          depth: longDepth,
        );
      case MetalShapeType.customSection:
        final c = centeredOrigin(longDepth);
        _drawPolygon(
          canvas,
          pts: [
            Offset(c.dx - minDim * 0.16, c.dy - minDim * 0.24),
            Offset(c.dx + minDim * 0.18, c.dy - minDim * 0.22),
            Offset(c.dx + minDim * 0.26, c.dy + minDim * 0.06),
            Offset(c.dx + minDim * 0.02, c.dy + minDim * 0.24),
            Offset(c.dx - minDim * 0.24, c.dy + minDim * 0.08),
          ],
          depth: longDepth,
        );
    }
  }

  List<Offset> _rectPts(Offset center, double w, double h) => [
        Offset(center.dx - w / 2, center.dy - h / 2),
        Offset(center.dx + w / 2, center.dy - h / 2),
        Offset(center.dx + w / 2, center.dy + h / 2),
        Offset(center.dx - w / 2, center.dy + h / 2),
      ];

  Paint _strokePaint([double scale = 1.0]) => Paint()
    ..color = outlineColor
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth * scale
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  /// Draws an extruded 3D prism from a clockwise polygon [pts].
  void _drawPolygon(
    Canvas canvas, {
    required List<Offset> pts,
    required Offset depth,
    List<Offset>? innerHole,
  }) {
    final visibleQuads = <_ExtrudedQuad>[];

    for (var i = 0; i < pts.length; i++) {
      final p0 = pts[i];
      final p1 = pts[(i + 1) % pts.length];
      final edge = p1 - p0;
      // Clockwise polygon in +y-down coordinates -> outward edge normal:
      final outwardNormal = Offset(edge.dy, -edge.dx);
      final dot = outwardNormal.dx * depth.dx + outwardNormal.dy * depth.dy;
      if (dot > 0) {
        final mid = (p0 + p1) / 2;
        visibleQuads.add(
          _ExtrudedQuad(
            a: p0,
            b: p1,
            c: p1 + depth,
            d: p0 + depth,
            isTopLit: outwardNormal.dy < 0,
            // Draw lower-y-inverted (bottom/inner) faces first so upper flanges
            // naturally overlap overhangs cleanly.
            sortDepth: mid.dy - (mid.dx * 0.25),
          ),
        );
      }
    }

    // Painter's order for concave flanged beams: lower/recessed faces first.
    visibleQuads.sort((q1, q2) => q2.sortDepth.compareTo(q1.sortDepth));

    final stroke = _strokePaint();
    for (final q in visibleQuads) {
      final path = Path()
        ..moveTo(q.a.dx, q.a.dy)
        ..lineTo(q.b.dx, q.b.dy)
        ..lineTo(q.c.dx, q.c.dy)
        ..lineTo(q.d.dx, q.d.dy)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = q.isTopLit ? bodyTopColor : bodySideColor
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(path, stroke);
    }

    // Draw front cutting face (bold crimson red, evenOdd cutout if hollow).
    final frontPath = Path()..addPolygon(pts, true);
    if (innerHole != null) {
      frontPath
        ..addPolygon(innerHole, true)
        ..fillType = PathFillType.evenOdd;
    }

    canvas.drawPath(
      frontPath,
      Paint()
        ..color = faceFillColor
        ..style = PaintingStyle.fill,
    );

    if (innerHole != null) {
      final holePath = Path()..addPolygon(innerHole, true);
      canvas.drawPath(
        holePath,
        Paint()
          ..color = cavityColor
          ..style = PaintingStyle.fill,
      );

      // Draw authentic 3D inner cavity wall corner line inside the hollow bore.
      canvas.save();
      canvas.clipPath(holePath);
      final cavityBottomLeft = innerHole[3];
      final cavityTopLeft = innerHole[0];
      final cavityBottomRight = innerHole[2];
      final cavityBackCorner = cavityBottomLeft + depth;

      final leftInnerWall = Path()
        ..moveTo(cavityTopLeft.dx, cavityTopLeft.dy)
        ..lineTo(cavityBottomLeft.dx, cavityBottomLeft.dy)
        ..lineTo(cavityBackCorner.dx, cavityBackCorner.dy)
        ..lineTo(cavityTopLeft.dx + depth.dx, cavityTopLeft.dy + depth.dy)
        ..close();
      canvas.drawPath(
        leftInnerWall,
        Paint()
          ..color = bodySideColor.withValues(alpha: 0.72)
          ..style = PaintingStyle.fill,
      );

      final bottomInnerWall = Path()
        ..moveTo(cavityBottomLeft.dx, cavityBottomLeft.dy)
        ..lineTo(cavityBottomRight.dx, cavityBottomRight.dy)
        ..lineTo(
          cavityBottomRight.dx + depth.dx,
          cavityBottomRight.dy + depth.dy,
        )
        ..lineTo(cavityBackCorner.dx, cavityBackCorner.dy)
        ..close();
      canvas.drawPath(
        bottomInnerWall,
        Paint()
          ..color = bodyTopColor.withValues(alpha: 0.75)
          ..style = PaintingStyle.fill,
      );

      canvas.drawLine(
        cavityBottomLeft,
        cavityBackCorner,
        _strokePaint(0.78),
      );
      canvas.restore();
    }

    canvas.drawPath(frontPath, stroke);
  }

  /// Draws an extruded 3D cylinder (solid bar, hollow pipe, ring, disc, or rebar).
  void _drawCylinder(
    Canvas canvas, {
    required Offset center,
    required double outerR,
    required Offset depth,
    double? innerR,
    bool isRebar = false,
  }) {
    final backCenter = center + depth;
    final depthAngle = math.atan2(depth.dy, depth.dx);
    // Unit normal perpendicular to extrusion axis
    final normal = Offset(-math.sin(depthAngle), math.cos(depthAngle));
    final topTangent = normal * outerR;
    final backArcRect = Rect.fromCircle(center: backCenter, radius: outerR);
    final sweepStart = depthAngle - (math.pi / 2);

    // Barrel body path: top tangent -> back semicircle -> bottom tangent -> front edge
    final pTopFront = center - topTangent;
    final pTopBack = backCenter - topTangent;
    final pBotFront = center + topTangent;

    final barrelPath = Path()
      ..moveTo(pTopFront.dx, pTopFront.dy)
      ..lineTo(pTopBack.dx, pTopBack.dy)
      ..arcTo(backArcRect, sweepStart, math.pi, false)
      ..lineTo(pBotFront.dx, pBotFront.dy)
      ..close();

    canvas.drawPath(
      barrelPath,
      Paint()
        ..color = bodyTopColor
        ..style = PaintingStyle.fill,
    );

    // Subtle lower-half cylinder shadow band for genuine 3D roundness
    final midFront = center;
    final midBack = backCenter;
    final shadowPath = Path()
      ..moveTo(midFront.dx, midFront.dy)
      ..lineTo(midBack.dx, midBack.dy)
      ..arcTo(backArcRect, depthAngle, math.pi / 2, false)
      ..lineTo(pBotFront.dx, pBotFront.dy)
      ..close();
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = bodySideColor.withValues(alpha: 0.85)
        ..style = PaintingStyle.fill,
    );

    // Rebar ribbed grip marks along barrel body
    if (isRebar) {
      final ribPaint = _strokePaint(0.85);
      for (final t in <double>[0.28, 0.55, 0.82]) {
        final ribCenter = center + (depth * t);
        final a = ribCenter - (topTangent * 0.82);
        final b = ribCenter + (topTangent * 0.72) + (depth * 0.14);
        canvas.drawLine(a, b, ribPaint);
      }
    }

    // Crisp outer barrel stroke
    final stroke = _strokePaint();
    final barrelOutline = Path()
      ..moveTo(pTopFront.dx, pTopFront.dy)
      ..lineTo(pTopBack.dx, pTopBack.dy)
      ..arcTo(backArcRect, sweepStart, math.pi, false)
      ..lineTo(pBotFront.dx, pBotFront.dy);
    canvas.drawPath(barrelOutline, stroke);

    // Front cutting face
    final frontPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: outerR));
    if (innerR != null) {
      frontPath
        ..addOval(Rect.fromCircle(center: center, radius: innerR))
        ..fillType = PathFillType.evenOdd;

      // Hollow interior bore cavity shading
      final holeRect = Rect.fromCircle(center: center, radius: innerR);
      final holePath = Path()..addOval(holeRect);
      canvas.drawPath(
        holePath,
        Paint()
          ..color = cavityColor
          ..style = PaintingStyle.fill,
      );

      // Clip inner depth arc to make hollow bore look 3D deep inside pipe
      canvas.save();
      canvas.clipPath(holePath);
      final innerDepthCenter = center + (depth * 0.55);
      canvas.drawCircle(
        innerDepthCenter,
        innerR,
        Paint()
          ..color = bodySideColor.withValues(alpha: 0.65)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(innerDepthCenter, innerR, _strokePaint(0.75));
      canvas.restore();
    }

    canvas.drawPath(
      frontPath,
      Paint()
        ..color = faceFillColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(frontPath, stroke);
  }

  @override
  bool shouldRepaint(covariant _Shape3DPainter oldDelegate) {
    return oldDelegate.shapeType != shapeType ||
        oldDelegate.faceFillColor != faceFillColor ||
        oldDelegate.bodyTopColor != bodyTopColor ||
        oldDelegate.bodySideColor != bodySideColor ||
        oldDelegate.cavityColor != cavityColor ||
        oldDelegate.outlineColor != outlineColor ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.showHighlightBorder != showHighlightBorder;
  }
}
