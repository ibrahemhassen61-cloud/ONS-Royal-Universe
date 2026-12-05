import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ons/main.dart';
import 'package:ons/ons_visual_previews.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const roomId = 'ons_94f8c36c54a372ef';

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('host copies a code that opens the same room as a guest', (
    tester,
  ) async {
    String? clipboard;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        clipboard = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: RoomScreen(name: 'مجلس الاختبار', roomId: roomId, isOwner: true),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('copy-room-invite')));
    await tester.pumpAndSettle();
    expect(clipboard, 'ONS-94F8C36C54A372EF');

    await tester.pumpWidget(const OnsApp());
    await tester.pumpAndSettle();
    final join = find.text('دخول مجلس برمز');
    await tester.scrollUntilVisible(
      join,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(join);
    await tester.pumpAndSettle();

    final joinButton = find.widgetWithText(FilledButton, 'دخول كضيف');
    expect(tester.widget<FilledButton>(joinButton).onPressed, isNull);
    await tester.enterText(find.byType(TextField), clipboard!);
    await tester.pump();
    expect(tester.widget<FilledButton>(joinButton).onPressed, isNotNull);
    await tester.tap(joinButton);
    await tester.pumpAndSettle();

    final room = tester.widget<RoomScreen>(find.byType(RoomScreen));
    expect(room.roomId, roomId);
    expect(room.isOwner, isFalse);
    expect(find.byKey(const Key('copy-room-invite')), findsNothing);
  });

  testWidgets('owner mic settings load by room; guest does not inherit them', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'mic_count_$roomId': 12,
      'room_level_$roomId': 3,
      'lover_mic_$roomId': true,
    });
    await tester.pumpWidget(
      const MaterialApp(
        home: RoomScreen(
          key: ValueKey('host'),
          name: 'مجلس الاختبار',
          roomId: roomId,
          isOwner: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('12 مقاعد'), findsOneWidget);
    expect(find.text('مايك العشيق'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: RoomScreen(
          key: ValueKey('guest'),
          name: 'مجلس بالدعوة',
          roomId: roomId,
          isOwner: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('8 مقاعد'), findsOneWidget);
    expect(find.text('مايك العشيق'), findsNothing);
  });

  test('all three assets are bundled, valid six-frame WebP previews', () async {
    for (final preview in OnsVisualPreview.values) {
      final data = await rootBundle.load(preview.asset);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final codec = await ui.instantiateImageCodec(bytes);
      try {
        expect(codec.frameCount, 6, reason: preview.asset);
        final frame = await codec.getNextFrame();
        try {
          expect(frame.image.width, 512);
          expect(frame.image.height, 512);
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    }
  });
}
