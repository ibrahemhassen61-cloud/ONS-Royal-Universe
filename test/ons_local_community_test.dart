import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_local_community.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('local community saves posts and event favorites', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: OnsLocalCommunity()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اكتب منشور'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'رسالة للمنتدى التجريبي');
    await tester.tap(find.text('حفظ على الجهاز'));
    await tester.pumpAndSettle();
    expect(find.text('رسالة للمنتدى التجريبي'), findsOneWidget);
    await tester.tap(find.byTooltip('إعجاب'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('إلغاء الإعجاب'), findsOneWidget);
    await tester.tap(find.text('الفعاليات'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ons-event-family')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('إزالة من المفضلة'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ons_demo_community_v1'), contains('family'));
    expect(tester.takeException(), isNull);
  });
}
