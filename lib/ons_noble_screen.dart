import 'package:flutter/material.dart';
import 'ons_noble_policy.dart';
import 'ons_noble_ids_screen.dart';

class OnsNobleScreen extends StatefulWidget {
  const OnsNobleScreen({super.key});
  @override
  State<OnsNobleScreen> createState() => _OnsNobleScreenState();
}
class _OnsNobleScreenState extends State<OnsNobleScreen> {
  int selected = 0;
  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD5B36A);
    final unlocked = OnsNoblePolicy.unlockedFeatures(selected);
    return Scaffold(
      appBar: AppBar(title: const Text('👑 النبيل • مملكة التنانين')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('نظام النبيل مستقل عن VIP والإهداء. التنانين مرتبطة برتب النبيل.',
          textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const OnsNobleIdsScreen(),
          )),
          icon: const Icon(Icons.numbers, color: gold),
          label: const Text('أرقام النبيل المميزة'),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 6, runSpacing: 8, alignment: WrapAlignment.center,
          children: List.generate(OnsNoblePolicy.ranks.length, (i) =>
            ChoiceChip(label: Text(OnsNoblePolicy.ranks[i]),
              selected: selected == i,
              onSelected: (_) => setState(() => selected = i)))),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(20),
          child: Column(children: [
            const Text('🐉', style: TextStyle(fontSize: 66)),
            Text(OnsNoblePolicy.ranks[selected],
              style: const TextStyle(fontSize: 25, color: gold,
                fontWeight: FontWeight.bold)),
            Text('${unlocked.length} من 18 ميزة',
              style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            const Text('معاينة فقط • لا يوجد اشتراك أو صلاحيات مفعّلة',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.white60)),
          ]))),
        const SizedBox(height: 12),
        ...List.generate(OnsNoblePolicy.features.length, (i) {
          final enabled = i < unlocked.length;
          return ListTile(
            leading: Icon(enabled ? Icons.check_circle : Icons.lock_outline,
              color: enabled ? gold : Colors.white38),
            title: Text(OnsNoblePolicy.features[i],
              style: TextStyle(color: enabled ? Colors.white : Colors.white38)),
            subtitle: Text('تُفتح في ${OnsNoblePolicy.ranks[i ~/ 3]}'),
            trailing: enabled ? const Icon(Icons.auto_awesome, color: gold) : null,
          );
        }),
        const SizedBox(height: 12),
        const Text('غير مرئي: للملك الأعظم فقط. لا يتجاوز كلمة سر الروم، ويجب إنهاء الجلسة غير المصرّح بها عند تفعيل قفل جديد. لا يمكن إخفاء العضو عن مالك الروم أو الإدارة.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.white70)),
      ]),
    );
  }
}
