import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_royal_trend.dart';
import 'package:ons/ons_room_local_chat.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'ranked preview shows square cards; first is larger and tappable',
    (tester) async {
      String? selected;
      final rooms = [
        OnsTrendRoom(
          id: 'quiet',
          name: 'مجلس هادي',
          members: 25,
          giftDiamonds: 1,
          theme: 1,
          action: () => selected = 'quiet',
        ),
        OnsTrendRoom(
          id: 'gold',
          name: 'مجلس دهبي',
          members: 18,
          giftDiamonds: 90000,
          theme: 4,
          action: () => selected = 'gold',
        ),
        OnsTrendRoom(
          id: 'local',
          name: 'مجلس محفوظ',
          theme: 5,
          action: () => selected = 'local',
        ),
      ];
      expect(OnsRoyalTrend.ranked(rooms).first.id, 'gold');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(width: 320, child: OnsRoyalTrend(rooms: rooms)),
            ),
          ),
        ),
      );
      final featured = find.byKey(const ValueKey('trend-gold'));
      final other = find.byKey(const ValueKey('trend-quiet'));
      final a = tester.getSize(featured);
      final b = tester.getSize(other);
      expect(a.width, a.height);
      expect(b.width, b.height);
      expect(a.width, greaterThan(b.width));
      expect(find.text('مجلس دهبي'), findsNothing);
      expect(find.text('18'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      await tester.tap(featured);
      expect(selected, 'gold');
      expect(tester.takeException(), isNull);
    },
  );

  test('room palettes have 21 labels and corrupt saved input falls back', () {
    expect(OnsRoyalPalettes.colors, hasLength(21));
    expect(OnsRoyalPalettes.labels.toSet(), hasLength(21));
    expect(OnsRoyalPalettes.normalize(-1), 0);
    expect(OnsRoyalPalettes.normalize(21), 0);
  });

  testWidgets('room sandbox persists its own text', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (ctx) => TextButton(
              onPressed: () => showOnsRoomLocalChat(ctx, 'test-room'),
              child: const Text('افتح'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'رسالة محلية');
    await tester.tap(find.byTooltip('حفظ رسالة تجريبية'));
    await tester.pumpAndSettle();
    expect(find.text('رسالة محلية'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('ons_local_chat_v1_test-room'), ['رسالة محلية']);
    expect(tester.takeException(), isNull);
  });
}
