import 'package:flutter/material.dart';
import 'ons_vip_ids_screen.dart';

/// Catalogue preview only. Prices and ownership require a verified backend.
class OnsStoreScreen extends StatefulWidget {
  const OnsStoreScreen({super.key});
  @override
  State<OnsStoreScreen> createState() => _OnsStoreScreenState();
}
class _OnsStoreScreenState extends State<OnsStoreScreen> {
  static const gold = Color(0xFFD5B36A);
  static const categories = <(String, IconData)>[
    ('الدخوليات', Icons.rocket_launch_outlined),
    ('الإطارات', Icons.account_circle_outlined),
    ('المركبات', Icons.directions_car_outlined),
    ('زينة الكتابة', Icons.auto_awesome_outlined),
    ('البطاقات', Icons.badge_outlined),
    ('الخلفيات', Icons.wallpaper_outlined),
    ('تأثير المايك', Icons.mic_outlined),
    ('الهدايا', Icons.card_giftcard_outlined),
  ];
  int category = 0;
  int page = 0;
  @override
  Widget build(BuildContext context) {
    final title = categories[category].$1;
    final available = MediaQuery.sizeOf(context).height;
    return Scaffold(
      appBar: AppBar(title: const Text('🛍️ متجر أُنس')),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(children: [
          const Text('معرض المتجر • الشراء بالماسات غير مفعّل حاليًا',
            style: TextStyle(color: Colors.white60, fontSize: 11)),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const OnsVipIdsScreen(),
            )),
            icon: const Icon(Icons.diamond_outlined, color: gold),
            label: const Text('أرقام VIP المميزة'),
          ),
          const SizedBox(height: 8),
          SizedBox(height: 92, child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, mainAxisSpacing: 4, crossAxisSpacing: 4,
              childAspectRatio: 1.7),
            itemBuilder: (_, i) => InkWell(
              onTap: () => setState(() { category = i; page = 0; }),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: category == i ? const Color(0xFF56318A) : const Color(0xFF241832),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: category == i ? gold : Colors.white12)),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(categories[i].$2, size: 18, color: gold),
                  Text(categories[i].$1, maxLines: 1, style: const TextStyle(fontSize: 10)),
                ]),
              ),
            ),
          )),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 17, color: gold, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Expanded(child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8,
              childAspectRatio: available < 750 ? 1.55 : 1.22),
            itemBuilder: (_, i) {
              final number = page * 4 + i + 1;
              return Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF261638),
                  border: Border.all(color: gold.withValues(alpha: 0.35)),
                  borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.all(8),
                child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  Icon(categories[category].$2, size: 38, color: gold),
                  Text('$title $number', style: const TextStyle(fontSize: 12), textAlign: TextAlign.center),
                  const Text('معاينة فقط', style: TextStyle(fontSize: 10, color: Colors.white60)),
                  SizedBox(height: 26, child: OutlinedButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('الشراء يحتاج محفظة وماسات موثقة من الخادم'))),
                    child: const Text('تفاصيل', style: TextStyle(fontSize: 11)))),
                ]),
              );
            },
          )),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(onPressed: page == 0 ? null : () => setState(() => page--),
              icon: const Icon(Icons.chevron_right)),
            Text('صفحة ${page + 1}', style: const TextStyle(color: gold)),
            IconButton(onPressed: () => setState(() => page++),
              icon: const Icon(Icons.chevron_left)),
          ]),
        ]),
      ),
    );
  }
}
