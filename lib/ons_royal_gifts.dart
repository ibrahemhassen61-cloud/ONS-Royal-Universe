import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'ons_visual_previews.dart';

/// Gift catalog and visual previews; no wallet writes or network activity.
@immutable
class OnsRoyalGift {
  const OnsRoyalGift(this.id, this.name, this.glyph, this.price, this.rank);
  final int id;
  final String name, glyph;
  final int price, rank;

  Color get tone => _palettes[rank];
}

const _palettes = [
  Color(0xFFEE87BB),
  Color(0xFF43DFDB),
  Color(0xFFAE8BFF),
  Color(0xFFFFC977),
  Color(0xFFFF876C),
];

const _tiers = ['الود', 'السحر', 'الفخامة', 'الملكي', 'الأسطوري'];
const _glyphSets = [
  '🌹|💜|🍬|🎀|💌|🌙|🧸|🍰|🌷|🍫|🤍|💐|🕯️|🌸|🍓|☕',
  '🪶|🦋|🌼|🍃|🐦|🪷|🌊|🐚|🐬|🌧️|🌈|🦌|🦢|🍁|❄️|🌅',
  '💎|🔮|🧿|🪞|🪄|🌟|💍|🔔|🗝️|🪙|🧬|💠|💫|🪩|🫧|✨',
  '🎻|🎼|🎙️|🥁|🎷|🎺|🪕|🎹|🎧|🕺|🎭|🎪|🎸|🎬|👯|🎇',
  '🧳|🗼|🎈|🚘|🚂|🏍️|⛵|🛥️|✈️|🚁|🏝️|🏔️|🕌|🎡|🚀|🛰️',
  '🐎|🦄|🦊|🦉|🐺|🐆|🦚|🦁|🐯|🦅|🐲|🐉|🦇|🦀|🦜|🐋',
  '📜|🏺|🏹|🛡️|🗡️|🔱|🧭|🧱|🗿|🏛️|🏴|🪖|🧰|📯|⚔️|🔏',
  '👑|💍|🥂|🏅|🎖️|🏆|🪭|🧥|🪡|🦢|🕰️|🪶|🔥|🎩|🥇|🪙',
  '☄️|🪐|🌍|🌌|🌠|🌑|☀️|⚡|🌪️|🌋|🌫️|🛸|🔭|🌗|🌀|💥',
  '🦁|🚢|🦄|🏰|💎|🔥|🐲|⚔️|🌌|🐉|👑|🏯|🌅|🛡️|🦅|🐉',
];

const _nameSets = [
  'وردة المخمل|نبض أُنس|حلوى الصداقة|عقدة حرير|رسالة من القلب|هلال صغير|دبدوب الصالون|كيكة الأمنية|توليب الربيع|شوكولاتة السهرة|قلب اللؤلؤ|باقة الوصال|شمعة الهمس|زهرة الكرز|فراولة السكر|فنجان بعد الليل',
  'ريشة الصباح|فراشة الحرير|زهرة الشمس|نسيم الشجر|عصفور الشرفة|لوتس البحيرة|موجة الفجر|صدفة المرجان|رقصة الدلافين|مطر الياسمين|جسر الألوان|غزال الوادي|بجعة النهر|أوراق الخريف|ثلجة أول الليل|شروق الجبل',
  'بلورة الياقوت|كرة الأسرار|عين السحر|مرآة القمر|عصا الساحر|نجمة الحظ|خاتم ألماس|جرس الحكاية|مفتاح الغموض|دينار بنفسجي|شفرة الضوء|ماسة الزمرد|ذيل الشهاب|كرة الرقص|فقاعات اللؤلؤ|شرارة التمنّي',
  'كمان العنبر|مقطوعة العشاق|مايك النجوم|طبول الليل|ساكس المدينة|بوق الاحتفال|وتر السمر|بيانو المخمل|سماعات النبض|خطوة التانغو|قناع المسرح|خيمة الكرنفال|قيثارة الروك|لقطة السينما|ثنائي الرقص|أضواء الختام',
  'حقيبة الرحّالة|برج الأضواء|منطاد أُنس|سيارة الياقوت|قطار منتصف الليل|دراجة الصحراء|شراع الفجر|يخت اللؤلؤ|رحلة الغروب|مروحية القصر|جزيرة المرجان|القمة الثلجية|قبّة النور|عجلة الملاهي|مركبة الشهاب|قمر المستكشف',
  'حصان الفارس|وحيد القرن|ثعلب الغابة|بومة السهر|ذئب الشفق|فهد الليل|طاووس المخمل|أسد الوادي|نمر الثلج|عقاب السماء|تنين اليشم|تنين الياقوت|خفاش القمر|سرطان المرجان|ببغاء الأمازون|حوت الأعماق',
  'مرسوم القصر|جرّة العنبر|قوس الصياد|درع السور|خنجر العقيق|رمح البحّار|بوصلة الكنز|حجر الحصن|حارس الآثار|معبد النجوم|راية الليل|خوذة الحارس|صندوق الأطلس|بوق الموكب|نصلان متقاطعان|ختم الحاكم',
  'تاج الزمرد|خاتم السلالة|نخب التتويج|وسام الشجاعة|شارة النبالة|كأس النصر|مروحة الحرير|رداء السلطان|إبرة الديباج|بجعة الإمبراطورة|ساعة الديوان|ريشة المرسوم|شعلة الحرس|قبعة اللورد|ميدالية الدوق|عملة الخليفة',
  'مذنب النار|حلقات زحل|كوكب الياقوت|درب المجرّة|مطر الشهب|قمر الكسوف|شمس الذهب|برق الأفق|دوامة العاصفة|فوهة البركان|سديم بنفسجي|مركبة المجهول|مرصد المجرّة|هلال الظلال|مدار أُنس|انشطار النجمة',
  'عرش الأسد|سفينة الملوك|موكب اليونيكورن|حصن الممالك|ماسة اللانهاية|نيران العنقاء|تنين السحاب|فرسان الفجر|مجرة التيجان|تنين الكسوف|تاج الأبدية|قصر السحب|شمس المملكة|درع الخلود|صقر الإمبراطورية|قلعة التنين',
];

final List<OnsRoyalGift> onsRoyalGiftCatalog = List.unmodifiable([
  for (var group = 0; group < _nameSets.length; group++) ..._buildGroup(group),
]);

List<OnsRoyalGift> _buildGroup(int group) {
  final names = _nameSets[group].split('|');
  final glyphs = _glyphSets[group].split('|');
  return [
    for (var i = 0; i < names.length; i++)
      _gift(group * 16 + i, names[i], glyphs[i]),
  ];
}

OnsRoyalGift _gift(int index, String name, String glyph) {
  final rank = index ~/ 32;
  final offset = index % 32;
  final price = switch (rank) {
    0 => 10 + offset * 30,
    1 => 1000 + offset * 275,
    2 => 10000 + offset * 2600,
    3 => 100000 + offset * 27000,
    _ => index == 159 ? 5000000 : 1000000 + offset * 125000,
  };
  return OnsRoyalGift(index + 1, name, glyph, price, rank);
}

String _number(int n) =>
    n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

const _black = Color(0xFF120D19);
const _gold = Color(0xFFF6D18C);

class OnsRoyalGiftsPage extends StatelessWidget {
  const OnsRoyalGiftsPage({super.key});

  @override
  Widget build(BuildContext context) => const _GiftShelf();
}

Future<void> showOnsRoyalRoomGifts(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => const SafeArea(
        child: FractionallySizedBox(
          heightFactor: .78,
          child: _GiftShelf(inRoom: true),
        ),
      ),
    );

class _GiftShelf extends StatefulWidget {
  const _GiftShelf({this.inRoom = false});
  final bool inRoom;
  @override
  State<_GiftShelf> createState() => _GiftShelfState();
}

class _GiftShelfState extends State<_GiftShelf> {
  int tier = -1;
  @override
  Widget build(BuildContext context) {
    final list = tier == -1
        ? onsRoyalGiftCatalog
        : onsRoyalGiftCatalog.where((gift) => gift.rank == tier).toList();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ColoredBox(
        color: _black,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 315
                ? 2
                : (constraints.maxWidth / 112).floor().clamp(3, 6).toInt();
            return CustomScrollView(
              key: PageStorageKey('royal-gifts-${widget.inRoom}-$tier'),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 5),
                  sliver: SliverToBoxAdapter(
                    child: _GiftHeader(inRoom: widget.inRoom),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        for (var i = -1; i < _tiers.length; i++)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: ChoiceChip(
                              label: Text(i == -1 ? 'الكل' : _tiers[i]),
                              selected: i == tier,
                              showCheckmark: false,
                              selectedColor: const Color(0xFF45303F),
                              labelStyle: TextStyle(
                                color: i == tier ? _gold : Colors.white70,
                              ),
                              onSelected: (_) => setState(() => tier = i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 5, 16, 7),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      '${list.length} هدية • اضغط لمشاهدة الحركة',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white60,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                  sliver: SliverGrid.builder(
                    itemCount: list.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      mainAxisExtent: 132,
                    ),
                    itemBuilder: (context, i) {
                      final item = list[i];
                      return _GiftCard(
                        gift: item,
                        onTap: () => _playGift(context, item),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GiftHeader extends StatelessWidget {
  const _GiftHeader({required this.inRoom});
  final bool inRoom;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFF685032)),
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [Color(0xFF36243E), Color(0xFF1A1322)],
      ),
    ),
    child: Row(
      children: [
        const Icon(Icons.auto_awesome, color: _gold, size: 29),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                inRoom ? 'هدايا المجلس' : 'الهدايا الملكية',
                style: const TextStyle(
                  color: _gold,
                  fontWeight: FontWeight.w800,
                  fontSize: 21,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'معاينة على جهازك فقط • لا خصم ولا إرسال',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _GiftCard extends StatelessWidget {
  const _GiftCard({required this.gift, required this.onTap});
  final OnsRoyalGift gift;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final tint = gift.tone;
    final radius = BorderRadius.circular(17);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: tint.withValues(alpha: .32)),
        gradient: RadialGradient(
          center: const Alignment(0, -.47),
          radius: .91,
          colors: [
            Color.alphaBlend(tint.withValues(alpha: .19), _black),
            _black,
          ],
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _GiftMark(gift: gift, size: 53),
                Text(
                  gift.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.diamond_outlined, size: 11, color: tint),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        _number(gift.price),
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 11,
                          color: tint,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GiftMark extends StatelessWidget {
  const _GiftMark({required this.gift, required this.size});
  final OnsRoyalGift gift;
  final double size;
  @override
  Widget build(BuildContext context) {
    final tint = gift.tone;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [tint.withValues(alpha: .30), tint.withValues(alpha: .05)],
          ),
          border: Border.all(color: tint.withValues(alpha: .45)),
          boxShadow: [
            BoxShadow(
              color: tint.withValues(alpha: .2),
              blurRadius: size * .16,
            ),
          ],
        ),
        child: Center(
          child: ExcludeSemantics(
            child: Text(
              gift.glyph,
              style: TextStyle(fontSize: size * .54, height: 1),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _playGift(BuildContext context, OnsRoyalGift gift) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => _GiftPerformance(gift: gift),
    );

class _GiftPerformance extends StatefulWidget {
  const _GiftPerformance({required this.gift});
  final OnsRoyalGift gift;

  @override
  State<_GiftPerformance> createState() => _GiftPerformanceState();
}

class _GiftPerformanceState extends State<_GiftPerformance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 1450 + widget.gift.rank * 180),
  );
  int _scene = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      _motion.forward();
    } else {
      _motion.value = 1;
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  Future<void> _replay() async {
    if (MediaQuery.disableAnimationsOf(context)) return;
    if (widget.gift.id == 160) {
      await AssetImage(OnsVisualPreview.dragonCastle.asset).evict();
      if (!mounted) return;
    }
    setState(() => _scene++);
    _motion.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final gift = widget.gift;
    final castle = gift.id == 160;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                gift.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: gift.tone,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '${_tiers[gift.rank]} • 💎 ${_number(gift.price)}',
                style: const TextStyle(fontSize: 13, color: Colors.white70),
              ),
              const SizedBox(height: 14),
              Container(
                height: 238,
                constraints: const BoxConstraints(maxWidth: 420),
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: gift.tone.withValues(alpha: .36)),
                  gradient: RadialGradient(
                    colors: [
                      Color.alphaBlend(
                        gift.tone.withValues(alpha: .15),
                        _black,
                      ),
                      _black,
                    ],
                  ),
                ),
                child: castle && !reduced
                    ? Image.asset(
                        OnsVisualPreview.dragonCastle.asset,
                        gaplessPlayback: false,
                        key: ValueKey('castle-$_scene'),
                        semanticLabel: gift.name,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            Center(child: _GiftMark(gift: gift, size: 90)),
                      )
                    : AnimatedBuilder(
                        animation: _motion,
                        child: _GiftMark(gift: gift, size: 95),
                        builder: (context, icon) {
                          final p = _motion.value;
                          final curve = Curves.easeOutBack.transform(
                            (p * 2.1).clamp(0.0, 1.0),
                          );
                          final wave = math.sin(p * math.pi);
                          final angle = switch (gift.rank) {
                            0 => -.25 * wave,
                            1 => .48 * wave,
                            2 => -.62 * wave,
                            3 => .85 * wave,
                            _ => -1.15 * wave,
                          };
                          return CustomPaint(
                            painter: _GiftParticles(gift, p),
                            child: Center(
                              child: Transform.translate(
                                offset: Offset(
                                  (gift.id % 3 - 1) * 18 * wave,
                                  -wave * (18 + gift.id % 22),
                                ),
                                child: Transform.rotate(
                                  angle: angle,
                                  child: Transform.scale(
                                    scale: .48 + .52 * curve,
                                    child: icon,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 13),
              if (!reduced)
                OutlinedButton.icon(
                  onPressed: _replay,
                  icon: const Icon(Icons.replay, size: 18),
                  label: const Text('إعادة الحركة'),
                ),
              const SizedBox(height: 5),
              const Text(
                'معاينة محلية للحركة فقط، بدون إرسال أو خصم.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tier and gift id affect trajectory, palette, density and particle shapes.
class _GiftParticles extends CustomPainter {
  _GiftParticles(this.gift, this.t);
  final OnsRoyalGift gift;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final phase = math.sin(math.pi * t);
    if (phase <= .01) return;
    final random = math.Random(gift.id);
    final unit = math.min(size.width, size.height);
    final tint = gift.tone;
    final paint = Paint();
    final rings = gift.rank + 1;
    for (var i = 0; i < rings; i++) {
      final radius = unit * (.17 + (i * .035) + (.22 * t));
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = i == 0 ? 2 : 1
        ..color = tint.withValues(alpha: phase * (.44 / (i + 1)));
      canvas.drawCircle(center, radius, paint);
    }
    paint.style = PaintingStyle.fill;
    for (var i = 0; i < 15 + gift.rank * 6; i++) {
      final spin = (gift.rank.isEven ? 1 : -1) * (1.0 + gift.id % 5 * .23);
      final angle = random.nextDouble() * math.pi * 2 + spin * t;
      final distance = unit * (.19 + .32 * t) * (.4 + random.nextDouble() * .6);
      final lift = switch (gift.rank) {
        0 => -t * 26,
        1 => math.sin(angle * 2) * 20 * phase,
        2 => -phase * 43,
        3 => math.cos(angle * 2) * 24 * phase,
        _ => t * 18,
      };
      final location =
          center +
          Offset(
            math.cos(angle) * distance,
            math.sin(angle) * distance * (gift.rank == 1 ? .63 : .88) + lift,
          );
      final radius = 1.0 + (gift.rank * .28) + random.nextDouble() * 2.0;
      paint.color = (i % 3 == 0 ? _gold : tint).withValues(
        alpha: phase * (.5 + random.nextDouble() * .48),
      );
      if ((i + gift.id) % 3 == 0) {
        final shape = Path()
          ..moveTo(location.dx, location.dy - radius * 1.8)
          ..lineTo(location.dx + radius, location.dy)
          ..lineTo(location.dx, location.dy + radius * 1.8)
          ..lineTo(location.dx - radius, location.dy)
          ..close();
        canvas.drawPath(shape, paint);
      } else {
        canvas.drawCircle(location, radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GiftParticles oldDelegate) =>
      t != oldDelegate.t || gift.id != oldDelegate.gift.id;
}
