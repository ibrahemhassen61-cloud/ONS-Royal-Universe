import 'package:flutter_test/flutter_test.dart';
import 'package:ons/sender_progress.dart';

void main() {
  test('each sender tier has seven Roman-numeral sublevels', () {
    expect(SenderProgress.levelsPerTier, 7);
    expect(SenderProgress.roman, ['I','II','III','IV','V','VI','VII']);
    expect(SenderProgress.thresholds.length, SenderProgress.tiers.length * 7);
    expect(SenderProgress.titleFor(0), 'البرونزي I');
    expect(SenderProgress.titleFor(6), 'البرونزي VII');
    expect(SenderProgress.titleFor(7), 'الفضي I');
    expect(SenderProgress.titleFor(SenderProgress.thresholds.length - 1), 'الأسطوري VII');
  });

  test('verified gifts only move progress upwards', () {
    for (var i = 1; i < SenderProgress.thresholds.length; i++) {
      expect(SenderProgress.thresholds[i], greaterThan(SenderProgress.thresholds[i - 1]));
      expect(SenderProgress.levelFor(SenderProgress.thresholds[i] - 1), i - 1);
      expect(SenderProgress.levelFor(SenderProgress.thresholds[i]), i);
    }
  });

  test('permanent appearances remain unlocked after promotion', () {
    expect(SenderProgress.hasUnlocked(highestEarnedLevel: 17, appearanceLevel: 2), isTrue);
    expect(SenderProgress.hasUnlocked(highestEarnedLevel: 17, appearanceLevel: 18), isFalse);
    expect(SenderProgress.nextThreshold(SenderProgress.thresholds.length - 1), isNull);
    expect(() => SenderProgress.levelFor(-1), throwsArgumentError);
  });
}
