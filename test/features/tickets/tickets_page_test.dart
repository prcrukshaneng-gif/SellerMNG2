import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sellermng2/app/app.dart';
import 'package:sellermng2/app/router.dart';
import 'package:sellermng2/features/tickets/application/ticket_report_service.dart';
import 'package:sellermng2/features/tickets/presentation/tickets_page.dart';

void main() {
  testWidgets('tickets report totals, search, navigation, and date persist', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1600, 1200);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/tickets');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(TicketsPage)),
    );
    container
        .read(ticketDrawDateProvider.notifier)
        .setDate(DateTime(2026, 12, 13));
    await tester.pumpAndSettle();

    expect(find.text('Tickets'), findsWidgets);
    expect(find.text('1,250'), findsWidgets);
    expect(find.text('LKR 49,000'), findsWidgets);
    expect(find.text('LKR -11,500'), findsWidgets);
    expect(find.text('50'), findsWidgets);
    expect(find.text('330'), findsWidgets);
    expect(find.text('Nimal Perera'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Nimal');
    await tester.pumpAndSettle();
    expect(find.text('Kumari Fernando'), findsNothing);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('330'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('ticket-seller-SEL-0001')));
    await tester.pumpAndSettle();
    expect(find.text('Seller ID: SEL-0001'), findsOneWidget);
    expect(find.text('Nimal Perera'), findsWidgets);

    await tester.tap(find.byTooltip('Back to Sellers'));
    await tester.pumpAndSettle();
    expect(
      find.text('Seller Ticket Summary - Draw Date: 13/12/2026'),
      findsOneWidget,
    );
    expect(find.text('Nimal Perera'), findsOneWidget);
    expect(find.text('Kumari Fernando'), findsNothing);
  });

  testWidgets('add ticket issue reuses seller form and preselects draw date', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 1000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/tickets');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TicketsPage)),
    );
    container
        .read(ticketDrawDateProvider.notifier)
        .setDate(DateTime(2026, 12, 13));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Ticket Issue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nimal Perera').last);
    await tester.pumpAndSettle();

    expect(find.text('Add Tickets (Issue to Seller)'), findsOneWidget);
    expect(find.textContaining('Nimal Perera'), findsWidgets);
    expect(find.textContaining('13/12/2026'), findsWidgets);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });

  testWidgets('tickets page adapts to mobile', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/tickets');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Total Tickets'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
