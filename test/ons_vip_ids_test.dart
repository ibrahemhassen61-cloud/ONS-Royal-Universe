import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_vip_ids_screen.dart';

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
      expect(all, containsAll(['1111111', '1234567', '1234321']));
      expect(
        all.every((id) => RegExp(r'^1[0-4][0-9]{5}$').hasMatch(id)),
        isTrue,
      );
    },
  );
}
