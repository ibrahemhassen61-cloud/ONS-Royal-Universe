/// ONS economy rules. Prototype calculation layer only.
///
/// Production balances and gift transfers MUST be performed atomically on a
/// trusted server with authenticated identities, idempotency keys, audit logs,
/// payment verification and fraud controls. Never trust client-side balances.
class OnsEconomy {
  OnsEconomy._();

  /// A gift's recipient receives 80 ruby units for every 100 diamonds spent.
  /// Each two rubies can be converted into one diamond, returning 40% of the
  /// original gift face value as in-app spending currency.
  static const int rubyNumerator = 4;
  static const int rubyDenominator = 5;
  static const int rubiesPerDiamond = 2;

  static int recipientRubies(int giftDiamonds) {
    if (giftDiamonds < 0) {
      throw ArgumentError.value(giftDiamonds, 'giftDiamonds', 'Must be nonnegative');
    }
    return (giftDiamonds ~/ rubyDenominator) * rubyNumerator +
        ((giftDiamonds % rubyDenominator) * rubyNumerator) ~/
            rubyDenominator;
  }

  static int convertibleDiamonds(int rubies) {
    if (rubies < 0) {
      throw ArgumentError.value(rubies, 'rubies', 'Must be nonnegative');
    }
    return rubies ~/ rubiesPerDiamond;
  }

  /// Only even ruby amounts can be exchanged; odd remainder stays in wallet.
  static int consumedRubies(int rubies) =>
      convertibleDiamonds(rubies) * rubiesPerDiamond;

  static int unconvertedRubies(int rubies) =>
      rubies - consumedRubies(rubies);

  /// This is NOT profit: payment fees, taxes, infrastructure, rewards and
  /// refunds are excluded.
  static int nominalDiamondDifference(int giftDiamonds) =>
      giftDiamonds - convertibleDiamonds(recipientRubies(giftDiamonds));
}

enum OnsChallengeCategory {
  strongestFamily,
  topSupporter,
  mostPopular,
  topRecharge,
  bestRoom,
  bestHost,
  bestAgency,
  giftReceiver,
  gamesChampion,
}

enum OnsChallengePeriod { weekly, monthly }

class OnsChallengeReward {
  const OnsChallengeReward({
    required this.category,
    required this.period,
    required this.place,
    required this.diamonds,
    required this.rubies,
    required this.frameId,
    required this.entryEffectId,
    required this.durationDays,
  });

  final OnsChallengeCategory category;
  final OnsChallengePeriod period;
  final int place;
  final int diamonds;
  final int rubies;
  final String frameId;
  final String entryEffectId;
  final int durationDays;
}

/// Illustration only: prizes must be budgeted and awarded by server-side
/// settlement after fraud checks; never by client-side leaderboard values.
class OnsRewardCatalogue {
  static OnsChallengeReward exampleMonthly(
    OnsChallengeCategory category,
    int place,
  ) {
    if (place < 1 || place > 3) {
      throw ArgumentError.value(place, 'place', 'Must be 1, 2 or 3');
    }
    const diamonds = [50000, 25000, 10000];
    const rubies = [5000, 2500, 1000];
    const days = [30, 15, 7];
    return OnsChallengeReward(
      category: category,
      period: OnsChallengePeriod.monthly,
      place: place,
      diamonds: diamonds[place - 1],
      rubies: rubies[place - 1],
      frameId: 'royal_${category.name}_place_$place',
      entryEffectId: 'royal_entry_${category.name}_place_$place',
      durationDays: days[place - 1],
    );
  }
}
