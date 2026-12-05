import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _gold = Color(0xFFD5B36A);
const _panel = Color(0xFF21182F);

/// Local UI prototype only. Family creation never deducts real diamonds.
class OnsFamilyScreen extends StatefulWidget {
  const OnsFamilyScreen({super.key});
  @override
  State<OnsFamilyScreen> createState() => _OnsFamilyScreenState();
}

class _OnsFamilyScreenState extends State<OnsFamilyScreen> {
  String? familyName;
  int familyStage = 1;
  bool busy = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      familyName = prefs.getString('ons_demo_family_name');
      familyStage = prefs.getInt('ons_demo_family_stage') ?? 1;
      busy = false;
    });
  }

  Future<void> _createFamily() async {
    String draft = '';
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إنشاء عائلة تجريبية'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('رسوم التأسيس المخططة: 1,000,000 ماسة. المعاينة مجانية ولا تخصم رصيدًا.'),
          TextField(maxLength: 30, onChanged: (value) => draft = value,
            decoration: const InputDecoration(labelText: 'اسم العائلة')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, draft.trim()),
            child: const Text('إنشاء معاينة')),
        ],
      ),
    );
    if (name == null || name.isEmpty || !mounted) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ons_demo_family_name', name);
    await prefs.setInt('ons_demo_family_stage', 1);
    if (mounted) setState(() { familyName = name; familyStage = 1; });
  }

  Future<void> _previewStage(int stage) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ons_demo_family_stage', stage);
    if (mounted) setState(() => familyStage = stage);
  }

  @override
  Widget build(BuildContext context) {
    final stageNames = ['ناشئة', 'مميزة', 'راقية', 'ملكية', 'إمبراطورية', 'أسطورية'];
    return Scaffold(
      appBar: AppBar(title: const Text('👑 العائلات', style: TextStyle(color: _gold))),
      body: busy ? const Center(child: CircularProgressIndicator()) :
        ListView(padding: const EdgeInsets.all(14), children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF553078), _panel]),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _gold)),
            child: Column(children: [
              const Icon(Icons.shield_outlined, size: 54, color: _gold),
              const SizedBox(height: 8),
              Text(familyName ?? 'أنشئ عائلتك الملكية',
                style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(familyName == null ? 'روم محفوظ للعائلة ومراحل ملكية' :
                'مرحلة ${stageNames[familyStage - 1]} • روم محفوظ واحد',
                style: const TextStyle(color: _gold)),
              const SizedBox(height: 12),
              if (familyName == null)
                FilledButton.icon(onPressed: _createFamily,
                  icon: const Icon(Icons.add), label: const Text('إنشاء عائلة • معاينة')),
            ]),
          ),
          const SizedBox(height: 12),
          const Text('تأسيس العائلة: 1,000,000 ماسة عند تفعيل الاقتصاد الحقيقي',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.white70)),
          const SizedBox(height: 18),
          const Text('🏰 الرومات المتقدمة', style: TextStyle(fontSize: 18, color: _gold)),
          Card(child: ListTile(
            leading: const Icon(Icons.castle_outlined, color: _gold),
            title: const Text('الروم الأساسي • مستوى 1'),
            subtitle: const Text('روم محفوظ • الأونر + 8 مايكات • مايك العشيق عند مستوى الروم 3'),
          )),
          const SizedBox(height: 8),
          const Text('🏅 رتب العائلة', style: TextStyle(fontSize: 18, color: _gold)),
          ...List.generate(stageNames.length, (i) => Card(child: ListTile(
            dense: true,
            leading: Icon(i < familyStage ? Icons.workspace_premium : Icons.lock_outline,
              color: i < familyStage ? _gold : Colors.white54),
            title: Text(stageNames[i]),
            subtitle: Text(i == 0 ? 'الانطلاق' : 'تقدم بمساهمات الأعضاء والشحن والهدايا المؤهلة'),
            trailing: familyStage == i + 1 ? const Icon(Icons.check_circle, color: _gold) : null,
            onTap: familyName == null ? null : () => _previewStage(i + 1),
          ))),
          const SizedBox(height: 12),
          const Text('تغيير المرحلة هنا للمعاينة فقط؛ التقدم الحقيقي ونقل إدارة الروم '
            'وفتح روم ثانٍ تحتاج حسابات وصلاحيات وخادمًا.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.white70)),
        ]),
    );
  }
}
