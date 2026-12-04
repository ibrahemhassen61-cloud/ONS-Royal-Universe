import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_noble_policy.dart';

void main() {
  test('six noble ranks unlock exactly three additional features each', () {
    expect(OnsNoblePolicy.ranks.length, 6);
    expect(OnsNoblePolicy.features.length, 18);
    for (var rank = 0; rank < 6; rank++) {
      expect(OnsNoblePolicy.unlockedFeatures(rank).length, (rank + 1) * 3);
    }
  });
  test('invisibility requires active highest noble rank', () {
    expect(OnsNoblePolicy.canUseInvisible(rank: 4, active: true), false);
    expect(OnsNoblePolicy.canUseInvisible(rank: 5, active: false), false);
    expect(OnsNoblePolicy.canUseInvisible(rank: 5, active: true), true);
  });
  test('password lock cannot be bypassed by invisible status', () {
    expect(OnsRoomAccessPolicy.canEnter(
      passwordProtected: true, validPassword: false), false);
    expect(OnsRoomAccessPolicy.mustRemoveSession(
      passwordProtected: true, verifiedCurrentPasswordRevision: false), true);
    expect(OnsRoomAccessPolicy.mustRemoveSession(
      passwordProtected: true, verifiedCurrentPasswordRevision: true), false);
  });
  test('moderators see invisible members', () {
    expect(OnsRoomAccessPolicy.showInMemberList(
      invisibleEnabled: true, isModeratorViewer: false), false);
    expect(OnsRoomAccessPolicy.showInMemberList(
      invisibleEnabled: true, isModeratorViewer: true), true);
  });
}
