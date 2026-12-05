import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ons/ons_royal_admin_preview.dart';

Finder _key(String name) => find.byKey(ValueKey('ons-admin-$name'));

Future<void> _openSection(WidgetTester tester, String name) async {
  final tabBar = find.byType(ListView).first;
  final tab = _key(name);
  for (
    var attempts = 0;
    attempts < 10 && tab.hitTestable().evaluate().isEmpty;
    attempts++
  ) {
    await tester.drag(tabBar, const Offset(145, 0));
    await tester.pumpAndSettle();
  }
  expect(tab.hitTestable(), findsOneWidget);
  await tester.tap(tab.hitTestable());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('local suspend and restore are confirmable and audited', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 650);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: OnsRoyalAdminPreview()));
    expect(find.text('إدارة العالم الملكي'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _openSection(tester, 'users');
    await tester.enterText(_key('search'), '1500000');
    await tester.pumpAndSettle();
    expect(find.text('ضيف الأُنس'), findsOneWidget);
    expect(find.text('زهرة الليل'), findsNothing);

    await tester.tap(_key('toggle-1500000'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(find.text('إيقاف تجريبي'), findsOneWidget);

    await tester.tap(_key('toggle-1500000'));
    await tester.pumpAndSettle();
    await tester.tap(_key('confirm'));
    await tester.pumpAndSettle();
    expect(find.text('موقوف تجريبيًا'), findsOneWidget);

    await tester.tap(_key('filter'));
    await tester.pumpAndSettle();
    expect(find.text('مفيش نتائج مطابقة.'), findsOneWidget);
    await tester.tap(_key('filter'));
    await tester.pumpAndSettle();
    await tester.tap(_key('toggle-1500000'));
    await tester.pumpAndSettle();
    await tester.tap(_key('confirm'));
    await tester.pumpAndSettle();
    expect(find.text('نشط'), findsOneWidget);

    await _openSection(tester, 'audit');
    expect(find.textContaining('استعادة تجريبية: ضيف الأُنس'), findsOneWidget);
    expect(find.textContaining('إيقاف تجريبي: ضيف الأُنس'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('only valid local gift edits are saved', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OnsRoyalAdminPreview()));
    await _openSection(tester, 'gifts');
    await tester.enterText(_key('search'), 'G01');
    await tester.pumpAndSettle();
    await tester.tap(find.text('السعر والمخزون'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, '0');
    await tester.tap(find.text('حفظ في المعاينة'));
    await tester.pumpAndSettle();
    expect(find.text('أدخل رقمًا بين 10 و5000000'), findsOneWidget);
    await tester.enterText(fields.first, '55');
    await tester.enterText(fields.last, '0');
    await tester.tap(find.text('حفظ في المعاينة'));
    await tester.pumpAndSettle();
    expect(find.text('55 ماسة · المخزون التجريبي: 0'), findsOneWidget);
  });
}
