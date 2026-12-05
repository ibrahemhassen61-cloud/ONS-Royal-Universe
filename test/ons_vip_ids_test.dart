import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_vip_ids_screen.dart';
import 'package:ons/ons_noble_ids_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'VIP store uses the same one hundred reserved numbers as the server',
    () async {
      final catalogue = await loadOnsVipIds();
      expect(catalogue.length, 4);
      for (final group in catalogue) {
        expect(group.ids.length, 25);
      }
      final all = catalogue.expand((group) => group.ids).toList();
      expect(all.toSet().length, 100);
      expect(all, containsAll(['1111001', '1234567', '1234321']));
      expect(
        all.every((id) => RegExp(r'^1[0-4][0-9]{5}$').hasMatch(id)),
        isTrue,
      );
    },
  );

  test(
    'only Noble shows all ten equal-digit IDs including seven zeroes',
    () async {
      final noble = await loadOnsNobleIds();
      final vip = (await loadOnsVipIds()).expand((group) => group.ids).toSet();
      expect(noble.length, 10);
      expect(noble.first, '0000000');
      expect(noble.last, '9999999');
      expect(noble.any(vip.contains), isFalse);
    },
  );
}
