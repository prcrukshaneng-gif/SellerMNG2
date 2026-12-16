import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sellermng2/app/app.dart';
import 'package:sellermng2/app/router.dart';

void main() {
  testWidgets('loads correct seller, draw totals, and date-specific forms', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 1600);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/sellers/SEL-0001');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();

    expect(find.text('Nimal Perera'), findsWidgets);
    expect(find.text('Seller ID: SEL-0001'), findsOneWidget);
    expect(find.text('Total Tickets (This Draw)'), findsOneWidget);
    expect(find.text('330'), findsWidgets);
    expect(find.text('LKR 12,000'), findsWidgets);
    expect(find.text('LKR -2,100'), findsWidgets);
    expect(find.text('LKR 1,000'), findsWidgets);
    expect(find.text('LKR 14,300'), findsOneWidget);
    expect(find.text('Bills / Proofs'), findsOneWidget);
    expect(find.text('Add Photo'), findsWidgets);

    await tester.tap(find.byTooltip('Next draw date'));
    await tester.pumpAndSettle();
    expect(find.text('330'), findsNothing);
    await tester.tap(find.byTooltip('Previous draw date'));
    await tester.pumpAndSettle();
    expect(find.text('330'), findsWidgets);

    await tester.tap(find.text('Today\nTickets'));
    await tester.pumpAndSettle();
    expect(find.text('Add Tickets (Issue to Seller)'), findsOneWidget);
    expect(find.text('Seller: Nimal Perera · SEL-0001'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Today\nMoney'));
    await tester.tap(find.text('Today\nMoney'));
    await tester.pumpAndSettle();
    expect(find.text('Receive Money (Cash Collection)'), findsOneWidget);
    expect(find.textContaining('Collection date'), findsWidgets);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    appRouter.go('/sellers/SEL-0002');
    await tester.pumpAndSettle();
    expect(find.text('Kumari Fernando'), findsWidgets);
    expect(find.text('Seller ID: SEL-0002'), findsOneWidget);
    expect(find.text('Nimal Perera'), findsNothing);
    expect(find.text('330'), findsNothing);
    expect(find.text('250'), findsWidgets);
  });

  testWidgets('unknown seller route does not show another seller data', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/sellers/SEL-9999');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();

    expect(find.text('Seller not found'), findsOneWidget);
    expect(find.text('Nimal Perera'), findsNothing);
    expect(find.text('Kumari Fernando'), findsNothing);
    expect(find.text('Back to Sellers'), findsOneWidget);
  });

  testWidgets('seller detail content adapts to a mobile viewport', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/sellers/SEL-0001');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();

    expect(find.text('Nimal Perera'), findsWidgets);
    expect(find.text('Total Tickets (This Draw)'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
