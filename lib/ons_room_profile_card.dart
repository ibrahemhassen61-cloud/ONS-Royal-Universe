import 'package:flutter/material.dart';
import 'sender_progress.dart';

/// UI-only room profile card. Replace demo identity with authenticated,
/// server-verified public profile data and honor privacy settings.
class OnsRoomProfileCard {
  static const colors = <Color>[
    Color(0xFFC47A45), Color(0xFFB9CBDC), Color(0xFFFFC342),
    Color(0xFF53D9FF), Color(0xFFA967FF), Color(0xFFFF5B65),
    Color(0xFFFFC958),
  ];

  static Future<void> showDemo(BuildContext context, {required int seat}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF181022),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        builder: (ctx) => _RoomProfileSheet(seat: seat),
      );
}

class _RoomProfileSheet extends StatefulWidget {
  final int seat;
  const _RoomProfileSheet({required this.seat});
  @override
  State<_RoomProfileSheet> createState() => _RoomProfileSheetState();
}

class _RoomProfileSheetState extends State<_RoomProfileSheet> {
  int demoTier = 0;
  int demoSublevel = 0;
  @override
  Widget build(BuildContext context) {
    final color = OnsRoomProfileCard.colors[demoTier];
    final level = demoTier * 7 + demoSublevel;
    return SafeArea(child: SingleChildScrollView(child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 42, height: 4,
          decoration: BoxDecoration(color: Colors.white30,
            borderRadius: BorderRadius.circular(8))),
        const SizedBox(height: 16),
        const Text('بطاقة المستخدم • نموذج تصميمي',
          style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              color.withValues(alpha: 0.25), const Color(0xFF25162F)]),
            border: Border.all(color: color, width: 2),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.17), blurRadius: 18)],
          ),
          child: Column(children: [
            Stack(alignment: Alignment.center, children: [
              Container(width: 118, height: 118,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  border: Border.all(color: color, width: 4),
                  boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 16)]),
                child: const Icon(Icons.person, size: 68, color: Colors.white60)),
              const Positioned(top: 0, right: 0,
                child: Text('🐉', style: TextStyle(fontSize: 40))),
              Positioned(bottom: 0, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFF1C1228),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color)),
                child: Text(SenderProgress.roman[demoSublevel],
                  style: TextStyle(color: color, fontWeight: FontWeight.bold)))),
            ]),
            const SizedBox(height: 12),
            const Text('ضيف أُنس', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('ID: غير متاح • مستخدم تجريبي',
              style: TextStyle(color: Colors.white60)),
            const SizedBox(height: 8),
            Text(SenderProgress.titleFor(level),
              style: TextStyle(color: color, fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            const Divider(color: Colors.white24),
            const Wrap(spacing: 10, runSpacing: 8,
              alignment: WrapAlignment.center, children: [
                Chip(label: Text('VIP: غير محدد')),
                Chip(label: Text('النبيل: غير محدد')),
                Chip(label: Text('العائلة: غير محددة')),
                Chip(label: Text('العلاقة: خاصة')),
              ]),
            Text('معاينة بطاقة المقعد ${widget.seat} — المقعد غير مشغول',
              style: const TextStyle(fontSize: 12, color: Colors.white60)),
          ]),
        ),
        const SizedBox(height: 16),
        const Text('جرّب شكل البطاقة لكل فئة ومستوى',
          style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center,
          children: List.generate(SenderProgress.tiers.length, (i) =>
            ChoiceChip(label: Text(SenderProgress.tiers[i].name),
              selected: demoTier == i,
              onSelected: (_) => setState(() { demoTier = i; demoSublevel = 0; })))),
        const SizedBox(height: 8),
        Wrap(spacing: 6, alignment: WrapAlignment.center,
          children: List.generate(7, (i) =>
            ChoiceChip(label: Text(SenderProgress.roman[i]),
              selected: demoSublevel == i,
              onSelected: (_) => setState(() => demoSublevel = i)))),
        const SizedBox(height: 10),
        const Text('لا توجد بيانات مستخدمين حقيقية أو متابعة أو إرسال هدايا في هذه المعاينة.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: Colors.white54)),
      ]),
    )));
  }
}
