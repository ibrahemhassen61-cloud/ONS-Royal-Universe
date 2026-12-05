import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'ons_animated_dragon_frame.dart';
import 'ons_visual_previews.dart';
import 'sender_progress.dart';

/// Visual-only entrance showcase. Live member entrance events must come from
/// an authenticated room service, not a local animation trigger.
class OnsRoyalEntranceScreen extends StatefulWidget {
  const OnsRoyalEntranceScreen({super.key});
  @override
  State<OnsRoyalEntranceScreen> createState() => _OnsRoyalEntranceScreenState();
}

class _OnsRoyalEntranceScreenState extends State<OnsRoyalEntranceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  int tier = 0;
  int sublevel = 0;
  static const accents = <Color>[
    Color(0xFFC47A45), Color(0xFFB9CBDC), Color(0xFFFFC342),
    Color(0xFF53D9FF), Color(0xFFA967FF), Color(0xFFFF5B65),
    Color(0xFFFFC958),
  ];

  @override
  void initState() {
    super.initState();
    controller = AnimationController(vsync: this,
      duration: const Duration(milliseconds: 3200))..forward();
  }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  void replay() => controller.forward(from: 0);

  @override
  Widget build(BuildContext context) {
    final accent = accents[tier];
    final level = tier * 7 + sublevel;
    return Scaffold(
      appBar: AppBar(title: const Text('🐉 الدخوليات الملكية')),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('معاينة مؤثرات الدخول — ليست دخول عضو حقيقي',
          textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const OnsVisualPreviews()),
          ),
          icon: const Icon(Icons.movie_filter_outlined),
          label: const Text('معاينة العربة وراكب التنين وقلعة التنين'),
        ),
        const SizedBox(height: 12),
        AnimatedBuilder(animation: controller, builder: (context, _) {
          final t = Curves.easeOutCubic.transform(controller.value);
          final sparkle = math.sin(controller.value * math.pi * 8).abs();
          return Container(
            height: 330,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: accent, width: 1.5),
              gradient: RadialGradient(colors: [
                accent.withValues(alpha: 0.18 + 0.14 * sparkle),
                const Color(0xFF120B20), const Color(0xFF070611)])),
            child: Stack(alignment: Alignment.center, children: [
              Positioned.fill(child: CustomPaint(painter: _EntranceRays(
                color: accent, progress: controller.value, count: 8 + tier * 2))),
              Opacity(opacity: t, child: Transform.translate(
                offset: Offset(0, (1 - t) * 90),
                child: Transform.scale(scale: 0.65 + 0.35 * t,
                  child: OnsAnimatedDragonFrame(
                    accent: accent, tier: tier, size: 156,
                    numeral: SenderProgress.roman[sublevel])))),
              Positioned(bottom: 14, child: Opacity(opacity: t,
                child: Column(children: [
                  Text(SenderProgress.titleFor(level),
                    style: TextStyle(color: accent, fontSize: 22,
                      fontWeight: FontWeight.bold)),
                  const Text('مرحبًا بك في مجلس أُنس',
                    style: TextStyle(color: Colors.white70)),
                ]))),
            ]),
          );
        }),
        const SizedBox(height: 14),
        FilledButton.icon(onPressed: replay,
          icon: const Icon(Icons.replay), label: const Text('إعادة الدخولية')),
        const SizedBox(height: 16),
        const Text('فئة الإهداء', style: TextStyle(fontWeight: FontWeight.bold)),
        Wrap(spacing: 6, runSpacing: 6, children:
          List.generate(SenderProgress.tiers.length, (i) =>
            ChoiceChip(label: Text(SenderProgress.tiers[i].name),
              selected: tier == i,
              onSelected: (_) { setState(() { tier = i; sublevel = 0; }); replay(); }))),
        const SizedBox(height: 10),
        const Text('المستوى الروماني', style: TextStyle(fontWeight: FontWeight.bold)),
        Wrap(spacing: 6, children: List.generate(7, (i) =>
          ChoiceChip(label: Text(SenderProgress.roman[i]),
            selected: sublevel == i,
            onSelected: (_) { setState(() => sublevel = i); replay(); }))),
        const SizedBox(height: 16),
        const Text('مهم: كل المستويات هنا للعرض فقط. لا يتم فتح مستويات أو إرسال أحداث دخول للغرف. ربط الدخوليات بأعضاء حقيقيين يحتاج هوية موثقة واستحقاقات من الخادم.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.white60)),
      ])),
    );
  }
}

class _EntranceRays extends CustomPainter {
  final Color color;
  final double progress;
  final int count;
  _EntranceRays({required this.color, required this.progress, required this.count});
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 18);
    final radius = math.max(size.width, size.height) * 0.7;
    final paint = Paint()..strokeWidth = 1.6..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2 + progress * 0.8;
      final inner = 75 + progress * 15;
      paint.color = color.withValues(alpha:
        (0.08 + 0.28 * math.sin(progress * math.pi).abs()).clamp(0.0, 1.0));
      canvas.drawLine(
        center + Offset(math.cos(angle) * inner, math.sin(angle) * inner),
        center + Offset(math.cos(angle) * radius, math.sin(angle) * radius),
        paint);
    }
  }
  @override
  bool shouldRepaint(covariant _EntranceRays old) =>
      old.progress != progress || old.color != color || old.count != count;
}
