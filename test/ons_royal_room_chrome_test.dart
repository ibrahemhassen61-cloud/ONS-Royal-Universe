import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_royal_room_chrome.dart';

Widget _frame(Widget child) => MaterialApp(
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      body: Center(child: SizedBox(width: 320, child: child)),
    ),
  ),
);

void main() {
  testWidgets('room header shows passed name, role, level and mic count', (
    tester,
  ) async {
    await tester.pumpWidget(
      _frame(
        const OnsRoyalRoomHeader(
          name: 'مجلس أُنس',
          roleLabel: 'معاينة محلية',
          level: 3,
          micCount: 8,
        ),
      ),
    );
    for (final label in ['مجلس أُنس', 'معاينة محلية', 'مستوى 3', '8 للضيوف']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('only explicitly muted seats get a mute badge', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _frame(
        const Wrap(
          children: [
            OnsRoyalMicTile(icon: Icons.mic_none_rounded, label: 'مقعد 1'),
            OnsRoyalMicTile(
              icon: Icons.person_rounded,
              label: 'الضيف',
              occupied: true,
              muted: true,
              level: 5,
            ),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('مقعد 1، متاح'), findsOneWidget);
    expect(find.bySemanticsLabel('الضيف، مكتوم، مستوى 5'), findsOneWidget);
    expect(find.byIcon(Icons.mic_off_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('dock forwards room actions and voice CTA', (tester) async {
    final tapped = <String>[];
    await tester.pumpWidget(
      _frame(
        OnsRoyalRoomDock(
          actions: [
            for (final label in ['موسيقى', 'هدايا', 'إيموجي', 'دردشة', 'إدارة'])
              OnsRoyalRoomAction(
                icon: Icons.star_rounded,
                label: label,
                onTap: () => tapped.add(label),
              ),
          ],
          voiceLabel: 'دخول بالصوت',
          onVoice: () => tapped.add('voice'),
          footer: 'التجربة محلية',
          secondary: const Text('الدخوليات'),
        ),
      ),
    );
    await tester.tap(find.text('هدايا'));
    await tester.tap(find.text('دخول بالصوت'));
    expect(tapped, ['هدايا', 'voice']);
    expect(find.text('التجربة محلية'), findsOneWidget);
    expect(find.text('الدخوليات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
