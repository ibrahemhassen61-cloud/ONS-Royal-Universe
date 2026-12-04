import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_profile_visit_policy.dart';

void main() {
  test('visitor history requires active noble subscription', () {
    expect(OnsProfileVisitPolicy.canViewVisitorIdentities(
      nobleRank: 0, subscriptionActive: true), true);
    expect(OnsProfileVisitPolicy.canViewVisitorIdentities(
      nobleRank: 5, subscriptionActive: false), false);
  });
  test('self visits, blocked users and opt-out are excluded', () {
    expect(OnsProfileVisitPolicy.shouldRecordVisit(
      authenticatedVisitor: true, isOwnProfile: false,
      visitorAllowsHistory: true, blockedEitherWay: false), true);
    expect(OnsProfileVisitPolicy.shouldRecordVisit(
      authenticatedVisitor: true, isOwnProfile: true,
      visitorAllowsHistory: true, blockedEitherWay: false), false);
    expect(OnsProfileVisitPolicy.shouldRecordVisit(
      authenticatedVisitor: true, isOwnProfile: false,
      visitorAllowsHistory: false, blockedEitherWay: false), false);
    expect(OnsProfileVisitPolicy.shouldRecordVisit(
      authenticatedVisitor: true, isOwnProfile: false,
      visitorAllowsHistory: true, blockedEitherWay: true), false);
  });
  test('identity visibility requires owner, consent, no block, entitlement', () {
    expect(OnsProfileVisitPolicy.canRevealVisitor(
      viewerOwnsProfile: true, visitorAllowsHistory: true,
      blockedEitherWay: false, viewerHasEntitlement: true), true);
    expect(OnsProfileVisitPolicy.canRevealVisitor(
      viewerOwnsProfile: false, visitorAllowsHistory: true,
      blockedEitherWay: false, viewerHasEntitlement: true), false);
  });
}
