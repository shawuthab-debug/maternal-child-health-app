import 'package:flutter/material.dart';

class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth < 680 ? constraints.maxWidth * 0.9 : 620.0;
        final height =
            (constraints.maxHeight * 0.42).clamp(240.0, 360.0).toDouble();

        return ColoredBox(
          color: const Color(0xFFF4F9F6),
          child: Stack(
            children: [
              Positioned(
                left: (constraints.maxWidth - width) / 2,
                top: (constraints.maxHeight - height) / 2,
                width: width,
                height: height,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: const Color(0xFF00796B).withValues(alpha: 0.3),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF164C40).withValues(alpha: 0.16),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(27),
                      child: Image.asset(
                        'assets/images/newborn-family.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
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
