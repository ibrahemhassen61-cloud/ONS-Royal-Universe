import 'dart:math' as math;

import 'package:flutter/material.dart';

const _gold = Color(0xffffd68d);

final class OnsRoyalPalettes {
  static const colors = <Color>[
    Color(0xff753ba0),
    Color(0xff165b72),
    Color(0xff9e3a68),
    Color(0xffa75232),
    Color(0xff28586f),
    Color(0xff593297),
    Color(0xff91662e),
    Color(0xff265755),
    Color(0xff6c354c),
    Color(0xff3d4a8d),
    Color(0xff7a3442),
    Color(0xff4c6146),
    Color(0xff605782),
    Color(0xff84426f),
    Color(0xff335f98),
    Color(0xff8b575a),
    Color(0xff536237),
    Color(0xff5b305f),
    Color(0xff5a6280),
    Color(0xff88704e),
    Color(0xff496b67),
  ];
  static const labels = <String>[
    'العرش البنفسجي',
    'موجة الليل',
    'ورد الجوري',
    'جمر القصر',
    'ليل الياقوت',
    'مجرة أُنس',
    'قاعة الذهب',
    'حدائق الزمرد',
    'ستار مخملي',
    'شفق أزرق',
    'ورد ملكي',
    'واحة خضراء',
    'ليل فضي',
    'نبض بنفسجي',
    'بحر النجوم',
    'غروب وردي',
    'الحديقة الملكية',
    'ظل التنين',
    '🇪🇬 ليل النيل',
    '🇸🇦 رمال ذهبية',
    '🇭🇰 جزيرة اليشم',
  ];
  static int normalize(int index) =>
      index >= 0 && index < colors.length ? index : 0;
  static String keyFor(String id) => 'ons_room_theme_$id';
  static LinearGradient gradient(int index) {
    final color = colors[normalize(index)];
    return LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [
        color,
        Color.lerp(color, const Color(0xff0d0615), .64)!,
        const Color(0xff0d0615),
      ],
    );
  }
}

class OnsTrendRoom {
  const OnsTrendRoom({
    required this.id,
    required this.name,
    required this.action,
    this.members,
    this.giftDiamonds,
    this.theme = 0,
  });
  final String id, name;
  final int? members, giftDiamonds;
  final int theme;
  final VoidCallback action;
  // A reproducible preview score; production must supply verified live metrics.
  double get score => (members ?? 0) + 9 * math.log(1 + (giftDiamonds ?? 0));
}

class OnsRoyalTrend extends StatelessWidget {
  const OnsRoyalTrend({super.key, required this.rooms});
  final List<OnsTrendRoom> rooms;
  static List<OnsTrendRoom> ranked(List<OnsTrendRoom> rooms) {
    final result = [...rooms];
    result.sort((a, b) {
      final score = b.score.compareTo(a.score);
      return score != 0 ? score : a.id.compareTo(b.id);
    });
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final list = ranked(rooms);
    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('لسه مفيش مجالس محفوظة هنا.', textAlign: TextAlign.center),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 10.0;
        final large = (box.maxWidth - gap) * .66;
        final small = (box.maxWidth - large - gap);
        final rest = (box.maxWidth - gap * 2) / 3;
        Widget square(int index, double side) => SizedBox.square(
          dimension: side,
          child: _TrendCard(room: list[index], first: index == 0),
        );
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              if (list.length == 1)
                Center(child: square(0, large))
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    square(0, large),
                    const SizedBox(width: gap),
                    Column(
                      children: [
                        square(1, small),
                        if (list.length > 2) ...[
                          const SizedBox(height: gap),
                          square(2, small),
                        ],
                      ],
                    ),
                  ],
                ),
              if (list.length > 3) ...[
                const SizedBox(height: gap),
                Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (var i = 3; i < list.length; i++) square(i, rest),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.room, required this.first});
  final OnsTrendRoom room;
  final bool first;
  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(first ? 24 : 17),
      side: BorderSide(color: _gold.withValues(alpha: first ? .76 : .30)),
    );
    return Semantics(
      button: true,
      onTap: room.action,
      label: room.members == null
          ? room.name
          : '${room.name}، ${room.members} مشارك في المعاينة',
      child: ExcludeSemantics(
        child: Tooltip(
          message: room.name,
          child: Material(
            color: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            shape: shape,
            child: Ink(
              decoration: BoxDecoration(
                gradient: OnsRoyalPalettes.gradient(room.theme),
              ),
              child: InkWell(
                key: ValueKey('trend-${room.id}'),
                onTap: room.action,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(painter: _PalaceEtching(room.theme, first)),
                    Center(
                      child: Icon(
                        const [
                          Icons.castle_outlined,
                          Icons.nights_stay_outlined,
                          Icons.auto_awesome,
                          Icons.landscape_outlined,
                          Icons.graphic_eq,
                        ][room.theme % 5],
                        size: first ? 70 : 34,
                        color: _gold.withValues(alpha: .90),
                      ),
                    ),
                    Positioned(
                      bottom: first ? 13 : 7,
                      right: first ? 13 : 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xd9140c1d),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.people_alt_outlined,
                              color: _gold,
                              size: 13,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              room.members?.toString() ?? '—',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PalaceEtching extends CustomPainter {
  const _PalaceEtching(this.seed, this.first);
  final int seed;
  final bool first;
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _gold.withValues(alpha: .24);
    final c = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < 4; i++) {
      final r = size.shortestSide * (.24 + i * .062);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate((i.isEven ? 1 : -1) * math.pi / 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: r * 1.65,
            height: r * 1.65,
          ),
          const Radius.circular(13),
        ),
        stroke,
      );
      canvas.restore();
    }
    final rand = math.Random(seed + 17);
    final dot = Paint()..color = _gold.withValues(alpha: .36);
    for (var i = 0; i < (first ? 40 : 17); i++) {
      canvas.drawCircle(
        Offset(rand.nextDouble() * size.width, rand.nextDouble() * size.height),
        .45 + rand.nextDouble() * 1.25,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PalaceEtching old) =>
      old.seed != seed || old.first != first;
}
