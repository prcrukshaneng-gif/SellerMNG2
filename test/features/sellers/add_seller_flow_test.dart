import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sellermng2/app/app.dart';
import 'package:sellermng2/app/router.dart';

void main() {
  testWidgets('adding a seller assigns an ID and updates the list in memory', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/sellers');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Seller'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'New Test Seller');
    await tester.enterText(find.byType(TextFormField).at(1), 'Colombo');
    await tester.enterText(find.byType(TextFormField).at(2), '+94 77 123 4567');

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shop / kiosk').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Seller'));
    await tester.pumpAndSettle();

    expect(find.text('New Test Seller'), findsOneWidget);
    expect(find.text('New Test Seller added as SEL-0007.'), findsOneWidget);
  });
}
