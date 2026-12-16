import 'package:flutter_test/flutter_test.dart';
import 'package:sellermng2/features/tickets/application/ticket_report_service.dart';
import 'package:sellermng2/features/sellers/data/seller_repository.dart';

void main() {
  test('sample draw report aggregates actual seller ledger values', () async {
    final repository = MockSellerRepository();
    final sellers = await repository.getSellers();
    final ledgers = await Future.wait(
      sellers.map((seller) => repository.getFinancialLedger(seller.id)),
    );

    final report = const TicketReportService().build(
      drawDate: DateTime(2026, 12, 13),
      sellers: sellers,
      ledgers: ledgers,
    );

    expect(report.sellers, hasLength(6));
    expect(report.totalTickets, 1250);
    expect(report.totalMoneyCollectedCents, 4900000);
    expect(report.totalDailyAreasCents, -1150000);
    expect(report.totalReturnedTickets, 50);

    final nimal = report.sellers.firstWhere(
      (row) => row.seller.id == 'SEL-0001',
    );
    expect(nimal.tickets, 330);
    expect(nimal.moneyCollectedCents, 1200000);
    expect(nimal.dailyAreasCents, -210000);
    expect(nimal.returnedTickets, 10);
  });

  test('report filters ticket and collection values by draw date', () async {
    final repository = MockSellerRepository();
    final sellers = await repository.getSellers();
    final ledgers = await Future.wait(
      sellers.map((seller) => repository.getFinancialLedger(seller.id)),
    );

    final report = const TicketReportService().build(
      drawDate: DateTime(2026, 12, 12),
      sellers: sellers,
      ledgers: ledgers,
    );

    expect(report.totalTickets, 600);
    expect(report.totalMoneyCollectedCents, 260000);
    expect(report.totalReturnedTickets, 0);
  });
}
