import 'package:flutter/material.dart';

enum BrushType { pan, pen, pencil, marker, curve, eraser, eyedropper, tweak, fill, airbrush }

class Stroke {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;
  final BrushType brushType;
  final double opacity;

  Stroke({
    required this.points,
    required this.color,
    required this.strokeWidth,
    required this.brushType,
    this.opacity = 1.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'points': points.map((p) => {'dx': p.dx, 'dy': p.dy}).toList(),
      'color': color.toARGB32(),
      'strokeWidth': strokeWidth,
      'brushType': brushType.name,
      'opacity': opacity,
    };
  }

  factory Stroke.fromJson(Map<String, dynamic> json) {
    return Stroke(
      points: (json['points'] as List).map((p) => Offset((p['dx'] as num).toDouble(), (p['dy'] as num).toDouble())).toList(),
      color: Color(json['color'] as int),
      strokeWidth: (json['strokeWidth'] as num).toDouble(),
      brushType: BrushType.values.firstWhere((e) => e.name == json['brushType'], orElse: () => BrushType.pen),
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
    );
  }
}
