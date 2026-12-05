import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_royal_wardrobe.dart';
import 'package:ons/ons_visual_previews.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('70 named frames and 70 named entrances, including the originals', () {
    final items = [...onsRoyalFrames, ...onsRoyalEntrances];
    expect(onsRoyalFrames, hasLength(70));
    expect(onsRoyalEntrances, hasLength(70));
    expect(items.map((item) => item.id).toSet(), hasLength(140));
    expect(items.map((item) => item.name).toSet(), hasLength(140));
    expect(onsRoyalFrames.where((item) => item.animated), hasLength(35));
    expect(onsRoyalEntrances.where((item) => item.animated), hasLength(70));
    expect(
      onsRoyalEntrances
          .where((item) => item.original != null)
          .map((item) => item.original),
      [OnsVisualPreview.carriage, OnsVisualPreview.dragonRider],
    );
  });

  testWidgets('frame can be applied and cleared from local preferences', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: OnsRoyalWardrobe()));
    await tester.pumpAndSettle();
    final item = onsRoyalFrames.first;
    await tester.tap(find.byKey(ValueKey(item.id)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('wardrobe-apply')));
    await tester.pumpAndSettle();
    expect(
      (await readOnsWardrobeSelection(OnsWardrobeTab.frames))?.id,
      item.id,
    );
    expect(await readOnsWardrobeSelection(OnsWardrobeTab.entrances), isNull);
    expect(find.text('اختيارك: ${item.name}'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey(item.id)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('wardrobe-apply')));
    await tester.pumpAndSettle();
    expect(await readOnsWardrobeSelection(OnsWardrobeTab.frames), isNull);
    expect(tester.takeException(), isNull);
  });
}
