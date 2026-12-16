import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sellermng2/app/app.dart';
import 'package:sellermng2/app/router.dart';

void main() {
  testWidgets(
    'seller page shows date-based counts and keeps its nav selected',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      appRouter.go('/sellers');
      await tester.pumpWidget(const ProviderScope(child: LotterySellerApp()));
      await tester.pumpAndSettle();

      expect(find.text('Seller Management'), findsOneWidget);
      expect(
        find.text('View all registered sellers and their ticket assignments.'),
        findsOneWidget,
      );
      expect(find.text('Previous Day Sellers'), findsOneWidget);
      expect(find.text('Selling Today'), findsWidgets);
      expect(find.text('Next Day Sellers'), findsOneWidget);
      expect(
        find.text(
          'Mock data · Changes are temporary and are not saved permanently.',
        ),
        findsOneWidget,
      );
      expect(find.text('Nimal Perera'), findsOneWidget);
      expect(find.text('SEL-0001'), findsNothing);
      expect(find.text('+94 77 234 1101'), findsNothing);

      tester.view.physicalSize = const Size(390, 1200);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      tester.view.physicalSize = const Size(1440, 1000);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Previous Day'));
      await tester.pumpAndSettle();
      expect(find.text('Nimal Perera'), findsOneWidget);
      expect(find.text('Anusha Silva'), findsOneWidget);
      expect(find.text('Kumari Fernando'), findsNothing);

      await tester.tap(find.text('All Sellers'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'kumari');
      await tester.pumpAndSettle();
      expect(find.text('Kumari Fernando'), findsOneWidget);
      expect(find.text('Nimal Perera'), findsNothing);

      await tester.tap(find.text('List View'));
      await tester.pumpAndSettle();
      expect(find.text('Kumari Fernando'), findsOneWidget);
      expect(find.text('+94 71 438 2102'), findsNothing);

      await tester.tap(find.text('Kumari Fernando'));
      await tester.pumpAndSettle();
      expect(find.text('Seller ID: SEL-0002'), findsOneWidget);
      await tester.tap(find.text('Sellers').first);
      await tester.pumpAndSettle();
      expect(find.text('Kumari Fernando'), findsOneWidget);
      expect(find.text('Nimal Perera'), findsNothing);
    },
  );
}
