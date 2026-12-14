import 'package:flutter/material.dart';

class MchLogo extends StatelessWidget {
  final double size;

  const MchLogo({super.key, this.size = 76});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Maternal and Child Health',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFC2185B), Color(0xFF1976D2)],
          ),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC2185B).withValues(alpha: 0.18),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          'MCH',
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.29,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
