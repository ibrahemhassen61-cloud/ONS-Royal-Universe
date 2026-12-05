import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_room_invite.dart';

void main() {
  test('generated invitation round-trips to exactly the host room ID', () {
    final roomId = OnsRoomInvite.generate(random: Random(42));
    expect(roomId, matches(RegExp(r'^ons_[0-9a-f]{16}$')));
    final displayed = OnsRoomInvite.display(roomId);
    expect(OnsRoomInvite.parse('  $displayed\n'), roomId);
    expect(OnsRoomInvite.parse(displayed.toLowerCase()), roomId);
  });

  test('existing rooms retain the original provider ID', () {
    const original = 'ons_4f9f2cab';
    expect(OnsRoomInvite.legacyRoomId('hello'), original);
    expect(OnsRoomInvite.parse(OnsRoomInvite.display(original)), original);
    expect(OnsRoomInvite.parse('ONS-1'), 'ons_1');
  });

  test('invalid IDs, URLs and multi-line input are rejected', () {
    for (final value in [
      '',
      'test',
      'ons_abcdefgh',
      'ONS-123456789',
      'https://example.com/ONS-1',
      'ONS-1\nONS-2',
    ]) {
      expect(OnsRoomInvite.parse(value), isNull, reason: value);
    }
  });

  test('only approved guest microphone counts are accepted', () {
    for (final count in [4, 6, 8, 12]) {
      expect(OnsRoomInvite.validateMicCount(count), count);
    }
    for (final count in [null, -1, 0, 1, 7, 13]) {
      expect(OnsRoomInvite.validateMicCount(count), 8);
    }
  });
}
