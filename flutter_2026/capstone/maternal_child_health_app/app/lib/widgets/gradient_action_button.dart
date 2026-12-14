import 'package:flutter/material.dart';

class GradientActionButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final List<Color> colors;

  const GradientActionButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.colors = const [Color(0xFFC2185B), Color(0xFF1976D2)],
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(12);
    final labelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        );

    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: Opacity(
        opacity: onPressed == null ? 0.62 : 1,
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: colors,
              ),
              borderRadius: borderRadius,
            ),
            child: InkWell(
              onTap: onPressed,
              borderRadius: borderRadius,
              child: SizedBox(
                height: 52,
                child: Center(
                  child: IconTheme(
                    data: const IconThemeData(color: Colors.white),
                    child: DefaultTextStyle(
                      style: labelStyle ?? const TextStyle(color: Colors.white),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
