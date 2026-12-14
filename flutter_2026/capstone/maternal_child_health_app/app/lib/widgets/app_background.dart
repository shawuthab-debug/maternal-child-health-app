import 'package:flutter/material.dart';

class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final photoWidth = (width * 0.39).clamp(170.0, 430.0).toDouble();
        final photoHeight = (height * 0.32).clamp(150.0, 290.0).toDouble();

        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFFFFF0F6),
                Color(0xFFFFF8FC),
                Color(0xFFF0F6FF),
              ],
              stops: [0, 0.52, 1],
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -photoWidth * 0.12,
                top: height * 0.08,
                width: photoWidth,
                height: photoHeight,
                child: const _BackgroundPhoto(
                  asset: 'assets/images/maternity-care.png',
                  accentColor: Color(0xFFC2185B),
                ),
              ),
              Positioned(
                right: -photoWidth * 0.1,
                top: height * 0.06,
                width: photoWidth,
                height: photoHeight,
                child: const _BackgroundPhoto(
                  asset: 'assets/images/care-team.png',
                  accentColor: Color(0xFF1976D2),
                ),
              ),
              Positioned(
                left: -photoWidth * 0.08,
                bottom: height * 0.04,
                width: photoWidth,
                height: photoHeight,
                child: const _BackgroundPhoto(
                  asset: 'assets/images/newborn-family.png',
                  accentColor: Color(0xFFC2185B),
                ),
              ),
              Positioned(
                right: -photoWidth * 0.1,
                bottom: height * 0.06,
                width: photoWidth,
                height: photoHeight,
                child: const _BackgroundPhoto(
                  asset: 'assets/images/newborn-baby.png',
                  accentColor: Color(0xFF1976D2),
                ),
              ),
              child,
            ],
          ),
        );
      },
    );
  }
}

class _BackgroundPhoto extends StatelessWidget {
  final String asset;
  final Color accentColor;

  const _BackgroundPhoto({
    required this.asset,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.48,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.35),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.13),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: Image.asset(asset, fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}
