import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'royal_theme.dart';

typedef OnsVipIdGroup = ({String title, List<String> ids});

Future<List<OnsVipIdGroup>> loadOnsVipIds() async {
  final raw = jsonDecode(
    await rootBundle.loadString('voice-server/vip-ids.json'),
  ) as List<dynamic>;
  final groups = raw
      .map(
        (group) => (
          title: group['title'] as String,
          ids: List<String>.from(group['ids'] as List),
        ),
      )
      .toList();
  final ids = groups.expand((group) => group.ids).toList();
  if (ids.length != 100 ||
      ids.toSet().length != 100 ||
      ids.any(
        (id) =>
            (!RegExp(r'^1[0-4][0-9]{5}$').hasMatch(id) ||
            id.split('').toSet().length == 1),
      )) {
    throw const FormatException('Invalid ONS VIP ID catalogue.');
  }
  return groups;
}

class OnsVipIdsScreen extends StatefulWidget {
  const OnsVipIdsScreen({super.key});

  @override
  State<OnsVipIdsScreen> createState() => _OnsVipIdsScreenState();
}

class _OnsVipIdsScreenState extends State<OnsVipIdsScreen> {
  late final Future<List<OnsVipIdGroup>> catalogue = loadOnsVipIds();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('متجر VIP • الأرقام المميزة')),
        body: SafeArea(
          child: FutureBuilder<List<OnsVipIdGroup>>(
            future: catalogue,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text('تعذّر تحميل كتالوج أرقام VIP'),
                );
              }
              final groups = snapshot.data;
              if (groups == null)
                return const Center(child: CircularProgressIndicator());
              return ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  const Text(
                    '١٠٠ رقم مميز • ٣٠ يوم من التفعيل • الشراء لسه مش مفعّل',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  for (final group in groups) ...[
                    Text(
                      group.title,
                      style: const TextStyle(
                        color: RoyalTheme.goldLight,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final id in group.ids)
                          Container(
                            decoration: RoyalTheme.royalCardDecoration(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            child: Text(
                              id,
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                color: RoyalTheme.goldLight,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
