import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sellermng2/app/app.dart';
import 'package:sellermng2/app/router.dart';
import 'package:sellermng2/features/collections/application/collection_report_service.dart';
import 'package:sellermng2/features/collections/presentation/cash_collections_page.dart';
import 'package:sellermng2/features/sellers/application/seller_providers.dart';

void main() {
  testWidgets('summary, search, detail view, and seller profile navigation', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1600, 1200);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/collections');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CashCollectionsPage)),
    );
    container
        .read(collectionDateProvider.notifier)
        .setDate(DateTime(2026, 12, 15));
    await tester.pumpAndSettle();

    expect(find.text('Cash Collections'), findsWidgets);
    expect(find.text('LKR 49,000'), findsOneWidget);
    expect(find.text('LKR 24,000'), findsWidgets);
    expect(find.text('Sellers Collected'), findsOneWidget);
    expect(find.text('Collection Count'), findsOneWidget);
    expect(find.text('6'), findsWidgets);
    expect(find.text('Nimal Perera'), findsOneWidget);
    expect(find.text('Payment Method'), findsNothing);
    expect(find.text('Reference Number'), findsNothing);

    await tester.ensureVisible(find.byTooltip('View collection').first);
    await tester.tap(find.byTooltip('View collection').first);
    await tester.pumpAndSettle();
    expect(find.text('Collection Details'), findsOneWidget);
    expect(find.text('Amount Collected'), findsOneWidget);
    expect(find.text('Payment Method'), findsNothing);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Anusha');
    await tester.pumpAndSettle();
    expect(find.text('Anusha Silva'), findsOneWidget);
    expect(find.text('Kumari Fernando'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('collection-seller-SEL-0004')));
    await tester.pumpAndSettle();
    expect(find.text('Seller ID: SEL-0004'), findsOneWidget);
    expect(find.text('Anusha Silva'), findsWidgets);
    await tester.tap(find.byTooltip('Back to Sellers'));
    await tester.pumpAndSettle();
    expect(
      find.text('Cash Collection Summary - Collection Date: 15/12/2026'),
      findsOneWidget,
    );
    expect(find.text('Anusha Silva'), findsOneWidget);
  });

  testWidgets('add and edit collection update totals without duplicate rows', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1500, 1100);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/collections');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CashCollectionsPage)),
    );
    container
        .read(collectionDateProvider.notifier)
        .setDate(DateTime(2026, 12, 15));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('add-collection')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('collection-seller-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saman Jayasuriya').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('collection-amount-input')),
      '1000',
    );
    await tester.tap(find.text('Save Collection'));
    await tester.pumpAndSettle();

    expect(find.text('LKR 25,000'), findsWidgets);
    expect(find.text('Collection Count'), findsOneWidget);
    expect(find.text('7'), findsWidgets);

    await tester.ensureVisible(
      find.byKey(const ValueKey('edit-collection-COL-1003')),
    );
    await tester.tap(find.byKey(const ValueKey('edit-collection-COL-1003')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('collection-amount-input')),
      '3500',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('LKR 25,500'), findsWidgets);
    final audit = container
        .read(sellerRepositoryProvider)
        .getCollectionAuditTrail();
    expect(audit, hasLength(1));
    expect(audit.single.collectionId, 'COL-1003');
    expect(audit.single.previousValue.amountCents, 300000);
    expect(audit.single.updatedValue.amountCents, 350000);
  });

  testWidgets('collections page adapts to mobile', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    appRouter.go('/collections');
    await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Total Collection (This Date)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
