import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sellermng2/app/app.dart';
import 'package:sellermng2/app/router.dart';

void main() {
  testWidgets('draw report uses board formula and combined seller totals', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1780, 1250);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/reports');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();

    expect(find.text('Reports'), findsWidgets);
    expect(find.text('Draw Reconciliation'), findsWidgets);
    expect(find.text('Board Tickets Issued'), findsOneWidget);
    expect(find.text('1,300'), findsWidgets);
    expect(find.text('1,250'), findsWidgets);
    expect(find.text('+50'), findsWidgets);
    expect(find.textContaining('Cash Reconciliation'), findsNothing);
    expect(find.text('Ticket price'), findsNothing);
    expect(find.text('LKR 45,500'), findsWidgets);
    expect(find.text('LKR 49,000'), findsWidgets);
    expect(find.text('LKR -3,500'), findsWidgets);
    expect(find.text('Ticket Error (A − B)'), findsOneWidget);
    expect(find.text('Board Bills / Proofs'), findsOneWidget);
    expect(find.text('Nimal Perera'), findsNothing);
    expect(
      find.text('Reconciliation History (Latest Draw Dates)'),
      findsOneWidget,
    );
  });

  testWidgets('lottery type filters ticket reconciliation', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1650, 1150);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/reports');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daily Draw').last);
    await tester.pumpAndSettle();

    expect(find.text('1,050'), findsWidgets);
    expect(find.text('1,030'), findsWidgets);
    expect(find.text('+20'), findsWidgets);
    expect(find.text('LKR 36,750'), findsWidgets);
  });

  testWidgets('adding a Board receipt recalculates report without cash entry', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1650, 1150);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/reports');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('add-board-receipt')));
    await tester.pumpAndSettle();
    expect(find.text('Record Board Ticket Receipt'), findsOneWidget);
    expect(find.text('Board Cash'), findsNothing);
    await tester.enterText(find.byType(TextFormField).first, '100');
    await tester.tap(find.text('Save Board Receipt'));
    await tester.pumpAndSettle();

    expect(find.text('1,400'), findsWidgets);
    expect(find.text('LKR 49,000'), findsWidgets);
  });

  testWidgets('reports page is responsive on mobile', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/reports');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Board Bills / Proofs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
