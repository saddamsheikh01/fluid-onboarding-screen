import 'package:flutter/material.dart';
import 'dart:math';

class FluidCard extends StatefulWidget {
  final String color;
  final Color altColor;
  final String title;
  final String subtitle;

  const FluidCard({
    super.key,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.altColor,
  });

  @override
  State<FluidCard> createState() => _FluidCardState();
}

class _FluidCardState extends State<FluidCard> with TickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _scaleXAnimation;
  late final Animation<double> _scaleYAnimation;
  late final Animation<double> _offsetYAnimation;

  static const double _baseScale = 1.2;
  static const double _scaleVariation = 0.05;
  static const double _offsetVariation = 20.0;
  static const double _animationDuration = 2000.0; // 2 seconds for full cycle

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: _animationDuration.toInt()),
      vsync: this,
    )..repeat();

    _scaleXAnimation = Tween<double>(
      begin: _baseScale - _scaleVariation,
      end: _baseScale + _scaleVariation,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _scaleYAnimation = Tween<double>(
      begin: _baseScale - _scaleVariation,
      end: _baseScale + _scaleVariation,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _offsetYAnimation = Tween<double>(
      begin: 0.0,
      end: _offsetVariation * 2,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: <Widget>[
            _buildAnimatedBackground(constraints),
            _buildContent(constraints),
          ],
        );
      },
    );
  }

  Widget _buildAnimatedBackground(BoxConstraints constraints) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final scaleX = _scaleXAnimation.value;
        final scaleY = _scaleYAnimation.value;
        final offsetY = _offsetYAnimation.value;

        return Transform.translate(
          offset: Offset(
            -(scaleX - 1) / 2 * constraints.maxWidth,
            -(scaleY - 1) / 2 * constraints.maxHeight + offsetY,
          ),
          child: Transform.scale(
            scaleX: scaleX,
            scaleY: scaleY,
            child: Image.asset(
              'images/Bg-${widget.color}.png',
              fit: BoxFit.cover,
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(BoxConstraints constraints) {
    return Container(
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.only(top: 75.0, bottom: 25.0),
        child: Column(
          children: <Widget>[
            // Top Image
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Image.asset(
                  'images/Illustration-${widget.color}.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),

            // Slider circles
            SizedBox(
              height: 14,
              child: Image.asset('images/Slider-${widget.color}.png'),
            ),

            // Bottom content
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: _buildBottomContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: <Widget>[
        Text(
          widget.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            height: 1.2,
            fontSize: 30.0,
            fontFamily: 'MarcellusSC',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          widget.subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14.0,
            fontWeight: FontWeight.w300,
            fontFamily: 'Lexend',
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}
