import 'package:flutter_test/flutter_test.dart';
import 'package:sellermng2/features/reports/application/reconciliation_service.dart';
import 'package:sellermng2/features/reports/data/reconciliation_repository.dart';
import 'package:sellermng2/features/reports/domain/reconciliation.dart';
import 'package:sellermng2/features/sellers/data/seller_repository.dart';

void main() {
  test(
    'draw reconciliation calculates board cash and both discrepancies',
    () async {
      final boardRepository = MockReconciliationRepository();
      final sellerRepository = MockSellerRepository();
      final sellers = await sellerRepository.getSellers();
      final ledgers = await Future.wait(
        sellers.map((seller) => sellerRepository.getFinancialLedger(seller.id)),
      );
      final boardReceipts = await boardRepository.getBoardReceipts();

      final report = const ReconciliationService().calculate(
        query: ReconciliationQuery(
          drawDate: DateTime(2026, 12, 13),
          issuePeriodStart: DateTime(2026, 12, 10),
          issuePeriodEnd: DateTime(2026, 12, 13),
        ),
        boardReceipts: boardReceipts,
        ledgers: ledgers,
        settings: const LotteryPricingSettings(),
      );

      expect(report.boardTickets, 1300);
      expect(report.sellerTickets, 1250);
      expect(report.ticketError, 50);
      expect(report.boardCashCents, 4550000);
      expect(report.sellerCollectionsCents, 4900000);
      expect(report.cashErrorCents, -350000);
    },
  );

  test('lottery filters calculate Board and seller tickets by type', () async {
    final boardRepository = MockReconciliationRepository();
    final sellerRepository = MockSellerRepository();
    final sellers = await sellerRepository.getSellers();
    final ledgers = await Future.wait(
      sellers.map((seller) => sellerRepository.getFinancialLedger(seller.id)),
    );
    final boardReceipts = await boardRepository.getBoardReceipts();
    final report = const ReconciliationService().calculate(
      query: ReconciliationQuery(
        drawDate: DateTime(2026, 12, 13),
        issuePeriodStart: DateTime(2026, 12, 10),
        issuePeriodEnd: DateTime(2026, 12, 13),
        lotteryType: 'Daily Draw',
      ),
      boardReceipts: boardReceipts,
      ledgers: ledgers,
      settings: const LotteryPricingSettings(),
    );

    expect(report.boardTickets, 1050);
    expect(report.sellerTickets, 1030);
    expect(report.ticketError, 20);
    expect(report.boardCashCents, 3675000);
    // Collections are draw-allocated in the shared model, not lottery-specific.
    expect(report.sellerCollectionsCents, 4900000);
  });

  test(
    'Issue period filters Board receipts but not seller draw allocations',
    () async {
      final boardRepository = MockReconciliationRepository();
      final sellerRepository = MockSellerRepository();
      final sellers = await sellerRepository.getSellers();
      final ledgers = await Future.wait(
        sellers.map((seller) => sellerRepository.getFinancialLedger(seller.id)),
      );
      final report = const ReconciliationService().calculate(
        query: ReconciliationQuery(
          drawDate: DateTime(2026, 12, 13),
          issuePeriodStart: DateTime(2026, 12, 11),
          issuePeriodEnd: DateTime(2026, 12, 13),
        ),
        boardReceipts: await boardRepository.getBoardReceipts(),
        ledgers: ledgers,
        settings: const LotteryPricingSettings(),
      );

      expect(report.boardTickets, 900);
      expect(report.sellerTickets, 1250);
      expect(report.sellerCollectionsCents, 4900000);
    },
  );

  test(
    'Board proof and receipt repository validates and stores records',
    () async {
      final repository = MockReconciliationRepository();
      final receipt = await repository.addBoardReceipt(
        drawDate: DateTime(2026, 12, 15),
        issueDate: DateTime(2026, 12, 13),
        lotteryType: 'Daily Draw',
        quantity: 100,
      );
      expect(receipt.quantity, 100);
      expect(receipt.drawDate, DateTime(2026, 12, 15));
    },
  );
}
