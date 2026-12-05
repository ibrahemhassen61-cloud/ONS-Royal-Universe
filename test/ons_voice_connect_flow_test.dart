import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ons/main.dart';
import 'package:ons/ons_voice_gateway.dart';

class _OfflineService implements OnsVoiceGateway {
  String? lastRoom;

  @override
  Future<OnsRemoteRoom> createRoom(String name) async =>
      throw StateError('not used');

  @override
  Future<OnsVoiceGrant> joinRoom(String id) async {
    lastRoom = id;
    throw const OnsVoiceError('room_unavailable');
  }
}

void main() {
  testWidgets(
    'connected voice calls the server and never falls back to manual tokens',
    (tester) async {
      final gateway = _OfflineService();
      const id = 'ons_0102030405060708';
      await tester.pumpWidget(
        MaterialApp(
          home: RoomScreen(
            name: 'مجلس',
            roomId: id,
            isOwner: false,
            voice: gateway,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('دخول بالصوت'));
      await tester.pumpAndSettle();
      expect(gateway.lastRoom, id);
      expect(find.text('المجلس غير متاح. تأكد من رمز الدعوة.'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    },
  );
}
