import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_royal_emoji_preview.dart';

void main() {
  test('140 named reactions in the requested pack structure', () {
    expect(onsRoyalEmojiPacks.expand((p) => p.entries), hasLength(140));
    expect(onsRoyalEmojiPacks.expand((p) => p.entries).toSet(), hasLength(140));
    final types = onsRoyalEmojiPacks.map((p) => p.access);
    expect(types.where((x) => x == OnsRoyalEmojiAccess.free), hasLength(2));
    expect(types.where((x) => x == OnsRoyalEmojiAccess.paid), hasLength(7));
    expect(types.where((x) => x == OnsRoyalEmojiAccess.seasonal), hasLength(1));
  });

  test('each relationship has an independent threshold, VIP is not listed', () {
    OnsRoyalEmojiPack get(String id) =>
        onsRoyalEmojiPacks.singleWhere((p) => p.id == id);
    expect(
      visibleOnsRoyalEmojiPacks().map((p) => p.id),
      isNot(contains('vip')),
    );
    expect(
      visibleOnsRoyalEmojiPacks(vip: true).map((p) => p.id),
      contains('vip'),
    );
    expect(get('vip').isUnlocked(), isFalse);
    expect(get('vip').isUnlocked(vip: true), isTrue);
    expect(
      get('couples').isUnlocked(couplesLevel: 11, friendLevel: 12),
      isFalse,
    );
    expect(get('couples').isUnlocked(couplesLevel: 12), isTrue);
    expect(get('friend').isUnlocked(couplesLevel: 12), isFalse);
    expect(get('friend').isUnlocked(friendLevel: 12), isTrue);
    expect(get('chest').isUnlocked(couplesLevel: 12, friendLevel: 12), isFalse);
    expect(get('chest').isUnlocked(chestLevel: 12), isTrue);
    expect(get('royal1').isUnlocked(vip: true), isFalse);
  });

  testWidgets('drawer opens a local reaction preview and replays', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => showOnsRoyalEmojiPreview(context),
                child: const Text('open drawer'),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('open drawer'));
    await tester.pumpAndSettle();
    expect(find.text('تنانين أُنس'), findsOneWidget);
    expect(find.text('VIP'), findsNothing);
    await tester.tap(find.text('أهلاً 👋'));
    await tester.pumpAndSettle();
    expect(find.text('معاينة محلية • مش بتتبعت للروم'), findsOneWidget);
    await tester.tap(find.text('إعادة الحركة'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });
}
