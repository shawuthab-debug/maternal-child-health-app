import 'package:flutter/material.dart';

class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFFBF7EC),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(
            top: -45,
            right: -55,
            width: 290,
            height: 240,
            child: _BackgroundPhoto(
              asset: 'assets/images/care-team.png',
              opacity: 0.24,
              radius: 80,
            ),
          ),
          const Positioned(
            left: -55,
            bottom: -55,
            width: 320,
            height: 235,
            child: _BackgroundPhoto(
              asset: 'assets/images/newborn-family.png',
              opacity: 0.29,
              radius: 70,
            ),
          ),
          const Positioned(
            right: -25,
            bottom: 35,
            width: 220,
            height: 180,
            child: _BackgroundPhoto(
              asset: 'assets/images/newborn-baby.png',
              opacity: 0.34,
              radius: 60,
            ),
          ),
          const Positioned(
            left: -65,
            top: 155,
            width: 225,
            height: 185,
            child: _BackgroundPhoto(
              asset: 'assets/images/maternity-care.png',
              opacity: 0.25,
              radius: 60,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _BackgroundPhoto extends StatelessWidget {
  final String asset;
  final double opacity;
  final double radius;

  const _BackgroundPhoto({
    required this.asset,
    required this.opacity,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Image.asset(asset, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
