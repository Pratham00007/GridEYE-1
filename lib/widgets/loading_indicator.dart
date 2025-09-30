import 'package:flutter/material.dart';
// Import required for math functions
import 'dart:math' as math;

class LoadingIndicator extends StatefulWidget {
  final Color? color;
  final double size;
  final String? message;

  const LoadingIndicator({
    super.key,
    this.color,
    this.size = 40,
    this.message,
  });

  @override
  State<LoadingIndicator> createState() => _LoadingIndicatorState();
}

class _LoadingIndicatorState extends State<LoadingIndicator>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Animated loading dots
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return CustomPaint(
                painter: LoadingDotsPainter(
                  progress: _animation.value,
                  color: widget.color ?? Colors.blue,
                ),
              );
            },
          ),
        ),
        
        // Loading message
        if (widget.message != null) ...[
          const SizedBox(height: 16),
          Text(
            widget.message!,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class LoadingDotsPainter extends CustomPainter {
  final double progress;
  final Color color;

  LoadingDotsPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final double centerX = size.width / 2;
    final double centerY = size.height / 2;
    final double maxRadius = size.width / 8;
    
    // Draw three animated dots
    for (int i = 0; i < 3; i++) {
      final double angle = (i * 120) * (3.14159 / 180); // 120 degrees apart
      final double animatedProgress = (progress + (i * 0.3)) % 1.0;
      
      // Calculate position
      final double radius = 12 + (8 * animatedProgress);
      final double x = centerX + radius * cos(angle);
      final double y = centerY + radius * sin(angle);
      
      // Calculate dot size and opacity
      final double dotRadius = maxRadius * (0.3 + 0.7 * animatedProgress);
      final double opacity = 0.3 + 0.7 * (1 - animatedProgress);
      
      paint.color = color.withOpacity(opacity);
      
      canvas.drawCircle(Offset(x, y), dotRadius, paint);
    }
  }

  double cos(double angle) => math.cos(angle);
  double sin(double angle) => math.sin(angle);

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Simple pulsing indicator
class PulsingLoadingIndicator extends StatefulWidget {
  final Color? color;
  final double size;

  const PulsingLoadingIndicator({
    super.key,
    this.color,
    this.size = 40,
  });

  @override
  State<PulsingLoadingIndicator> createState() => _PulsingLoadingIndicatorState();
}

class _PulsingLoadingIndicatorState extends State<PulsingLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.color ?? Colors.blue,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (widget.color ?? Colors.blue).withOpacity(0.3),
                  spreadRadius: 4,
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.mic,
              color: Colors.white,
              size: 20,
            ),
          ),
        );
      },
    );
  }
}

