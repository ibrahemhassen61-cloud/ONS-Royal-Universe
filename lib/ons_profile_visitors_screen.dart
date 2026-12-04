import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Visitor history UI. No fabricated visitors and no client-side tracking.
class OnsProfileVisitorsScreen extends StatefulWidget {
  const OnsProfileVisitorsScreen({super.key});
  @override
  State<OnsProfileVisitorsScreen> createState() => _OnsProfileVisitorsScreenState();
}

class _OnsProfileVisitorsScreenState extends State<OnsProfileVisitorsScreen> {
  bool loading = true;
  bool shareVisits = false;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      shareVisits = prefs.getBool('ons_share_profile_visits') ?? false;
      loading = false;
    });
  }
  Future<void> _change(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ons_share_profile_visits', value);
    if (!mounted) return;
    setState(() => shareVisits = value);
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('👁️ من زار بروفايلي')),
    body: loading ? const Center(child: CircularProgressIndicator()) :
      ListView(padding: const EdgeInsets.all(18), children: [
        const Card(child: Padding(padding: EdgeInsets.all(18), child: Column(children: [
          Icon(Icons.visibility_outlined, size: 54, color: Color(0xFFD5B36A)),
          SizedBox(height: 10),
          Text('قائمة الزوار', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          SizedBox(height: 6),
          Text('مخصصة لأعضاء النبيل النشطين، وتحتاج تحققًا من الخادم.',
            textAlign: TextAlign.center),
        ]))),
        const SizedBox(height: 14),
        SwitchListTile(
          title: const Text('السماح بظهور زياراتي للآخرين'),
          subtitle: const Text('مقفولة افتراضيًا. الإعداد محفوظ على جهازك فقط حتى ربط الحساب بالخادم.'),
          value: shareVisits,
          onChanged: _change,
        ),
        const SizedBox(height: 12),
        const Card(child: Padding(padding: EdgeInsets.all(26),
          child: Column(children: [
            Icon(Icons.people_outline, size: 46, color: Colors.white54),
            SizedBox(height: 12),
            Text('لا توجد زيارات معروضة حاليًا',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('لن نخترع أسماء زوار. تسجيل الزيارات الحقيقي، ومنع الحظر، وصلاحيات النبيل، وإعدادات الخصوصية تحتاج خدمة حسابات آمنة.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70)),
          ]))),
      ]),
  );
}
