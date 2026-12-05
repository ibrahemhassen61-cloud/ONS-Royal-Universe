import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'royal_theme.dart';

Future<List<String>> loadOnsNobleIds() async {
  final ids = List<String>.from(
    jsonDecode(await rootBundle.loadString('voice-server/noble-ids.json'))
        as List,
  );
  if (ids.length != 10 ||
      ids.asMap().entries.any(
        (e) => e.value != List.filled(7, e.key.toString()).join(),
      )) {
    throw const FormatException('Invalid ONS Noble ID catalogue.');
  }
  return ids;
}

class OnsNobleIdsScreen extends StatefulWidget {
  const OnsNobleIdsScreen({super.key});

  @override
  State<OnsNobleIdsScreen> createState() => _OnsNobleIdsScreenState();
}

class _OnsNobleIdsScreenState extends State<OnsNobleIdsScreen> {
  late final Future<List<String>> catalogue = loadOnsNobleIds();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('👑 متجر النبيل • الأرقام المميزة')),
    body: SafeArea(
      child: FutureBuilder<List<String>>(
        future: catalogue,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('تعذّر تحميل أرقام النبيل'));
          }
          final ids = snapshot.data;
          if (ids == null)
            return const Center(child: CircularProgressIndicator());
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                '١٠ أرقام محجوزة للنبيل • كل رقم من ٧ خانات متشابهة',
                textAlign: TextAlign.center,
                style: TextStyle(color: RoyalTheme.goldLight),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final id in ids)
                    Container(
                      decoration: RoyalTheme.royalCardDecoration(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Text(
                        id,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(color: RoyalTheme.goldLight),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'معاينة فقط • الحجز والشراء غير مفعّلين',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60),
              ),
            ],
          );
        },
      ),
    ),
  );
}
