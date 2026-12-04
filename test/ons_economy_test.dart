import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_economy.dart';

void main() {
  group('ONS gift economy', () {
    test('five million gift returns two million diamonds', () {
      expect(OnsEconomy.recipientRubies(5000000), 4000000);
      expect(OnsEconomy.convertibleDiamonds(4000000), 2000000);
      expect(OnsEconomy.nominalDiamondDifference(5000000), 3000000);
    });

    test('odd rubies preserve remainder', () {
      expect(OnsEconomy.convertibleDiamonds(5), 2);
      expect(OnsEconomy.consumedRubies(5), 4);
      expect(OnsEconomy.unconvertedRubies(5), 1);
    });

    test('small gifts never mint extra value', () {
      for (var gift = 0; gift < 1000; gift++) {
        final rubies = OnsEconomy.recipientRubies(gift);
        expect(OnsEconomy.convertibleDiamonds(rubies), lessThanOrEqualTo(gift));
      }
    });

    test('rejects negative amounts', () {
      expect(() => OnsEconomy.recipientRubies(-1), throwsArgumentError);
      expect(() => OnsEconomy.convertibleDiamonds(-1), throwsArgumentError);
    });

    test('monthly prize contains both currencies and cosmetics', () {
      final prize = OnsRewardCatalogue.exampleMonthly(
        OnsChallengeCategory.strongestFamily, 1);
      expect(prize.diamonds, 50000);
      expect(prize.rubies, 5000);
      expect(prize.durationDays, 30);
      expect(prize.frameId, contains('strongestFamily'));
    });
  });
}
