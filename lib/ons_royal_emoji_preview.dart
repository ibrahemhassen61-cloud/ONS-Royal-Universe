import 'dart:math' as math;

import 'package:flutter/material.dart';

enum OnsRoyalEmojiAccess { free, seasonal, paid, vip, couples, friend, chest }

class OnsRoyalEmojiPack {
  const OnsRoyalEmojiPack(this.id, this.name, this.access, this._entries);
  final String id, name;
  final OnsRoyalEmojiAccess access;
  final String _entries;

  List<String> get entries => _entries.split('|');

  bool isUnlocked({
    bool vip = false,
    int couplesLevel = 0,
    int friendLevel = 0,
    int chestLevel = 0,
  }) => switch (access) {
    OnsRoyalEmojiAccess.free || OnsRoyalEmojiAccess.seasonal => true,
    OnsRoyalEmojiAccess.paid => false,
    OnsRoyalEmojiAccess.vip => vip,
    OnsRoyalEmojiAccess.couples => couplesLevel >= 12,
    OnsRoyalEmojiAccess.friend => friendLevel >= 12,
    OnsRoyalEmojiAccess.chest => chestLevel >= 12,
  };

  String get rule => switch (access) {
    OnsRoyalEmojiAccess.free => 'مجاني',
    OnsRoyalEmojiAccess.seasonal => 'معاينة رمضان والعيد',
    OnsRoyalEmojiAccess.paid => 'حزمة بالماس • الشراء غير متاح',
    OnsRoyalEmojiAccess.vip => 'اشتراك VIP نشط',
    OnsRoyalEmojiAccess.couples => 'يفتح عند مستوى كابلز 12',
    OnsRoyalEmojiAccess.friend => 'يفتح عند مستوى صديق صدوق 12',
    OnsRoyalEmojiAccess.chest => 'يفتح عند مستوى الصندوق 12',
  };
}

const onsRoyalEmojiPacks = [
  OnsRoyalEmojiPack(
    'hello',
    'تحيات أُنس',
    OnsRoyalEmojiAccess.free,
    'أهلاً 👋|صباح النور ☀️|مساء الورد 🌙|نورت ✨|مع السلامة 👋|تسلم 💐|شكراً 🙏|هاي فايف 🙌|حمد لله ع السلامة 💜|سلام حار 🤝|مبروك 🎉|البيت بيتك 🏠|سامحني 🤍|كل سنة وأنت طيب 🎂|يلا بينا 🚀|وصلت 🎈',
  ),
  OnsRoyalEmojiPack(
    'feels',
    'مشاعر أُنس',
    OnsRoyalEmojiAccess.free,
    'ضحكة من القلب 😂|فرحة كبيرة 🥳|مستغرب 😲|دمعة 😢|حضن 🤗|بوسة 😘|نعسان 😴|روش 😎|غضبان 😡|مكسوف 🙈|قلقان 😬|مش مصدق 😮|عيون حب 😍|دماغي طارت 🤯|ريح بالك 😌|مبسوط أوي 😄',
  ),
  OnsRoyalEmojiPack(
    'season',
    'رمضان والعيد',
    OnsRoyalEmojiAccess.seasonal,
    'رمضان كريم 🌙|فانوس أُنس 🏮|هلال رمضان ⭐|سحور 🍽️|إفطار 🌴|دعاء 🤲|ليلة القدر ✨|تمر وقهوة ☕|عيد مبارك 🎊|عيدية 🪙|كعك العيد 🍪|تكبيرات العيد 🕌',
  ),
  OnsRoyalEmojiPack(
    'royal1',
    'حكايات التنين',
    OnsRoyalEmojiAccess.paid,
    'نكتة الصالون 🤣|زئير الصبح 🐲|غطسة الثلج ❄️|رقصة السحابة ☁️|مقلب التنين 😜|رفرفة الجناح 🪶|قلعة من ورق 🏰|ضحكة الملك 👑|أطلق الشرارة 🔥|أسرع تنين ⚡',
  ),
  OnsRoyalEmojiPack(
    'royal2',
    'نبض ملكي',
    OnsRoyalEmojiAccess.paid,
    'رسالة مع الريح 💌|فرحة الحب 💓|قلوب طايرة 💞|وعد القمر 🌙|حضن دافي 🫂|وردة الشوق 🌹|بوسة الهوا 💋|عيون بتلمع ✨|رقصة حبيبين 💃|هديّة الورد 🎁',
  ),
  OnsRoyalEmojiPack(
    'royal3',
    'ليالي القصر',
    OnsRoyalEmojiAccess.paid,
    'حفلة القصر 🎉|مايك السلطان 🎙️|نبرة الدوق 🎷|مقطوعة ضحك 🎹|كمان الفجر 🎻|إيقاع الليل 🥁|حارس الإيقاع 🎧|رقصة العرش 🕺|مغني الشرفة 🎼|تصفيق الجماهير 👏',
  ),
  OnsRoyalEmojiPack(
    'royal4',
    'نجوم اللعب',
    OnsRoyalEmojiAccess.paid,
    'جولة فوز 🏆|ابدأ اللعب 🎮|حركة سرية 🗝️|علامة صح ✅|تحدي الملك ⚔️|درع الفريق 🛡️|كأس أُنس 🏅|نجمة التحدي 🌟|قفزة الحصان 🐎|لقطة النهاية 🎬',
  ),
  OnsRoyalEmojiPack(
    'royal5',
    'فوضى مرحة',
    OnsRoyalEmojiAccess.paid,
    'دهشة التنين 😱|ضحك للصبح 🤣|بوظة التنين 🍦|بوش في وش 😜|اهرب بسرعة 🏃|شبورة بنفسجية 🌫️|اختفاء مفاجئ 🫥|بالونة التنين 🎈|الفاصل الإعلاني 📺|حبة هزار 👀',
  ),
  OnsRoyalEmojiPack(
    'royal6',
    'سحر الممالك',
    OnsRoyalEmojiAccess.paid,
    'بلورة أُنس 🔮|سحر النجوم 🪄|رحلة الشهاب ☄️|توهج الليل 🌌|رقصة الشفق 💫|تنين البرق ⚡|عين الحظ 🧿|جوهرة القمر 💎|فراشة الضوء 🦋|عاصفة الذهب 🌪️',
  ),
  OnsRoyalEmojiPack(
    'royal7',
    'مواسم أُنس',
    OnsRoyalEmojiAccess.paid,
    'ثلجة بالتلج ☃️|صيف ع البحر 🌊|ربيع السلطان 🌸|خريف الديوان 🍁|مطر السهرة 🌧️|سلة الفراولة 🍓|فنجان المزاج ☕|شروق القصر 🌅|شاطئ الملوك 🏖️|شمس التنين 🌞',
  ),
  OnsRoyalEmojiPack(
    'vip',
    'VIP',
    OnsRoyalEmojiAccess.vip,
    'تحية التاج 👑|أمير الماس 💎|وسام ذهبي 🏅|تألق خاص ✨|شعلة VIP 🔥|موكب ملكي 🥁|توقيع السيد 🖋️|نجمة النجوم 🌟',
  ),
  OnsRoyalEmojiPack(
    'couples',
    'الكابلز',
    OnsRoyalEmojiAccess.couples,
    'قلبين مع بعض 💕|رقصة القمر 🌙|لحظة عهد 💍|ورد الحب 🌹|حضن بعد الغياب 🤗|أنت وأنا 🫶',
  ),
  OnsRoyalEmojiPack(
    'friend',
    'الصديق الصدوق',
    OnsRoyalEmojiAccess.friend,
    'صداقة العمر 🤝|ضحكة الصحاب 😆|فريق واحد 🎮|كأس الصداقة 🏆|كتف في كتف 🫂|حكاية صاحبي 📖',
  ),
  OnsRoyalEmojiPack(
    'chest',
    'الصندوق',
    OnsRoyalEmojiAccess.chest,
    'مفتاح الصندوق 🗝️|فتح الكنز 🪙|صندوق العيد 🎁|جوهرة سرية 💎|رسالة الكنز 📜|لمعة الكنز ✨',
  ),
];

List<OnsRoyalEmojiPack> visibleOnsRoyalEmojiPacks({bool vip = false}) =>
    onsRoyalEmojiPacks
        .where((pack) => vip || pack.access != OnsRoyalEmojiAccess.vip)
        .toList(growable: false);

const _ink = Color(0xFF15101E);
const _gold = Color(0xFFF6D18C);
const _purple = Color(0xFFC695FF);
const _rose = Color(0xFFF99EC3);

Future<void> showOnsRoyalEmojiPreview(
  BuildContext context, {
  bool vip = false,
  int couplesLevel = 0,
  int friendLevel = 0,
  int chestLevel = 0,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: _ink,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
  ),
  builder: (_) => SafeArea(
    child: FractionallySizedBox(
      heightFactor: .82,
      child: _EmojiDrawer(
        vip: vip,
        couplesLevel: couplesLevel,
        friendLevel: friendLevel,
        chestLevel: chestLevel,
      ),
    ),
  ),
);

class _EmojiDrawer extends StatefulWidget {
  const _EmojiDrawer({
    required this.vip,
    required this.couplesLevel,
    required this.friendLevel,
    required this.chestLevel,
  });
  final bool vip;
  final int couplesLevel, friendLevel, chestLevel;
  @override
  State<_EmojiDrawer> createState() => _EmojiDrawerState();
}

class _EmojiDrawerState extends State<_EmojiDrawer> {
  final _random = math.Random();
  String _packId = 'hello';
  int? _miniChoice;
  int _turn = 0;

  static const _colors = [
    ('بنفسجي', Color(0xFF9B63F0)),
    ('ذهبي', Color(0xFFF6CE76)),
    ('وردي', Color(0xFFF19CBC)),
    ('أزرق', Color(0xFF83B6F6)),
    ('أخضر', Color(0xFF80DCB7)),
    ('أحمر', Color(0xFFF58494)),
  ];

  @override
  Widget build(BuildContext context) {
    final packs = visibleOnsRoyalEmojiPacks(vip: widget.vip);
    final pack = packs.where((p) => p.id == _packId).firstOrNull;
    final unlocked =
        pack?.isUnlocked(
          vip: widget.vip,
          couplesLevel: widget.couplesLevel,
          friendLevel: widget.friendLevel,
          chestLevel: widget.chestLevel,
        ) ??
        true;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = (constraints.maxWidth / 84)
              .floor()
              .clamp(3, 7)
              .toInt();
          return CustomScrollView(
            slivers: [
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(18, 15, 18, 7),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تنانين أُنس',
                        style: TextStyle(
                          color: _gold,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'معاينة الإيموجي على جهازك • بدون إرسال أو شراء',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 5, 16, 7),
                  child: Row(
                    children: [
                      for (final item in packs) _chip(item.id, item.name),
                      _chip('dice', '🎲 النرد'),
                      _chip('wheel', '🎡 عجلة الألوان'),
                    ],
                  ),
                ),
              ),
              if (pack != null) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 5, 16, 9),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Icon(
                          unlocked ? Icons.auto_awesome : Icons.lock_outline,
                          size: 15,
                          color: _gold,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            pack.rule,
                            style: const TextStyle(color: _gold, fontSize: 12),
                          ),
                        ),
                        Text(
                          '${pack.entries.length} حركة',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                      mainAxisExtent: 89,
                    ),
                    itemCount: pack.entries.length,
                    itemBuilder: (context, index) {
                      final label = pack.entries[index];
                      final salt =
                          onsRoyalEmojiPacks.indexOf(pack) * 17 + index;
                      final tint = salt.isEven ? _purple : _rose;
                      return Semantics(
                        button: true,
                        enabled: unlocked,
                        label: label,
                        excludeSemantics: true,
                        child: Material(
                          color: const Color(0xFF251A30),
                          borderRadius: BorderRadius.circular(13),
                          child: InkWell(
                            onTap: !unlocked
                                ? null
                                : () => _previewEmoji(context, label, salt),
                            borderRadius: BorderRadius.circular(13),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Opacity(
                                  opacity: unlocked ? 1 : .52,
                                  child: _DragonFace(
                                    salt: salt,
                                    tone: tint,
                                    size: 45,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 9,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ] else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                  sliver: SliverToBoxAdapter(child: _miniGame()),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String id, String label) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 6),
    child: ChoiceChip(
      label: Text(label),
      selected: _packId == id,
      showCheckmark: false,
      selectedColor: const Color(0xFF4A2E56),
      labelStyle: TextStyle(color: _packId == id ? _gold : Colors.white70),
      onSelected: (_) => setState(() {
        _packId = id;
        _miniChoice = null;
        _turn = 0;
      }),
    ),
  );

  Widget _miniGame() {
    final dice = _packId == 'dice';
    final selection = _miniChoice;
    final selected = selection == null ? null : _colors[selection];
    final iconColor = dice ? _gold : selected?.$2 ?? _purple;
    final result = selection == null
        ? 'جاهز؟'
        : dice
        ? 'طلع لك ${selection + 1}'
        : 'وقفت على ${selected!.$1}';
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFF261A32),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: iconColor.withValues(alpha: .42)),
      ),
      child: Column(
        children: [
          Text(
            dice ? 'النرد الملكي' : 'عجلة الألوان',
            style: TextStyle(
              color: iconColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'لعب محلي للتسلية • بدون نقاط أو فلوس',
            style: TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            key: ValueKey('$_packId-$_turn'),
            tween: Tween(begin: 0, end: 1),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 480),
            builder: (context, phase, child) => Transform.rotate(
              angle: selection == null
                  ? 0
                  : (1 - phase) * (dice ? math.pi / 2 : math.pi * 3),
              child: child,
            ),
            child: Icon(
              dice ? Icons.casino : Icons.color_lens,
              color: iconColor,
              size: 58,
            ),
          ),
          const SizedBox(height: 9),
          Semantics(
            liveRegion: true,
            child: Text(result, style: const TextStyle(color: Colors.white)),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => setState(() {
              _miniChoice = _random.nextInt(6);
              _turn++;
            }),
            child: Text(dice ? 'ارمِ النرد' : 'لفّ العجلة'),
          ),
        ],
      ),
    );
  }
}

Future<void> _previewEmoji(BuildContext context, String label, int salt) =>
    showDialog<void>(
      context: context,
      builder: (_) => _EmojiReaction(label: label, salt: salt),
    );

class _EmojiReaction extends StatefulWidget {
  const _EmojiReaction({required this.label, required this.salt});
  final String label;
  final int salt;
  @override
  State<_EmojiReaction> createState() => _EmojiReactionState();
}

class _EmojiReactionState extends State<_EmojiReaction> {
  int _take = 0;
  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final tone = widget.salt.isEven ? _purple : _rose;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: _ink,
        title: Text(widget.label, style: TextStyle(color: tone)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              key: ValueKey(_take),
              tween: Tween(begin: 0, end: 1),
              duration: reduced
                  ? Duration.zero
                  : Duration(milliseconds: 900 + widget.salt % 6 * 90),
              builder: (context, p, child) {
                final w = math.sin(p * math.pi);
                final bounce = math.sin(p * math.pi * (2 + widget.salt % 3));
                return Transform.translate(
                  offset: Offset(
                    w * (widget.salt % 3 - 1) * 12,
                    -w * (12 + widget.salt % 18),
                  ),
                  child: Transform.rotate(
                    angle:
                        w *
                        (.09 + widget.salt % 5 * .04) *
                        (widget.salt.isEven ? 1 : -1),
                    child: Transform.scale(
                      scale: .9 + p * .1 + bounce * .075,
                      child: _DragonFace(
                        salt: widget.salt,
                        tone: tone,
                        size: 144,
                        phase: w,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            const Text(
              'معاينة محلية • مش بتتبعت للروم',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        actions: [
          if (!reduced)
            TextButton(
              onPressed: () => setState(() => _take++),
              child: const Text('إعادة الحركة'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }
}

class _DragonFace extends StatelessWidget {
  const _DragonFace({
    required this.salt,
    required this.tone,
    required this.size,
    this.phase = 0,
  });
  final int salt;
  final Color tone;
  final double size, phase;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _DragonFacePainter(salt, tone, phase),
  );
}

class _DragonFacePainter extends CustomPainter {
  const _DragonFacePainter(this.salt, this.tone, this.phase);
  final int salt;
  final Color tone;
  final double phase;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final shape = Paint()..color = tone;
    final shade = Paint()
      ..color = Color.lerp(tone, const Color(0xFF322048), .45)!;
    final ornament = Paint()..color = _gold;
    final eye = Paint()..color = _ink;
    final glint = Paint()..color = Colors.white;
    final sign = salt % 7;
    canvas.drawCircle(
      const Offset(50, 49),
      44,
      Paint()..color = tone.withValues(alpha: .085 + phase * .05),
    );
    canvas.drawPath(
      Path()
        ..moveTo(30, 40)
        ..quadraticBezierTo(19, 33, 13, 47)
        ..quadraticBezierTo(17, 64, 32, 60)
        ..close(),
      shade,
    );
    canvas.drawPath(
      Path()
        ..moveTo(70, 40)
        ..quadraticBezierTo(81, 33, 87, 47)
        ..quadraticBezierTo(83, 64, 68, 60)
        ..close(),
      shade,
    );
    canvas.drawPath(
      Path()
        ..moveTo(30, 35)
        ..lineTo(24, 14)
        ..quadraticBezierTo(40, 17, 43, 33)
        ..close(),
      ornament,
    );
    canvas.drawPath(
      Path()
        ..moveTo(70, 35)
        ..lineTo(76, 14)
        ..quadraticBezierTo(60, 17, 57, 33)
        ..close(),
      ornament,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(25, 28, 75, 78, const Radius.circular(22)),
      shape,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 62), width: 33, height: 21),
      Paint()..color = Color.lerp(tone, Colors.white, .33)!,
    );
    canvas.drawCircle(
      const Offset(30, 59),
      4.5,
      Paint()..color = _rose.withValues(alpha: .7),
    );
    canvas.drawCircle(
      const Offset(70, 59),
      4.5,
      Paint()..color = _rose.withValues(alpha: .7),
    );
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (final x in [40.0, 60.0]) {
      if (sign == 1 || sign == 4 || (sign == 6 && x < 50)) {
        canvas.drawPath(
          Path()
            ..moveTo(x - 4, 48)
            ..quadraticBezierTo(x, sign == 4 ? 51 : 41, x + 4, 48),
          line,
        );
      } else {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, 46),
            width: sign == 2 ? 8 : 6,
            height: sign == 2 ? 11 : 8,
          ),
          eye,
        );
        canvas.drawCircle(Offset(x + 1.1, 44.8), 1.13, glint);
        if (sign == 3)
          canvas.drawLine(Offset(x - 4, 39), Offset(x + 4, 41), line);
      }
    }
    if (sign == 2 || sign == 5) {
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(50, 64),
          width: 7,
          height: sign == 2 ? 10 : 5,
        ),
        eye,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(44, 63)
          ..quadraticBezierTo(50, sign == 3 ? 60 : 69, 56, 63),
        line,
      );
    }
    if (salt.isOdd) {
      canvas.drawPath(
        Path()
          ..moveTo(67, 28)
          ..lineTo(76, 24)
          ..lineTo(76, 32)
          ..close(),
        ornament,
      );
      canvas.drawPath(
        Path()
          ..moveTo(67, 28)
          ..lineTo(60, 23)
          ..lineTo(60, 32)
          ..close(),
        ornament,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(42, 29)
          ..lineTo(40, 20)
          ..lineTo(46, 24)
          ..lineTo(50, 18)
          ..lineTo(54, 24)
          ..lineTo(60, 20)
          ..lineTo(58, 29)
          ..close(),
        ornament,
      );
    }
    for (var i = 0; i < 3 + salt % 5; i++) {
      final angle = 2 * math.pi * i / (3 + salt % 5) + salt * .45 + phase * .7;
      final r = 38.0 + phase * 10;
      final at = Offset(50 + math.cos(angle) * r, 50 + math.sin(angle) * r);
      final k = 1.4 + phase * 1.9 + i % 2;
      canvas.drawPath(
        Path()
          ..moveTo(at.dx, at.dy - k)
          ..lineTo(at.dx + k, at.dy)
          ..lineTo(at.dx, at.dy + k)
          ..lineTo(at.dx - k, at.dy)
          ..close(),
        ornament,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DragonFacePainter old) =>
      old.salt != salt || old.tone != tone || old.phase != phase;
}
