import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'components.dart';
import 'fluid_clipper.dart';
import 'fluid_edge.dart';

class FluidCarousel extends StatefulWidget {
  final List<Widget> children;

  const FluidCarousel({super.key, required this.children});

  @override
  FluidCarouselState createState() => FluidCarouselState();
}

class FluidCarouselState extends State<FluidCarousel> with SingleTickerProviderStateMixin {
  int _index = 0;
  int? _dragIndex;
  Offset _dragOffset = Offset.zero;
  double _dragDirection = 0;
  bool _dragCompleted = false;

  late final FluidEdge _edge;
  late final Ticker _ticker;
  final GlobalKey _key = GlobalKey();

  static const double _swipeThreshold = 20.0;
  static const double _swipeCompletionRatio = 0.8;
  static const double _minSwipeWidth = 0.5;

  @override
  void initState() {
    super.initState();
    _edge = FluidEdge(count: 25);
    _ticker = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _tick(Duration duration) {
    _edge.tick(duration);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final int childrenLength = widget.children.length;

    return GestureDetector(
      key: _key,
      onPanDown: (details) => _handlePanDown(details, _getSize()),
      onPanUpdate: (details) => _handlePanUpdate(details, _getSize()),
      onPanEnd: (details) => _handlePanEnd(details, _getSize()),
      child: Stack(
        children: <Widget>[
          widget.children[_index % childrenLength],
          if (_dragIndex != null)
            ClipPath(
              clipBehavior: Clip.hardEdge,
              clipper: FluidClipper(_edge, margin: 10.0),
              child: widget.children[_dragIndex! % childrenLength],
            ),
          SunAndMoon(
            index: _dragIndex ?? _index,
            isDragComplete: _dragCompleted,
          ),
        ],
      ),
    );
  }

  Size _getSize() {
    final RenderBox? box = _key.currentContext?.findRenderObject() as RenderBox?;
    return box?.size ?? Size.zero;
  }

  void _handlePanDown(DragDownDetails details, Size size) {
    if (_dragIndex != null && _dragCompleted) {
      _index = _dragIndex!;
    }
    _dragIndex = null;
    _dragOffset = details.localPosition;
    _dragCompleted = false;
    _dragDirection = 0;

    _edge.farEdgeTension = 0.0;
    _edge.edgeTension = 0.01;
    _edge.reset();
  }

  void _handlePanUpdate(DragUpdateDetails details, Size size) {
    final double dx = details.localPosition.dx - _dragOffset.dx;

    if (!_isSwipeActive(dx)) {
      return;
    }
    if (_isSwipeComplete(dx, size.width)) {
      return;
    }

    if (_dragDirection == -1) {
      final double adjustedDx = size.width + dx;
      _edge.applyTouchOffset(Offset(adjustedDx, details.localPosition.dy), size);
    } else {
      _edge.applyTouchOffset(Offset(dx, details.localPosition.dy), size);
    }
  }

  bool _isSwipeActive(double dx) {
    // Check if a swipe is just starting
    if (_dragDirection == 0.0 && dx.abs() > _swipeThreshold) {
      _dragDirection = dx.sign;
      _edge.side = _dragDirection == 1.0 ? Side.left : Side.right;
      setState(() {
        _dragIndex = _index - _dragDirection.toInt();
      });
    }
    return _dragDirection != 0.0;
  }

  bool _isSwipeComplete(double dx, double width) {
    if (_dragDirection == 0.0) {
      return false; // Not started
    }
    if (_dragCompleted) {
      return true; // Already done
    }

    // Check if swipe is just completed
    double availableWidth = _dragOffset.dx;
    if (_dragDirection == 1) {
      availableWidth = width - availableWidth;
    }
    
    final double ratio = dx * _dragDirection / availableWidth;
    final double widthRatio = availableWidth / width;

    if (ratio > _swipeCompletionRatio && widthRatio > _minSwipeWidth) {
      _dragCompleted = true;
      _edge.farEdgeTension = 0.01;
      _edge.edgeTension = 0.0;
      _edge.applyTouchOffset();
    }
    return _dragCompleted;
  }

  void _handlePanEnd(DragEndDetails details, Size size) {
    _edge.applyTouchOffset();
  }
}