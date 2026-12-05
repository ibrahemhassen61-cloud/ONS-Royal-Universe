import 'package:flutter/material.dart';

/// One selected seat, one contextual card. Never display a rank catalogue
/// or all users when a room avatar is tapped.
class OnsRoomProfileCard {
  static Future<void> showDemo(BuildContext context, {required int seat}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: false,
        backgroundColor: const Color(0xFF160B26),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
        builder: (ctx) => SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 36, height: 4,
                decoration: BoxDecoration(color: Colors.white24,
                  borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: 16),
              Container(
                width: 66, height: 66,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  color: const Color(0xFF29183E),
                  border: Border.all(color: const Color(0xFFFFD06A), width: 1.5)),
                child: const Icon(Icons.mic_off_outlined,
                  color: Color(0xFFFFD06A), size: 30)),
              const SizedBox(height: 12),
              Text('مايك $seat • غير مشغول',
                style: const TextStyle(fontSize: 17,
                  color: Color(0xFFFFD06A), fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              const Text('لا يوجد مستخدم على هذا المقعد حاليًا',
                style: TextStyle(color: Colors.white60, fontSize: 12)),
              const SizedBox(height: 14),
              OutlinedButton(onPressed: () => Navigator.pop(ctx),
                child: const Text('إغلاق')),
            ]),
          ),
        ),
      );

  /// Display only the tapped user's own public identity and current badges.
  static Future<void> showUser(
    BuildContext context, {
    required String userName,
    required String userId,
    String? vip,
    String? noble,
    String? honor,
    String? family,
  }) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF160B26),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
    builder: (ctx) => SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const CircleAvatar(radius: 34, backgroundColor: Color(0xFF39204F),
          child: Icon(Icons.person, size: 36, color: Color(0xFFFFD06A))),
        const SizedBox(height: 10),
        Text(userName, style: const TextStyle(fontSize: 18,
          fontWeight: FontWeight.bold)),
        Text('ID: $userId', style: const TextStyle(
          color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center,
          children: [
            if (vip != null) Chip(label: Text(vip)),
            if (noble != null) Chip(label: Text(noble)),
            if (honor != null) Chip(label: Text(honor)),
            if (family != null) Chip(label: Text(family)),
          ]),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => Navigator.pop(ctx),
          child: const Text('إغلاق')),
      ]),
    ))),
  );
}
