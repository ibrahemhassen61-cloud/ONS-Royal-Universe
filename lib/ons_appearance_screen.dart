import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'sender_progress.dart';

/// Local appearance selection prototype. Production ownership must be verified
/// against authenticated server-side sender, VIP and royal entitlements.
class OnsAppearanceScreen extends StatefulWidget {
  const OnsAppearanceScreen({super.key});
  @override
  State<OnsAppearanceScreen> createState() => _OnsAppearanceScreenState();
}

class _OnsAppearanceScreenState extends State<OnsAppearanceScreen> {
  static const sections = <(String, IconData)>[
    ('الإطارات', Icons.account_circle_outlined),
    ('الدخوليات', Icons.auto_awesome),
    ('زينة الكتابة', Icons.format_color_text),
    ('بطاقة المستخدم', Icons.badge_outlined),
    ('الخلفيات', Icons.wallpaper),
    ('تأثير المايك', Icons.mic_external_on_outlined),
  ];
  static const colors = <Color>[
    Color(0xFFC47A45), Color(0xFFB9CBDC), Color(0xFFFFC342),
    Color(0xFF53D9FF), Color(0xFFA967FF), Color(0xFFFF5B65),
    Color(0xFFFFC958),
  ];
  int section = 0;
  int previewTier = 0;
  int previewSublevel = 0;
  int selectedLevel = 0;
  bool loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final saved = prefs.getInt('ons_appearance_sender_level') ?? 0;
    setState(() {
      selectedLevel = saved.clamp(0, SenderProgress.thresholds.length - 1);
      previewTier = SenderProgress.tierFor(selectedLevel);
      previewSublevel = SenderProgress.sublevelFor(selectedLevel);
      loading = false;
    });
  }

  Future<void> _equip() async {
    final candidate = previewTier * 7 + previewSublevel;
    // This demo only owns the initial Bronze I. Never grant locked cosmetics
    // from a locally editable preview or fabricated payment history.
    if (candidate != 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('ده عرض تجريبي. فتح المستوى يحتاج هدايا موثقة من الخادم.')));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ons_appearance_sender_level', candidate);
    if (!mounted) return;
    setState(() => selectedLevel = candidate);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم اختيار المظهر البرونزي I على الجهاز')));
  }

  @override
  Widget build(BuildContext context) {
    final previewLevel = previewTier * 7 + previewSublevel;
    final color = colors[previewTier];
    return Scaffold(
      appBar: AppBar(title: const Text('✨ المظهر')),
      body: loading ? const Center(child: CircularProgressIndicator()) :
        ListView(padding: const EdgeInsets.all(16), children: [
          const Text('كل مظاهرك في مكان واحد: مستويات الإهداء الدائمة، VIP، النبيل والمتجر.',
            textAlign: TextAlign.center),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
            children: List.generate(sections.length, (i) => ChoiceChip(
              avatar: Icon(sections[i].$2, size: 18),
              label: Text(sections[i].$1),
              selected: section == i,
              onSelected: (_) => setState(() => section = i),
            ))),
          const SizedBox(height: 16),
          Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(children: [
            Text('معاينة: ${sections[section].$1}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center,
              children: List.generate(SenderProgress.tiers.length, (i) => ChoiceChip(
                label: Text(SenderProgress.tiers[i].name),
                selected: previewTier == i,
                onSelected: (_) => setState(() { previewTier = i; previewSublevel = 0; }),
              ))),
            const SizedBox(height: 10),
            Wrap(spacing: 6, alignment: WrapAlignment.center,
              children: List.generate(7, (i) => ChoiceChip(
                label: Text(SenderProgress.roman[i]),
                selected: previewSublevel == i,
                onSelected: (_) => setState(() => previewSublevel = i),
              ))),
            const SizedBox(height: 20),
            SizedBox(width: 220, height: 230, child: Stack(alignment: Alignment.center, children: [
              Container(width: 174, height: 174, decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 5),
                gradient: RadialGradient(colors: [color.withValues(alpha: 0.35), const Color(0xFF171020)]),
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.38), blurRadius: 26)],
              ), child: Icon(
                section == 4 ? Icons.castle_outlined : section == 5 ? Icons.mic : Icons.person,
                size: 75, color: Colors.white70)),
              Positioned(top: 0, right: 2, child: Text('🐉', style: TextStyle(
                fontSize: 64, shadows: [Shadow(color: color, blurRadius: 14)]))),
              Positioned(bottom: 0, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 7),
                decoration: BoxDecoration(color: const Color(0xFF201428),
                  borderRadius: BorderRadius.circular(16), border: Border.all(color: color, width: 2)),
                child: Text(SenderProgress.roman[previewSublevel],
                  style: TextStyle(color: color, fontSize: 23, fontWeight: FontWeight.bold)))),
            ])),
            Text(SenderProgress.titleFor(previewLevel),
              style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(border: Border.all(color: color),
                borderRadius: BorderRadius.circular(16)),
              child: Column(children: [
                Text('🐉  ضيف أُنس', style: TextStyle(color: color, fontSize: 18)),
                const Text('ID: تجريبي  •  المستوى: معاينة'),
                const SizedBox(height: 6),
                Text('بطاقة المستخدم • ${sections[section].$1}', style: TextStyle(color: color)),
              ])),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _equip,
              icon: Icon(previewLevel == selectedLevel ? Icons.check_circle : Icons.lock_outline),
              label: Text(previewLevel == selectedLevel ? 'المظهر المختار' :
                previewLevel == 0 ? 'استخدام المظهر المجاني' : 'مقفول • معاينة فقط'),
            ),
            const SizedBox(height: 8),
            const Text('مظاهر VIP والنبيل والمتجر ستظهر هنا عند ربط الاستحقاقات بالخادم.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12)),
          ]))),
        ]),
    );
  }
}
