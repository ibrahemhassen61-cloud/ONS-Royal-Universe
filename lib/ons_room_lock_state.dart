/// Server-side design contract for protected voice rooms.
///
/// The actual backend must verify password hashes, issue signed room admission
/// grants and revoke voice/chat access when the room's lock revision changes.
/// This model is deterministic and contains no real credentials or networking.
class OnsRoomSession {
  final String memberId;
  final int admittedLockRevision;
  final bool invisible;
  const OnsRoomSession({
    required this.memberId,
    required this.admittedLockRevision,
    required this.invisible,
  });
}

class OnsRoomLockState {
  final bool passwordProtected;
  final int revision;
  const OnsRoomLockState({
    required this.passwordProtected,
    required this.revision,
  });

  /// Every password creation, change, or removal increments revision.
  OnsRoomLockState changePasswordProtection(bool protected) =>
      OnsRoomLockState(passwordProtected: protected, revision: revision + 1);

  bool mayAdmit({required bool passwordVerifiedForCurrentRevision}) =>
      !passwordProtected || passwordVerifiedForCurrentRevision;

  /// All previously admitted sessions are revoked when a lock is enabled or
  /// changed, irrespective of whether they were invisible.
  bool mustDisconnect(OnsRoomSession session) =>
      passwordProtected && session.admittedLockRevision != revision;

  List<OnsRoomSession> sessionsToDisconnect(Iterable<OnsRoomSession> sessions) =>
      List.unmodifiable(sessions.where(mustDisconnect));

  List<OnsRoomSession> visibleToOrdinaryMembers(
      Iterable<OnsRoomSession> sessions) =>
      List.unmodifiable(sessions.where((session) => !session.invisible));

  /// Owners and trusted moderators see all members, including invisible ones.
  List<OnsRoomSession> visibleToModerators(
      Iterable<OnsRoomSession> sessions) => List.unmodifiable(sessions);
}
