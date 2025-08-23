import 'dart:math';
import 'package:flutter/widgets.dart';

class SunAndMoon extends StatefulWidget {
  final bool? isDragComplete;
  final List<String> assetPaths;
  final int index;

  const SunAndMoon({
    super.key,
    this.isDragComplete = false,
    this.assetPaths = const [
      'images/Sun-Yellow.png',    // Keep existing name
      'images/Sun-Red.png',       // Keep existing name
      'images/Moon-Crescent.png', // Keep the moon
    ],
    required this.index,
  });

  @override
  State<SunAndMoon> createState() => _SunAndMoonState();
}

class _SunAndMoonState extends State<SunAndMoon> with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _rotationAnimation;
  
  static const int _rotationRadius = 300;
  static const double _assetSize = 70.0;
  static const Duration _animationDuration = Duration(milliseconds: 350);
  static const Duration _opacityDuration = Duration(milliseconds: 300);
  
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController.unbounded(vsync: this);
    _rotationAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDragComplete = widget.isDragComplete ?? false;
    
    if (isDragComplete && widget.index != _currentIndex) {
      _currentIndex = widget.index;
      final double nextAnimState = widget.index / 3.0;
      _animationController.animateTo(
        nextAnimState,
        duration: _animationDuration,
        curve: Curves.easeOut,
      );
    }
    
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          _buildAssetWithDefaultAngle(0, 240),
          _buildAssetWithDefaultAngle(1, 30),
          _buildAssetWithDefaultAngle(2, 180),
        ],
      ),
    );
  }

  Widget _buildAssetWithDefaultAngle(int index, double degreeAngle) {
    final double radianAngle = degreeAngle / 180 * pi;
    final bool isCurrentIndex = index == _currentIndex % 3;
    
    return AnimatedOpacity(
      opacity: isCurrentIndex ? 1.0 : 0.0,
      duration: _opacityDuration,
      child: RotationTransition(
        turns: _rotationAnimation,
        child: Transform.translate(
          offset: Offset(
            _rotationRadius * cos(radianAngle),
            _rotationRadius * sin(radianAngle),
          ),
          child: Image.asset(
            widget.assetPaths[index],
            width: _assetSize,
            height: _assetSize,
          ),
        ),
      ),
    );
  }
}
