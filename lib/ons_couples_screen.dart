import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _gold = Color(0xFFD5B36A);
const _purple = Color(0xFFAD65E5);

/// Couples feature preview: no real pairing or diamond transfers.
class OnsCouplesScreen extends StatefulWidget {
  const OnsCouplesScreen({super.key});
  @override
  State<OnsCouplesScreen> createState() => _OnsCouplesScreenState();
}

class _OnsCouplesScreenState extends State<OnsCouplesScreen> {
  int level = 1;
  bool loaded = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() { level = prefs.getInt('ons_couples_preview_level') ?? 1; loaded = true; });
  }

  Future<void> _change(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ons_couples_preview_level', value);
    if (mounted) setState(() => level = value);
  }

  Widget _partner(String label, IconData icon) => Column(children: [
    Container(
      width: 66, height: 66,
      decoration: BoxDecoration(
        shape: BoxShape.circle, color: const Color(0xFF2A183D),
        border: Border.all(color: level >= 12 ? _gold : _purple, width: 2)),
      child: Icon(icon, color: _gold, size: 30),
    ),
    const SizedBox(height: 6),
    Text(label, style: const TextStyle(fontSize: 12)),
  ]);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('💞 نظام الكابلز', style: TextStyle(color: _gold))),
    body: !loaded ? const Center(child: CircularProgressIndicator()) :
      ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF46245F), Color(0xFF160E23)]),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _purple)),
          child: Column(children: [
            const Text('رابط العاشقين', style: TextStyle(fontSize: 20, color: _gold,
              fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _partner('الطرف الأول', Icons.person),
              Column(children: [
                Icon(level >= 12 ? Icons.favorite : Icons.favorite_border,
                  color: level >= 5 ? Colors.pinkAccent : Colors.white54, size: 30),
                Text(level >= 12 ? 'رابط ملكي' : level >= 5 ? 'رابط مضيء' : 'رابط بسيط',
                  style: const TextStyle(fontSize: 11, color: _gold)),
              ]),
              _partner('الطرف الثاني', Icons.person_outline),
            ]),
            const SizedBox(height: 18),
            Text('مستوى الكابلز $level', style: const TextStyle(fontSize: 18, color: _gold)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: level / 12,
              backgroundColor: Colors.white12, color: _purple),
          ]),
        ),
        const SizedBox(height: 20),
        const Text('اختبر شكل التأثير حسب المستوى', style: TextStyle(fontSize: 16)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final n in [1, 5, 8, 12])
            ChoiceChip(label: Text('مستوى $n'), selected: level == n,
              onSelected: (_) => _change(n)),
        ]),
        const SizedBox(height: 16),
        const Card(child: ListTile(
          leading: Icon(Icons.favorite, color: Colors.pinkAccent),
          title: Text('تأثير الجلوس بجوار بعض'),
          subtitle: Text('عند جلوس طرفي الكابلز على مايكين متجاورين، يظهر رابط رومانسي بينهما حسب المستوى. الربط الفعلي يحتاج خادمًا.'),
        )),
        const Card(child: ListTile(
          leading: Icon(Icons.auto_awesome, color: _gold),
          title: Text('مميزات المستوى 12'),
          subtitle: Text('إيموجيات كابلز حصرية، إطار رومانسي وتأثير رابط متطور. فتح المميزات الحقيقي يحتاج تحققًا من العلاقة والمستوى.'),
        )),
        const Card(child: ListTile(
          leading: Icon(Icons.card_giftcard, color: _gold),
          title: Text('تقدم العلاقة بالهدايا'),
          subtitle: Text('النقاط الحقيقية تُحسب من الهدايا المؤهلة بين الطرفين بعد تفعيل المحفظة والخادم.'),
        )),
        const SizedBox(height: 8),
        const Text('هذه معاينة محلية فقط؛ لا تُنشئ علاقة حقيقية ولا تخصم ماسات.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.white60)),
      ]),
  );
}
