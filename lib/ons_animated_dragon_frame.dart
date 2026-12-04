import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Lightweight animated royal dragon frame. Placeholder art: replace emoji
/// dragon with licensed/original sprite assets before production release.
class OnsAnimatedDragonFrame extends StatefulWidget {
  final Color accent;
  final String numeral;
  final double size;
  final Widget? portrait;
  const OnsAnimatedDragonFrame({
    super.key, required this.accent, required this.numeral,
    this.size = 180, this.portrait,
  });

  @override
  State<OnsAnimatedDragonFrame> createState() => _OnsAnimatedDragonFrameState();
}

class _OnsAnimatedDragonFrameState extends State<OnsAnimatedDragonFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController pulse;
  @override
  void initState() {
    super.initState();
    pulse = AnimationController(vsync: this,
      duration: const Duration(milliseconds: 2800))..repeat();
  }
  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: pulse,
    builder: (context, child) {
      final wave = (math.sin(pulse.value * math.pi * 2) + 1) / 2;
      final s = widget.size;
      return SizedBox(
        width: s + 34, height: s + 45,
        child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
          Transform.rotate(
            angle: pulse.value * math.pi * 2,
            child: Container(width: s + 7, height: s + 7,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: SweepGradient(colors: [
                  widget.accent.withValues(alpha: 0.25),
                  widget.accent, const Color(0xFFFFE8A0),
                  widget.accent.withValues(alpha: 0.25),
                ]))),
          ),
          Container(width: s - 2, height: s - 2,
            decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: const RadialGradient(colors: [
                Color(0xFF3D265A), Color(0xFF120D1D)]),
              border: Border.all(color: widget.accent, width: 3),
              boxShadow: [BoxShadow(color: widget.accent.withValues(
                alpha: 0.2 + 0.25 * wave), blurRadius: 15 + 16 * wave)]),
            child: ClipOval(child: widget.portrait ??
              Icon(Icons.person, size: s * 0.48, color: Colors.white60))),
          Positioned(top: -5, left: 0,
            child: Transform.rotate(angle: -0.12 + wave * 0.1,
              child: Text('🐉', style: TextStyle(fontSize: s * 0.36,
                shadows: [Shadow(color: widget.accent, blurRadius: 12)])))),
          Positioned(top: -12, right: 18,
            child: Icon(Icons.auto_awesome, color: widget.accent,
              size: 16 + wave * 9)),
          Positioned(bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 5),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  const Color(0xFF24142D), widget.accent.withValues(alpha: 0.5),
                  const Color(0xFF24142D)]),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: widget.accent, width: 2),
                boxShadow: [BoxShadow(color: widget.accent.withValues(
                  alpha: 0.25 + 0.2 * wave), blurRadius: 9)]),
              child: Text(widget.numeral, style: TextStyle(
                color: Colors.white, fontSize: s * 0.15,
                fontWeight: FontWeight.w900))),
        ]),
      );
    },
  );
}
