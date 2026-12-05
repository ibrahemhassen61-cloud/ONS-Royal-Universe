import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_royal_gifts.dart';

void main() {
  test('catalog has 160 distinct named gifts and all five price tiers', () {
    final gifts = onsRoyalGiftCatalog;
    expect(gifts, hasLength(160));
    expect(gifts.map((e) => e.name).toSet(), hasLength(160));
    expect(gifts.map((e) => e.id).toSet(), hasLength(160));
    expect(gifts.map((e) => e.price).toSet(), hasLength(160));
    expect(gifts.first.price, 10);
    expect(gifts.last.price, 5000000);
    expect(gifts.last.name, 'قلعة التنين');
    for (var i = 0; i < 5; i++) {
      expect(gifts.where((e) => e.rank == i), hasLength(32));
    }
  });

  testWidgets('shop opens a local animated preview and can replay', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: OnsRoyalGiftsPage())),
    );
    await tester.tap(find.text('وردة المخمل'));
    await tester.pumpAndSettle();
    expect(
      find.text('معاينة محلية للحركة فقط، بدون إرسال أو خصم.'),
      findsOneWidget,
    );
    expect(find.text('إعادة الحركة'), findsOneWidget);
    await tester.tap(find.text('إعادة الحركة'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'room opens the shared gift catalog and supports tier selection',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showOnsRoyalRoomGifts(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('هدايا المجلس'), findsOneWidget);
      await tester.tap(find.text('الود'));
      await tester.pumpAndSettle();
      expect(find.text('32 هدية • اضغط لمشاهدة الحركة'), findsOneWidget);
    },
  );
}
