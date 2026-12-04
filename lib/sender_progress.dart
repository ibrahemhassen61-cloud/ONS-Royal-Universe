/// Permanent sender progression based on the face value of verified gifts sent.
/// This catalogue is a prototype: thresholds are configurable examples, not
/// approved production economy values. Never trust client-side gift totals.
class SenderTier {
  final String name;
  final String theme;
  const SenderTier(this.name, this.theme);
}

class SenderProgress {
  static const levelsPerTier = 7;
  static const roman = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII'];
  static const tiers = <SenderTier>[
    SenderTier('البرونزي', 'bronze'),
    SenderTier('الفضي', 'silver'),
    SenderTier('الذهبي', 'gold'),
    SenderTier('البلاتيني', 'platinum'),
    SenderTier('الماسي', 'diamond'),
    SenderTier('الماستر', 'master'),
    SenderTier('الأسطوري', 'legendary'),
  ];

  /// Cumulative gift diamonds needed for each level, including level zero.
  /// Strictly increasing so higher levels always take more verified gifts.
  static final List<int> thresholds = List<int>.unmodifiable(
    List<int>.generate(tiers.length * levelsPerTier,
      (index) => index == 0 ? 0 : 500 * index * (index + 1)),
  );

  static int levelFor(int totalVerifiedGiftDiamonds) {
    if (totalVerifiedGiftDiamonds < 0) {
      throw ArgumentError.value(totalVerifiedGiftDiamonds, 'totalVerifiedGiftDiamonds');
    }
    var result = 0;
    for (var i = 1; i < thresholds.length; i++) {
      if (totalVerifiedGiftDiamonds < thresholds[i]) break;
      result = i;
    }
    return result;
  }

  static int tierFor(int level) {
    RangeError.checkValueInInterval(level, 0, thresholds.length - 1, 'level');
    return level ~/ levelsPerTier;
  }

  static int sublevelFor(int level) {
    RangeError.checkValueInInterval(level, 0, thresholds.length - 1, 'level');
    return level % levelsPerTier;
  }

  static String titleFor(int level) =>
      '${tiers[tierFor(level)].name} ${roman[sublevelFor(level)]}';

  static int? nextThreshold(int level) {
    RangeError.checkValueInInterval(level, 0, thresholds.length - 1, 'level');
    return level + 1 == thresholds.length ? null : thresholds[level + 1];
  }

  /// Appearance entitlement is permanent after reaching the required level.
  static bool hasUnlocked({required int highestEarnedLevel, required int appearanceLevel}) {
    RangeError.checkValueInInterval(highestEarnedLevel, 0, thresholds.length - 1);
    RangeError.checkValueInInterval(appearanceLevel, 0, thresholds.length - 1);
    return appearanceLevel <= highestEarnedLevel;
  }
}
