/// Visitor visibility rules. The backend must authenticate visitors and
/// enforce opt-out, blocking, retention and authorization server-side.
class OnsProfileVisitPolicy {
  static bool canViewVisitorIdentities({
    required int nobleRank,
    required bool subscriptionActive,
  }) => subscriptionActive && nobleRank >= 0 && nobleRank < 6;

  static bool shouldRecordVisit({
    required bool authenticatedVisitor,
    required bool isOwnProfile,
    required bool visitorAllowsHistory,
    required bool blockedEitherWay,
  }) => authenticatedVisitor && !isOwnProfile &&
      visitorAllowsHistory && !blockedEitherWay;

  static bool canRevealVisitor({
    required bool viewerOwnsProfile,
    required bool visitorAllowsHistory,
    required bool blockedEitherWay,
    required bool viewerHasEntitlement,
  }) => viewerOwnsProfile && viewerHasEntitlement &&
      visitorAllowsHistory && !blockedEitherWay;
}
