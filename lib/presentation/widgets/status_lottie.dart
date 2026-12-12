import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class StatusLottie extends StatelessWidget {
  final String asset;
  final Color color;
  final double size;

  const StatusLottie({
    super.key,
    required this.asset,
    required this.color,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      repeat: false,
      animate: true,
      errorBuilder: (context, error, stackTrace) {
        return Icon(Icons.circle, color: color, size: size * 0.7);
      },
    );
  }
}
