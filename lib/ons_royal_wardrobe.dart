import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ons_visual_previews.dart';

enum OnsWardrobeTab { frames, entrances }

const _amber = Color(0xFFFFDA94);
const _ink = Color(0xFF10091B);
const _plum = Color(0xFF251334);

@immutable
class OnsWardrobeItem {
  const OnsWardrobeItem._(
    this.tab,
    this.index,
    this.name,
    this.color,
    this.icon, [
    this.original,
  ]);

  final OnsWardrobeTab tab;
  final int index;
  final String name;
  final Color color;
  final IconData icon;
  final OnsVisualPreview? original;
  String get id => '${tab.name}_${(index + 1).toString().padLeft(3, '0')}';
  int get collection => index ~/ 10;
  int get motif => index % 10;
  bool get animated => tab == OnsWardrobeTab.entrances || motif.isOdd;
}

const _families = [
  ('الفجر', Color(0xFFFFC68C)),
  ('القمر', Color(0xFFD2CBFF)),
  ('الزمرد', Color(0xFF87EDD2)),
  ('الياقوت', Color(0xFFF687A5)),
  ('الشفق', Color(0xFFC496FF)),
  ('الجليد', Color(0xFF8CDBFF)),
  ('التاج', Color(0xFFFFD05F)),
];

const _frames = <(String, IconData)>[
  ('هالة', Icons.blur_circular),
  ('إكليل', Icons.local_florist_outlined),
  ('خاتم', Icons.radio_button_unchecked),
  ('جناح', Icons.flight),
  ('دائرة نجوم', Icons.stars_outlined),
  ('قلادة', Icons.diamond_outlined),
  ('زخرفة', Icons.auto_awesome_mosaic_outlined),
  ('موجة', Icons.waves_outlined),
  ('درع', Icons.shield_outlined),
  ('تيجان', Icons.workspace_premium_outlined),
];

const _entrances = <(String, IconData)>[
  ('موكب', Icons.castle_outlined),
  ('تحليق', Icons.flight_takeoff),
  ('بوّابة', Icons.door_front_door_outlined),
  ('شُهُب', Icons.bolt),
  ('انهمار', Icons.water_drop_outlined),
  ('انبعاث', Icons.auto_awesome_outlined),
  ('عبور', Icons.blur_on),
  ('توهّج', Icons.flare),
  ('عاصفة', Icons.bubble_chart_outlined),
  ('مهرجان', Icons.celebration_outlined),
];

final onsRoyalFrames = _catalogue(OnsWardrobeTab.frames);
final onsRoyalEntrances = _catalogue(OnsWardrobeTab.entrances);

List<OnsWardrobeItem> _catalogue(OnsWardrobeTab tab) {
  final motifs = tab == OnsWardrobeTab.frames ? _frames : _entrances;
  return List.unmodifiable(
    List.generate(70, (index) {
      final (collection, color) = _families[index ~/ 10];
      final (motif, icon) = motifs[index % 10];
      final original = tab == OnsWardrobeTab.frames
          ? null
          : switch (index) {
              0 => OnsVisualPreview.carriage,
              1 => OnsVisualPreview.dragonRider,
              _ => null,
            };
      return OnsWardrobeItem._(
        tab,
        index,
        original?.title ?? '$motif $collection',
        color,
        original?.icon ?? icon,
        original,
      );
    }),
  );
}

String _pref(OnsWardrobeTab tab) => 'ons_royal_wardrobe_v1_${tab.name}';

List<OnsWardrobeItem> _items(OnsWardrobeTab tab) =>
    tab == OnsWardrobeTab.frames ? onsRoyalFrames : onsRoyalEntrances;

Future<OnsWardrobeItem?> readOnsWardrobeSelection(OnsWardrobeTab tab) async {
  final prefs = await SharedPreferences.getInstance();
  final id = prefs.getString(_pref(tab));
  return _items(tab).where((item) => item.id == id).firstOrNull;
}

/// Local wardrobe and preview. No entitlement or live room event is implied.
class OnsRoyalWardrobe extends StatefulWidget {
  const OnsRoyalWardrobe({this.initialTab = OnsWardrobeTab.frames, super.key});

  final OnsWardrobeTab initialTab;

  @override
  State<OnsRoyalWardrobe> createState() => _OnsRoyalWardrobeState();
}

class _OnsRoyalWardrobeState extends State<OnsRoyalWardrobe> {
  late OnsWardrobeTab tab = widget.initialTab;
  final selected = <OnsWardrobeTab, String>{};
  bool ready = false;
  int? family;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        for (final t in OnsWardrobeTab.values) {
          final id = prefs.getString(_pref(t));
          if (id != null && _items(t).any((item) => item.id == id)) {
            selected[t] = id;
          }
        }
      });
    } catch (_) {
      // Keep the catalogue accessible if local storage is not available.
    } finally {
      if (mounted) setState(() => ready = true);
    }
  }

  Future<void> _open(OnsWardrobeItem item) async {
    final apply = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _plum,
      builder: (_) =>
          _Preview(item: item, applied: selected[item.tab] == item.id),
    );
    if (apply == null || !mounted) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final ok = apply
          ? await prefs.setString(_pref(item.tab), item.id)
          : await prefs.remove(_pref(item.tab));
      if (!ok) throw StateError('wardrobe save failed');
      if (!mounted) return;
      setState(() {
        if (apply) {
          selected[item.tab] = item.id;
        } else {
          selected.remove(item.tab);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(apply ? 'اتحفظ على الجهاز' : 'اتلغى الاختيار')),
      );
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر حفظ الاختيار على الجهاز')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = _items(tab);
    final items = all
        .where((item) => family == null || item.collection == family)
        .toList();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _ink,
        appBar: AppBar(
          foregroundColor: _amber,
          backgroundColor: _ink,
          title: const Text('خزانة أُنس الملكية'),
        ),
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: _panel(_amber),
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'توقيعك الملكي',
                              style: TextStyle(
                                color: _amber,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              '٧٠ إطارًا و٧٠ دخولية • تطبيق محلي للمعاينة',
                              style: TextStyle(color: Colors.white70),
                            ),
                            if (selected[tab] case final id?)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  'اختيارك: ${all.firstWhere((x) => x.id == id).name}',
                                  style: const TextStyle(color: _amber),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final (t, label) in [
                            (OnsWardrobeTab.frames, 'الإطارات · 70'),
                            (OnsWardrobeTab.entrances, 'الدخوليات · 70'),
                          ])
                            ChoiceChip(
                              label: Text(label),
                              selected: tab == t,
                              onSelected: (_) => setState(() {
                                tab = t;
                                family = null;
                              }),
                            ),
                        ],
                      ),
                      SizedBox(
                        height: 47,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final i in <int?>[
                              null,
                              ...List.generate(7, (i) => i),
                            ])
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 6,
                                ),
                                child: FilterChip(
                                  showCheckmark: false,
                                  label: Text(
                                    i == null ? 'الكل' : _families[i].$1,
                                  ),
                                  selected: family == i,
                                  onSelected: (_) => setState(() => family = i),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 170,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    mainAxisExtent: 132,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    final active = selected[item.tab] == item.id;
                    return Material(
                      color: const Color(0xFF1A1026),
                      borderRadius: BorderRadius.circular(15),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: ValueKey(item.id),
                        onTap: ready ? () => _open(item) : null,
                        child: DecoratedBox(
                          decoration: _panel(
                            active ? _amber : item.color.withValues(alpha: .6),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: _Artwork(item: item, progress: .58),
                                ),
                                Text(
                                  item.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  active
                                      ? '✓ مختار'
                                      : item.animated
                                      ? 'متحرك'
                                      : 'ثابت',
                                  style: TextStyle(
                                    color: item.color,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

BoxDecoration _panel(Color accent) => BoxDecoration(
  gradient: const LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF301A40), Color(0xFF181020)],
  ),
  border: Border.all(color: accent.withValues(alpha: .42)),
  borderRadius: BorderRadius.circular(15),
);

class _Preview extends StatefulWidget {
  const _Preview({required this.item, required this.applied});
  final OnsWardrobeItem item;
  final bool applied;

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
    value: .58,
  );
  bool replayingOriginal = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.item.animated &&
        widget.item.original == null &&
        !MediaQuery.disableAnimationsOf(context) &&
        !controller.isAnimating) {
      controller.repeat();
    } else if (MediaQuery.disableAnimationsOf(context) &&
        controller.isAnimating) {
      controller.stop();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final original = item.original;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return SafeArea(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
          children: [
            Text(
              item.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _amber,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              height: 180,
              decoration: _panel(item.color),
              clipBehavior: Clip.antiAlias,
              child: original != null && replayingOriginal && !reduceMotion
                  ? Image.asset(
                      original.asset,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) =>
                          _Artwork(item: item, progress: .58),
                    )
                  : AnimatedBuilder(
                      animation: controller,
                      builder: (_, _) =>
                          _Artwork(item: item, progress: controller.value),
                    ),
            ),
            const SizedBox(height: 12),
            Text(
              original != null
                  ? 'دخولية أصلية • معاينة على الجهاز'
                  : 'معاينة مرسومة داخل التطبيق • بدون شراء أو مزامنة',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            if (original != null && !reduceMotion)
              TextButton(
                onPressed: () =>
                    setState(() => replayingOriginal = !replayingOriginal),
                child: Text(
                  replayingOriginal ? 'إيقاف الحركة' : 'تشغيل الحركة',
                ),
              ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('wardrobe-apply'),
              onPressed: () => Navigator.pop(context, !widget.applied),
              child: Text(
                widget.applied ? 'إلغاء الاختيار' : 'اختيار على الجهاز',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An inline badge for the chosen preview style. This renders locally and
/// does not confer or imply any live-room entitlement.
class OnsWardrobeEmblem extends StatelessWidget {
  const OnsWardrobeEmblem({required this.item, this.size = 66, super.key});

  final OnsWardrobeItem item;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: _Artwork(item: item, progress: .58),
  );
}

class _Artwork extends StatelessWidget {
  const _Artwork({required this.item, required this.progress});
  final OnsWardrobeItem item;
  final double progress;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, constraints) {
      final base = math.min(constraints.maxWidth, constraints.maxHeight);
      return SizedBox.expand(
        child: CustomPaint(
          painter: _EmblemPainter(item, progress),
          child: Center(
            child: Icon(item.icon, color: item.color, size: base * .34),
          ),
        ),
      );
    },
  );
}

class _EmblemPainter extends CustomPainter {
  _EmblemPainter(this.item, this.progress);
  final OnsWardrobeItem item;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final base = size.shortestSide * .5;
    if (base <= 0) return;
    final motif = item.motif;
    final entrance = item.tab == OnsWardrobeTab.entrances;
    final spin = (item.animated ? progress : .58) * math.pi * 2;
    final p = Paint()..color = item.color.withValues(alpha: .28);
    p.shader = RadialGradient(
      colors: [item.color.withValues(alpha: .30), Colors.transparent],
    ).createShader(Rect.fromCircle(center: center, radius: base));
    canvas.drawCircle(center, base, p);
    p.shader = null;
    final count = 4 + motif;
    for (var i = 0; i < count + 5; i++) {
      final phase = i * math.pi * 2 / (count + 5);
      final angle = phase + spin / (motif.isEven ? -3 : 5);
      final orbit = entrance
          ? base * (.60 + ((progress + i / count) % 1) * .35)
          : base * (.77 + math.cos(phase * (1 + motif % 4)) * .13);
      final offset = center + Offset(math.cos(angle), math.sin(angle)) * orbit;
      p.color = item.color.withValues(alpha: i.isEven ? .77 : .27);
      if ((motif + i).isEven) {
        final d = base * (i % 3 + 1) / 25 + .6;
        final diamond = Path()
          ..moveTo(offset.dx, offset.dy - d * 1.6)
          ..lineTo(offset.dx + d, offset.dy)
          ..lineTo(offset.dx, offset.dy + d * 1.6)
          ..lineTo(offset.dx - d, offset.dy)
          ..close();
        canvas.drawPath(diamond, p);
      } else {
        canvas.drawCircle(offset, base * (.02 + (i % 3) * .015), p);
      }
    }
    p.style = PaintingStyle.stroke;
    p.strokeWidth = base * .035 + .3;
    p.color = item.color.withValues(alpha: .62);
    final ring = Rect.fromCircle(center: center, radius: base * .67);
    if (motif % 3 == 0) {
      canvas.drawCircle(center, base * .67, p);
    } else if (motif % 3 == 1) {
      for (var i = 0; i < 3; i++) {
        canvas.drawArc(ring, spin + i * 2.09, 1.42, false, p);
      }
    } else {
      final path = Path();
      final sides = 4 + motif % 5;
      for (var i = 0; i < sides; i++) {
        final a = i * 2 * math.pi / sides + spin * .17;
        final pos = center + Offset(math.cos(a), math.sin(a)) * base * .69;
        if (i == 0) {
          path.moveTo(pos.dx, pos.dy);
        } else {
          path.lineTo(pos.dx, pos.dy);
        }
      }
      canvas.drawPath(path..close(), p);
    }
    if (entrance) {
      p.color = item.color.withValues(alpha: .22);
      canvas.drawOval(
        Rect.fromCenter(
          center: center.translate(0, base * .64),
          width: size.width * (.62 + .08 * math.sin(spin)),
          height: base * .33,
        ),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EmblemPainter oldDelegate) =>
      oldDelegate.item != item || oldDelegate.progress != progress;
}
