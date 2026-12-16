import 'package:flutter_test/flutter_test.dart';
import 'package:sellermng2/features/collections/application/collection_report_service.dart';
import 'package:sellermng2/features/sellers/data/seller_repository.dart';

void main() {
  test(
    'collection date report separates received date from draw allocation',
    () async {
      final repository = MockSellerRepository();
      final sellers = await repository.getSellers();
      final ledgers = await Future.wait(
        sellers.map((seller) => repository.getFinancialLedger(seller.id)),
      );
      final report = const CollectionReportService().build(
        collectionDate: DateTime(2026, 12, 15),
        sellers: sellers,
        ledgers: ledgers,
      );

      expect(report.collectionCount, 6);
      expect(report.sellersCollected, 6);
      expect(report.totalCollectionCents, 2400000);
      expect(report.totalForDraw(DateTime(2026, 12, 13)), 4900000);
      expect(
        report.rows.every((row) => row.collection.collectionDate.day == 15),
        isTrue,
      );
      expect(
        report.rows.every((row) => row.collection.drawDate?.day == 13),
        isTrue,
      );

      final nimal = report.rows.firstWhere(
        (row) => row.seller.id == 'SEL-0001',
      );
      expect(nimal.collection.amountCents, 300000);
    },
  );

  test(
    'changing collection date does not use issue date as a filter',
    () async {
      final repository = MockSellerRepository();
      final sellers = await repository.getSellers();
      final ledgers = await Future.wait(
        sellers.map((seller) => repository.getFinancialLedger(seller.id)),
      );
      final report = const CollectionReportService().build(
        collectionDate: DateTime(2026, 12, 14),
        sellers: sellers,
        ledgers: ledgers,
      );

      expect(report.collectionCount, 6);
      expect(report.totalCollectionCents, 2100000);
      expect(report.totalForDraw(DateTime(2026, 12, 13)), 4900000);
    },
  );
}
