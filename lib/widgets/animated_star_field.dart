import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedStarField extends StatefulWidget {
  const AnimatedStarField({super.key});

  @override
  State<AnimatedStarField> createState() => _AnimatedStarFieldState();
}

class _AnimatedStarFieldState extends State<AnimatedStarField>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_MenuStar> _stars = [];
  final Random _random = Random();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 60),
      vsync: this,
    )..repeat();
    _controller.addListener(() {
      if (mounted) {
        setState(() {
          for (final star in _stars) {
            star.update();
          }
        });
      }
    });
  }

  void _initStars(Size size) {
    if (_initialized) return;
    _initialized = true;
    for (int i = 0; i < 100; i++) {
      _stars.add(_MenuStar(
        x: _random.nextDouble() * size.width,
        y: _random.nextDouble() * size.height,
        speed: _random.nextDouble() * 0.8 + 0.2,
        size: _random.nextDouble() * 2.5 + 0.5,
        brightness: _random.nextDouble() * 0.8 + 0.2,
        screenHeight: size.height,
        screenWidth: size.width,
        random: _random,
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _initStars(Size(constraints.maxWidth, constraints.maxHeight));
        return CustomPaint(
          painter: _StarFieldPainter(stars: _stars),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _MenuStar {
  double x;
  double y;
  double speed;
  double size;
  double brightness;
  double screenHeight;
  double screenWidth;
  Random random;
  double twinkleOffset;

  _MenuStar({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.brightness,
    required this.screenHeight,
    required this.screenWidth,
    required this.random,
  }) : twinkleOffset = random.nextDouble() * 100;

  void update() {
    y += speed;
    if (y > screenHeight + 10) {
      y = -10;
      x = random.nextDouble() * screenWidth;
    }
  }
}

class _StarFieldPainter extends CustomPainter {
  final List<_MenuStar> stars;

  _StarFieldPainter({required this.stars});

  @override
  void paint(Canvas canvas, Size size) {
    // Gradient background
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF000010), Color(0xFF000528), Color(0xFF050018)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    for (final star in stars) {
      final paint = Paint()
        ..color = Colors.white.withOpacity(star.brightness)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(star.x, star.y), star.size, paint);
    }
  }

  @override
  bool shouldRepaint(_StarFieldPainter oldDelegate) => true;
}
