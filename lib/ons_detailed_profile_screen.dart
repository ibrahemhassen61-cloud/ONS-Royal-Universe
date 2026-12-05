import 'package:flutter/material.dart';
import 'ons_appearance_screen.dart';
import 'ons_account_id.dart';
import 'sender_appearance_preview.dart';

/// Detailed profile UI prototype; no fabricated social or purchase data.
class OnsDetailedProfileScreen extends StatefulWidget {
  const OnsDetailedProfileScreen({this.idRequest, super.key});
  final Future<OnsAccountId>? idRequest;
  @override
  State<OnsDetailedProfileScreen> createState() => _OnsDetailedProfileScreenState();
}
class _OnsDetailedProfileScreenState extends State<OnsDetailedProfileScreen> {
  static const gold = Color(0xFFD5B36A);
  static const purple = Color(0xFF9D63EE);
  static const tabs = ['منشورات', 'الملف الشخصي', 'الشرف', 'العلاقة'];
  int selected = 1;
  int albumPage = 0;
  int selectedHonor = 0;
  Widget _profileChip(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(color: const Color(0xBB23112F),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: gold.withValues(alpha: .5))),
    child: Text(text, style: const TextStyle(fontSize: 10, color: gold)));
  Widget tile(String title, IconData icon, {VoidCallback? onTap, String? subtitle}) =>
    InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14),
      child: Container(padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFF261934),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: gold.withValues(alpha: .22))),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: gold, size: 29),
          const SizedBox(height: 7),
          Text(title, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          if (subtitle != null) Text(subtitle, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: Colors.white54)),
        ])));
  Widget empty(String text, IconData icon) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, color: purple, size: 56),
      const SizedBox(height: 12),
      Text(text, textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white70)),
    ]));
  Widget content() {
    switch (selected) {
      case 0:
        return Column(children: [
          SizedBox(width: double.infinity, child: FilledButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('النشر يحتاج تسجيل حساب وخادمًا'))),
            icon: const Icon(Icons.add), label: const Text('انشر منشور'))),
          Expanded(child: empty('لا توجد منشورات حقيقية بعد', Icons.collections_outlined)),
        ]);
      case 1:
        return Column(children: [
          Expanded(child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 9,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, mainAxisSpacing: 4, crossAxisSpacing: 4),
            itemBuilder: (_, i) => Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  const Color(0xFF3D205A).withValues(alpha: i.isEven ? 1 : .65),
                  const Color(0xFF120E20)]),
                borderRadius: BorderRadius.circular(8)),
              child: Icon(i == 4 ? Icons.add_a_photo_outlined : Icons.image_outlined,
                color: gold.withValues(alpha: .55), size: 27)),
          )),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(onPressed: albumPage == 0 ? null : () => setState(() => albumPage--),
              icon: const Icon(Icons.chevron_right)),
            Text('ألبوم الصور • ${albumPage + 1}', style: const TextStyle(color: gold, fontSize: 12)),
            IconButton(onPressed: () => setState(() => albumPage++),
              icon: const Icon(Icons.chevron_left)),
          ]),
          const Text('عني: أضف نبذتك بعد تفعيل الملف الشخصي',
            style: TextStyle(fontSize: 11, color: Colors.white60)),
        ]);
      case 2:
        return Column(children: [
          const Text('✦ قاعة الشرف الملكية ✦', style: TextStyle(color: gold, fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(height: 100, width: double.infinity, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF45215F), Color(0xFF181024)]), borderRadius: BorderRadius.circular(18), border: Border.all(color: gold)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: const [Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.directions_car_filled_outlined, color: gold, size: 30), Text('مركباتي', style: TextStyle(fontSize: 12))]), Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.emoji_events_outlined, color: gold, size: 30), Text('إنجازاتي', style: TextStyle(fontSize: 12))]), Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.card_giftcard_outlined, color: gold, size: 30), Text('جدار الهدايا', style: TextStyle(fontSize: 12))])])),
          const SizedBox(height: 8),
          Expanded(child: GridView.count(
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3, crossAxisSpacing: 7, mainAxisSpacing: 7,
            childAspectRatio: 1.12, children: [
              tile('مستوى الشرف', Icons.military_tech_outlined,
                onTap: () => Navigator.push(context, MaterialPageRoute<void>(
                  builder: (_) => const SenderAppearancePreview()))),
              tile('VIP', Icons.diamond_outlined, subtitle: 'غير مفعّل'),
              tile('النبيل', Icons.workspace_premium_outlined, subtitle: 'العضوية'),
              tile('مظاهري', Icons.auto_awesome_outlined,
                onTap: () => Navigator.push(context, MaterialPageRoute<void>(
                  builder: (_) => const OnsAppearanceScreen()))),
              tile('شارات الإنجاز', Icons.emoji_events_outlined, subtitle: 'لا توجد بيانات'),
              tile('جدار الهدايا', Icons.card_giftcard_outlined, subtitle: 'لا توجد بيانات'),
            ])),
        ]);
      default:
        return Column(children: [
          Expanded(child: GridView.count(
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2, crossAxisSpacing: 9, mainAxisSpacing: 9,
            childAspectRatio: 1.2, children: [
              tile('الكابلز', Icons.favorite_border, subtitle: 'لا توجد علاقة مسجلة'),
              tile('الأصدقاء المقربون', Icons.people_outline, subtitle: 'لا توجد بيانات'),
            ])),
        ]);
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('👑 الملف الملكي')),
    body: SafeArea(child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(children: [
        Container(height: 190, width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6C2C98), Color(0xFF24143E), Color(0xFF0D0A1A)]),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: gold.withValues(alpha: .7))),
          child: Stack(children: [
            const Positioned(top: 8, right: 16,
              child: Icon(Icons.auto_awesome, color: Color(0x80F7D289), size: 35)),
            const Positioned(top: 18, left: 22,
              child: Icon(Icons.castle_outlined, color: Color(0x70D5B36A), size: 67)),
            Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(shape: BoxShape.circle,
                  gradient: const SweepGradient(colors: [gold, purple, gold, purple, gold]),
                  boxShadow: [BoxShadow(color: purple.withValues(alpha: .6),
                    blurRadius: 20)]),
                child: const CircleAvatar(radius: 36,
                  backgroundColor: Color(0xFF291B40),
                  child: Text('🐉', style: TextStyle(fontSize: 40)))),
              const SizedBox(height: 7),
              const Text('👑 ضيف أُنس', style: TextStyle(
                fontSize: 19, color: gold, fontWeight: FontWeight.bold)),
              const SizedBox(height: 3),
              OnsAccountIdLabel(request: widget.idRequest),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _profileChip('🐉 رتبة تجريبية'),
                const SizedBox(width: 7),
                _profileChip('💎 VIP غير مفعّل'),
                const SizedBox(width: 7),
                _profileChip('🏆 شرف'),
              ]),
            ])),
          ])),
        const SizedBox(height: 9),
        Row(children: List.generate(tabs.length, (i) =>
          Expanded(child: InkWell(onTap: () => setState(() => selected = i),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: selected == i ? const Color(0xFF47256D) : const Color(0xFF21182F),
                border: Border(bottom: BorderSide(
                  color: selected == i ? gold : Colors.transparent, width: 2))),
              child: Text(tabs[i], textAlign: TextAlign.center,
                maxLines: 1, style: TextStyle(
                  fontSize: 10, color: selected == i ? gold : Colors.white70))))))),
        const SizedBox(height: 9),
        Expanded(child: content()),
      ]),
    )),
  );
}
