import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(home: HeartAnimationScreen()));
}

class HeartAnimationScreen extends StatelessWidget {
  const HeartAnimationScreen({super.key});

  // ハートを表示する関数
  void _showHeart(BuildContext context) {
    final overlayState = Overlay.of(context);
    final random = Random();
    final startX = random.nextDouble() * MediaQuery.of(context).size.width;
    final startY = random.nextDouble() * MediaQuery.of(context).size.height;

    late OverlayEntry overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) {
        return _FloatingHeart(
          startX: startX,
          startY: startY,
          onFinished: () {
            overlayEntry.remove();
          },
        );
      },
    );

    overlayState.insert(overlayEntry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9CAC7),
      body: Center(
        child: Text("画面をタップしてハートを飛ばそう！", style: TextStyle(color: Colors.white)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pinkAccent,
        onPressed: () => _showHeart(context),
        child: const Icon(Icons.favorite, color: Colors.white),
      ),
    );
  }
}

class _FloatingHeart extends StatefulWidget {
  final double startX;
  final double startY;
  final VoidCallback onFinished;

  const _FloatingHeart({
    required this.startX,
    required this.startY,
    required this.onFinished,
  });

  @override
  State<_FloatingHeart> createState() => _FloatingHeartState();
}

class _FloatingHeartState extends State<_FloatingHeart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _movement;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // 透明度の変化
    _opacity = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_controller);

    // 上に昇る動き
    _movement = Tween<double>(
      begin: 0,
      end: -200,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward().then((_) => widget.onFinished());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          left: widget.startX,
          top: widget.startY + _movement.value,
          child: Opacity(
            opacity: _opacity.value,
            child: const Icon(
              Icons.favorite,
              color: Colors.pinkAccent,
              size: 40,
            ),
          ),
        );
      },
    );
  }
}
