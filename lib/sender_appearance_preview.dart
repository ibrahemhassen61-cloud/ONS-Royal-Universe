import 'package:flutter/material.dart';
import 'sender_progress.dart';

/// Interactive local preview only. Gift totals and entitlement checks must
/// eventually be supplied by an authenticated server-side ledger.
class SenderAppearancePreview extends StatefulWidget {
  const SenderAppearancePreview({super.key});

  @override
  State<SenderAppearancePreview> createState() => _SenderAppearancePreviewState();
}

class _SenderAppearancePreviewState extends State<SenderAppearancePreview> {
  int selectedTier = 0;
  int selectedSublevel = 0;
  static const colors = <Color>[
    Color(0xFFC47A45), Color(0xFFB9CBDC), Color(0xFFFFC342),
    Color(0xFF53D9FF), Color(0xFFA967FF), Color(0xFFFF5B65),
    Color(0xFFFFC958),
  ];

  @override
  Widget build(BuildContext context) {
    final tier = SenderProgress.tiers[selectedTier];
    final color = colors[selectedTier];
    final level = selectedTier * 7 + selectedSublevel;
    final next = SenderProgress.nextThreshold(level);
    return Scaffold(
      appBar: AppBar(title: const Text('🐉 مستويات الإهداء • المظهر')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('معاينة تصميمية: كل فئة لها تنين وإطار وبطاقة ودخولية وظل كتابة. المظاهر المكتسبة دائمة.',
          textAlign: TextAlign.center),
        const SizedBox(height: 18),
        Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center,
          children: List.generate(SenderProgress.tiers.length, (i) =>
            ChoiceChip(
              label: Text(SenderProgress.tiers[i].name),
              selected: selectedTier == i,
              onSelected: (_) => setState(() { selectedTier = i; selectedSublevel = 0; }),
            ))),
        const SizedBox(height: 16),
        Wrap(spacing: 8, alignment: WrapAlignment.center,
          children: List.generate(7, (i) => ChoiceChip(
            label: Text(SenderProgress.roman[i]),
            selected: selectedSublevel == i,
            onSelected: (_) => setState(() => selectedSublevel = i),
          ))),
        const SizedBox(height: 24),
        Center(child: SizedBox(width: 210, height: 230, child: Stack(
          alignment: Alignment.center,
          children: [
            Container(width: 184, height: 184, decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [color.withValues(alpha: 0.35), const Color(0xFF150E22)]),
              border: Border.all(color: color, width: 5),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 25)],
            ), child: const Center(child: Icon(Icons.person, size: 82, color: Colors.white54))),
            Positioned(top: 0, right: 0, child: Text('🐉', style: TextStyle(fontSize: 62,
              shadows: [Shadow(color: color, blurRadius: 20)]))),
            Positioned(bottom: 0, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF201428), borderRadius: BorderRadius.circular(18),
                border: Border.all(color: color, width: 2)),
              child: Text(SenderProgress.roman[selectedSublevel],
                style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.bold)),
            )),
          ],
        ))),
        Center(child: Text(SenderProgress.titleFor(level),
          style: TextStyle(color: color, fontSize: 23, fontWeight: FontWeight.bold))),
        const SizedBox(height: 12),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
          Text('بطاقة ${tier.name}', style: TextStyle(color: color, fontSize: 18)),
          const SizedBox(height: 8),
          const Text('اسم العضو • ID • العائلة • العلاقة • المستوى'),
          const SizedBox(height: 10),
          Text('🐉 إطار + دخولية + بطاقة + ظل كتابة', style: TextStyle(color: color)),
          const SizedBox(height: 10),
          Text(next == null ? 'وصلت إلى أعلى مستوى' : 'الحد التجريبي للمستوى التالي: $next ماسة هدايا مرسلة',
            style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ]))),
        const SizedBox(height: 12),
        const Text('هذه معاينة Flutter أولية وليست الأصول الفنية النهائية أو نظام رصيد حقيقي.',
          textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12)),
      ]),
    );
  }
}
