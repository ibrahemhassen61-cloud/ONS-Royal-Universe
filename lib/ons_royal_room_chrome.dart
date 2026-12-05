import 'dart:math' as math;

import 'package:flutter/material.dart';

const _gold = Color(0xFFF4CF87);
const _ink = Color(0xFF10091A);
const _violet = Color(0xFFCCAAE6);
const _muted = Color(0xFFC7B7D2);

/// Room identity. The caller supplies the actual state instead of assumed counts.
class OnsRoyalRoomHeader extends StatelessWidget {
  const OnsRoyalRoomHeader({
    super.key,
    required this.name,
    required this.roleLabel,
    required this.level,
    required this.micCount,
  });

  final String name;
  final String roleLabel;
  final int level;
  final int micCount;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(22);
    return Semantics(
      header: true,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: shape,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF09040D).withValues(alpha: .65),
              blurRadius: 24,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: shape,
          child: Stack(
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        Color(0xFF402354),
                        Color(0xFF25132F),
                        Color(0xFF150D20),
                      ],
                    ),
                  ),
                  child: CustomPaint(painter: _RoyalGeometry()),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  borderRadius: shape,
                  border: Border.all(color: _gold.withValues(alpha: .38)),
                ),
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    const _RoyalCrest(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        textDirection: TextDirection.rtl,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              color: _gold,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              height: 1.18,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            roleLabel,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(color: _muted, fontSize: 11),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            textDirection: TextDirection.rtl,
                            spacing: 5,
                            runSpacing: 4,
                            children: [
                              _RoomTag(
                                icon: Icons.auto_awesome_outlined,
                                text: 'مستوى $level',
                              ),
                              _RoomTag(
                                icon: Icons.mic_none_rounded,
                                text: '$micCount للضيوف',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoyalCrest extends StatelessWidget {
  const _RoyalCrest();

  @override
  Widget build(BuildContext context) => Container(
    width: 62,
    height: 62,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: _gold.withValues(alpha: .52)),
      gradient: const RadialGradient(
        colors: [Color(0xFF734968), Color(0xFF241530), Color(0xFF190F22)],
      ),
    ),
    child: Center(
      child: Container(
        width: 47,
        height: 47,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: _gold.withValues(alpha: .45)),
        ),
        child: const Icon(Icons.castle_outlined, size: 27, color: _gold),
      ),
    ),
  );
}

class _RoomTag extends StatelessWidget {
  const _RoomTag({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _ink.withValues(alpha: .55),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _gold.withValues(alpha: .18)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      child: Row(
        textDirection: TextDirection.rtl,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: _gold),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: _gold, fontSize: 10)),
        ],
      ),
    ),
  );
}

class _RoyalGeometry extends CustomPainter {
  const _RoyalGeometry();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _gold.withValues(alpha: .12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7;
    final origin = Offset(size.width * .06, size.height * .51);
    for (final radius in [28.0, 43.0, 59.0, 77.0, 96.0]) {
      canvas.drawCircle(origin, radius, paint);
      final path = Path()
        ..moveTo(origin.dx, origin.dy - radius)
        ..lineTo(origin.dx + radius, origin.dy)
        ..lineTo(origin.dx, origin.dy + radius)
        ..lineTo(origin.dx - radius, origin.dy)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RoyalGeometry oldDelegate) => false;
}

/// A compact seat for the host, special mic or any empty/occupied guest seat.
/// The default is empty. Muting never implies a guest is present.
class OnsRoyalMicTile extends StatelessWidget {
  const OnsRoyalMicTile({
    super.key,
    required this.icon,
    required this.label,
    this.accent,
    this.occupied = false,
    this.muted = false,
    this.level,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color? accent;
  final bool occupied;
  final bool muted;
  final int? level;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = accent ?? (occupied ? _gold : _violet);
    final status = muted ? 'مكتوم' : (occupied ? 'مشغول' : 'متاح');
    final levelLabel = level != null && occupied ? '، مستوى $level' : '';
    return Semantics(
      button: onTap != null,
      label: '$label، $status$levelLabel',
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.hasBoundedWidth
                  ? constraints.maxWidth
                  : 76.0;
              final height = constraints.hasBoundedHeight
                  ? constraints.maxHeight
                  : 78.0;
              final fontScaler = MediaQuery.textScalerOf(context);
              final textSpace = fontScaler.scale(11) + 9;
              final size = math
                  .min(58.0, math.min(width - 9, height - textSpace))
                  .clamp(18.0, 58.0)
                  .toDouble();
              return Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: occupied
                                ? [color.withValues(alpha: .36), _ink]
                                : [const Color(0xFF362144), _ink],
                          ),
                          border: Border.all(
                            color: color.withValues(
                              alpha: occupied ? .85 : .40,
                            ),
                            width: occupied ? 1.6 : 1,
                          ),
                          boxShadow: occupied
                              ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: .21),
                                    blurRadius: 14,
                                  ),
                                ]
                              : null,
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(size * .1),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: color.withValues(alpha: .22),
                              ),
                            ),
                            child: Icon(
                              icon,
                              color: color.withValues(alpha: occupied ? 1 : .8),
                              size: size * .44,
                            ),
                          ),
                        ),
                      ),
                      if (level != null && occupied && size >= 42)
                        PositionedDirectional(
                          start: -2,
                          bottom: -2,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _ink,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: color),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              child: Text(
                                '$level',
                                style: TextStyle(
                                  color: color,
                                  fontSize: 9,
                                  height: 1,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (muted)
                        PositionedDirectional(
                          end: -2,
                          bottom: -2,
                          child: Container(
                            width: size * .31,
                            height: size * .31,
                            decoration: BoxDecoration(
                              color: const Color(0xFF45182B),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFFC96AD),
                              ),
                            ),
                            child: Icon(
                              Icons.mic_off_rounded,
                              color: const Color(0xFFFFC0CE),
                              size: size * .19,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: occupied ? color : _muted,
                      fontSize: 11,
                      height: 1,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class OnsRoyalRoomAction {
  const OnsRoyalRoomAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
}

/// Royal bottom tray. All actions are given by the room, not by a mock backend.
class OnsRoyalRoomDock extends StatelessWidget {
  const OnsRoyalRoomDock({
    super.key,
    required this.actions,
    required this.voiceLabel,
    required this.onVoice,
    this.footer,
    this.secondary,
  });

  final List<OnsRoyalRoomAction> actions;
  final String voiceLabel;
  final VoidCallback? onVoice;
  final String? footer;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF23152F), Color(0xFF130B1D)],
      ),
      border: Border(top: BorderSide(color: _gold.withValues(alpha: .27))),
    ),
    padding: const EdgeInsets.fromLTRB(12, 7, 12, 9),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (actions.isNotEmpty)
          Row(
            textDirection: TextDirection.rtl,
            children: [
              for (final action in actions)
                Expanded(child: _DockActionButton(action: action)),
            ],
          ),
        if (secondary != null) secondary!,
        const SizedBox(height: 5),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onVoice,
            style: FilledButton.styleFrom(
              backgroundColor: _gold,
              foregroundColor: const Color(0xFF241426),
              minimumSize: const Size(0, 43),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            icon: const Icon(Icons.headset_mic_outlined, size: 17),
            label: Text(voiceLabel, textAlign: TextAlign.center),
          ),
        ),
        if (footer != null) ...[
          const SizedBox(height: 2),
          Text(
            footer!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 10, height: 1.2),
          ),
        ],
      ],
    ),
  );
}

class _DockActionButton extends StatelessWidget {
  const _DockActionButton({required this.action});

  final OnsRoyalRoomAction action;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: action.onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 29,
            width: 29,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: _gold.withValues(alpha: .085),
              border: Border.all(color: _gold.withValues(alpha: .15)),
            ),
            child: Icon(action.icon, color: _gold, size: 16),
          ),
          const SizedBox(height: 4),
          Text(
            action.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: _muted, fontSize: 10),
          ),
        ],
      ),
    ),
  );
}
