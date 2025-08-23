import 'dart:math';
import 'package:flutter/material.dart';

enum Side { left, top, right, bottom }

class FluidEdge extends ChangeNotifier {
  final List<_FluidPoint> _points = [];
  Side _side;
  double _edgeTension = 0.01;
  double _farEdgeTension = 0.0;
  double _touchTension = 0.1;
  double _pointTension = 0.25;
  double _damping = 0.9;
  double _maxTouchDistance = 0.15;
  int _lastT = 0;

  FractionalOffset? _touchOffset;

  // Getters for external access
  Side get side => _side;
  set side(Side value) => _side = value;
  
  double get edgeTension => _edgeTension;
  set edgeTension(double value) => _edgeTension = value;
  
  double get farEdgeTension => _farEdgeTension;
  set farEdgeTension(double value) => _farEdgeTension = value;

  FluidEdge({int count = 10, Side side = Side.left}) : _side = side {
    for (int i = 0; i < count; i++) {
      _points.add(_FluidPoint(0.0, i / (count - 1)));
    }
  }

  void reset() {
    for (final point in _points) {
      point.x = 0.0;
      point.velX = 0.0;
      point.velY = 0.0;
    }
  }

  void applyTouchOffset([Offset? offset, Size size = Size.zero]) {
    if (offset == null) {
      _touchOffset = null;
      return;
    }
    
    final fraction = FractionalOffset.fromOffsetAndSize(offset, size);
    switch (_side) {
      case Side.left:
        _touchOffset = fraction;
        break;
      case Side.right:
        _touchOffset = FractionalOffset(1.0 - fraction.dx, 1.0 - fraction.dy);
        break;
      case Side.top:
        _touchOffset = FractionalOffset(fraction.dy, 1.0 - fraction.dx);
        break;
      case Side.bottom:
        _touchOffset = FractionalOffset(1.0 - fraction.dy, fraction.dx);
        break;
    }
  }

  Path buildPath(Size size, {double margin = 0.0}) {
    if (_points.isEmpty) {
      return Path();
    }

    final Matrix4 matrix = _getTransform(size, margin);
    final Path path = Path();
    final int pointsLength = _points.length;
    
    // Start point
    Offset point = _FluidPoint(-margin, 1.0).toOffset(matrix);
    path.moveTo(point.dx, point.dy);

    // Top edge
    point = _FluidPoint(-margin, 0.0).toOffset(matrix);
    path.lineTo(point.dx, point.dy);

    // First fluid point
    point = _points[0].toOffset(matrix);
    path.lineTo(point.dx, point.dy);

    // Connect to second point with midpoint
    Offset point1 = _points[1].toOffset(matrix);
    path.lineTo(
      point.dx + (point1.dx - point.dx) / 2,
      point.dy + (point1.dy - point.dy) / 2,
    );

    // Connect remaining points with quadratic curves
    for (int i = 2; i < pointsLength; i++) {
      point = point1;
      point1 = _points[i].toOffset(matrix);
      final double midX = point.dx + (point1.dx - point.dx) / 2;
      final double midY = point.dy + (point1.dy - point.dy) / 2;
      path.quadraticBezierTo(point.dx, point.dy, midX, midY);
    }

    // Close the path
    path.lineTo(point1.dx, point1.dy);
    path.close();

    return path;
  }

  void tick(Duration duration) {
    if (_points.isEmpty) {
      return;
    }
    
    final int pointsLength = _points.length;
    final double t = min(1.5, (duration.inMilliseconds - _lastT) / 1000 * 60);
    _lastT = duration.inMilliseconds;
    final double dampingT = pow(_damping, t) as double;

    // Update velocities
    for (int i = 0; i < pointsLength; i++) {
      final _FluidPoint point = _points[i];
      point.velX -= point.x * _edgeTension * t;
      point.velX += (1.0 - point.x) * _farEdgeTension * t;
      
      if (_touchOffset != null) {
        final double ratio = max(0.0, 1.0 - (point.y - _touchOffset!.dy).abs() / _maxTouchDistance);
        point.velX += (_touchOffset!.dx - point.x) * _touchTension * ratio * t;
      }
      
      if (i > 0) {
        _addPointTension(point, _points[i - 1].x, t);
      }
      if (i < pointsLength - 1) {
        _addPointTension(point, _points[i + 1].x, t);
      }
      
      point.velX *= dampingT;
    }

    // Update positions
    for (final point in _points) {
      point.x += point.velX * t;
    }
    
    notifyListeners();
  }

  Matrix4 _getTransform(Size size, double margin) {
    final bool isVertical = _side == Side.top || _side == Side.bottom;
    final double width = (isVertical ? size.height : size.width) + margin * 2;
    final double height = (isVertical ? size.width : size.height) + margin * 2;

    Matrix4 matrix = Matrix4.identity()
      ..translate(-margin, 0.0)
      ..scale(width, height);
      
    switch (_side) {
      case Side.top:
        matrix
          ..rotateZ(pi / 2)
          ..translate(0.0, -1.0);
        break;
      case Side.right:
        matrix
          ..rotateZ(pi)
          ..translate(-1.0, -1.0);
        break;
      case Side.bottom:
        matrix
          ..rotateZ(pi * 3 / 2)
          ..translate(-1.0, 0.0);
        break;
      case Side.left:
        // No transformation needed
        break;
    }

    return matrix;
  }

  void _addPointTension(_FluidPoint point0, double x, double t) {
    point0.velX += (x - point0.x) * _pointTension * t;
  }
}

class _FluidPoint {
  double x;
  double y;
  double velX = 0.0;
  double velY = 0.0;

  _FluidPoint([this.x = 0.0, this.y = 0.0]);

  Offset toOffset([Matrix4? transform]) {
    final Offset offset = Offset(x, y);
    if (transform == null) {
      return offset;
    }
    return MatrixUtils.transformPoint(transform, offset);
  }
}