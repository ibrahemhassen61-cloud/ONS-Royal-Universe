import 'package:flutter/material.dart';

import 'royal_theme.dart';

enum OnsVisualPreview {
  carriage(
    'العربة الملكية',
    'دخولية',
    'entry_001_royal_carriage',
    Icons.auto_awesome,
  ),
  dragonRider(
    'راكب التنين',
    'دخولية',
    'entry_002_dragon_rider',
    Icons.flight_takeoff,
  ),
  dragonCastle(
    'قلعة التنين',
    'هدية أسطورية',
    'gift_160_dragon_castle',
    Icons.castle_outlined,
  );

  const OnsVisualPreview(this.title, this.kind, this.directory, this.icon);
  final String title;
  final String kind;
  final String directory;
  final IconData icon;
  String get asset => 'assets/ons_visuals/$directory/preview.webp';
}

/// The workshop owns no wallet, audio, or live room-event side effects.
class OnsVisualPreviews extends StatefulWidget {
  const OnsVisualPreviews({
    this.initial = OnsVisualPreview.carriage,
    super.key,
  });
  final OnsVisualPreview initial;

  @override
  State<OnsVisualPreviews> createState() => _OnsVisualPreviewsState();
}

class _OnsVisualPreviewsState extends State<OnsVisualPreviews> {
  late OnsVisualPreview selection = widget.initial;
  bool autoplayOverride = false;

  @override
  Widget build(BuildContext context) {
    final canAnimate =
        !MediaQuery.disableAnimationsOf(context) || autoplayOverride;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: RoyalTheme.bgDark,
        appBar: AppBar(
          foregroundColor: RoyalTheme.goldLight,
          title: const Text('ورشة أُنس الملكية'),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            children: [
              const Text(
                'معاينات التصميم | بدون صوت أو إرسال هدايا',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final item in OnsVisualPreview.values)
                    ChoiceChip(
                      label: Text(item.title),
                      selected: selection == item,
                      onSelected: (_) => setState(() {
                        selection = item;
                        autoplayOverride = false;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                decoration: RoyalTheme.royalCardDecoration(selected: true),
                padding: const EdgeInsets.all(1),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio: 1,
                        child: canAnimate
                            ? Image.asset(
                                selection.asset,
                                key: ValueKey(selection),
                                fit: BoxFit.contain,
                                semanticLabel: selection.title,
                                errorBuilder: (_, error, stackTrace) =>
                                    const Center(
                                      child: Text('المعاينة غير متاحة حالياً'),
                                    ),
                              )
                            : Center(
                                child: FilledButton.icon(
                                  onPressed: () =>
                                      setState(() => autoplayOverride = true),
                                  icon: const Icon(Icons.play_arrow),
                                  label: const Text('تشغيل المعاينة'),
                                ),
                              ),
                      ),
                      ListTile(
                        leading: Icon(
                          selection.icon,
                          color: RoyalTheme.goldLight,
                        ),
                        title: Text(
                          selection.title,
                          style: const TextStyle(color: RoyalTheme.goldLight),
                        ),
                        subtitle: Text(selection.kind),
                        trailing: selection == OnsVisualPreview.dragonCastle
                            ? const Text('💎 5,000,000')
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
