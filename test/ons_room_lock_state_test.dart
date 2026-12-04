import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_room_lock_state.dart';

void main() {
  const ordinary = OnsRoomSession(
    memberId: 'ordinary', admittedLockRevision: 0, invisible: false);
  const invisible = OnsRoomSession(
    memberId: 'invisible', admittedLockRevision: 0, invisible: true);

  test('enabling password evicts all prior members, even invisible', () {
    const open = OnsRoomLockState(passwordProtected: false, revision: 0);
    final locked = open.changePasswordProtection(true);
    expect(locked.revision, 1);
    expect(locked.sessionsToDisconnect([ordinary, invisible]).length, 2);
    expect(locked.mayAdmit(passwordVerifiedForCurrentRevision: false), false);
    expect(locked.mayAdmit(passwordVerifiedForCurrentRevision: true), true);
  });

  test('newly verified member remains until next password revision', () {
    const locked = OnsRoomLockState(passwordProtected: true, revision: 1);
    const admitted = OnsRoomSession(
      memberId: 'verified', admittedLockRevision: 1, invisible: true);
    expect(locked.mustDisconnect(admitted), false);
    expect(locked.changePasswordProtection(true).mustDisconnect(admitted), true);
  });

  test('invisible members are hidden from ordinary users, not moderators', () {
    const room = OnsRoomLockState(passwordProtected: false, revision: 0);
    expect(room.visibleToOrdinaryMembers([ordinary, invisible]).length, 1);
    expect(room.visibleToModerators([ordinary, invisible]).length, 2);
  });

  test('removing password permits admission without verification', () {
    const locked = OnsRoomLockState(passwordProtected: true, revision: 1);
    final open = locked.changePasswordProtection(false);
    expect(open.mayAdmit(passwordVerifiedForCurrentRevision: false), true);
    expect(open.sessionsToDisconnect([ordinary, invisible]), isEmpty);
  });
}
