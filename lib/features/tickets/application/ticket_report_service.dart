import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sellers/application/seller_financial_service.dart';
import '../../sellers/application/seller_providers.dart';
import '../../sellers/data/seller_repository.dart';
import '../../sellers/domain/seller.dart';

class SellerTicketSummary {
  const SellerTicketSummary({
    required this.seller,
    required this.tickets,
    required this.moneyCollectedCents,
    required this.dailyAreasCents,
    required this.returnedTickets,
  });

  final Seller seller;
  final int tickets;
  final int moneyCollectedCents;
  final int dailyAreasCents;
  final int returnedTickets;
}

class TicketReport {
  const TicketReport({required this.drawDate, required this.sellers});

  final DateTime drawDate;
  final List<SellerTicketSummary> sellers;

  int get totalTickets => sellers.fold(0, (total, row) => total + row.tickets);

  int get totalMoneyCollectedCents =>
      sellers.fold(0, (total, row) => total + row.moneyCollectedCents);

  int get totalDailyAreasCents =>
      sellers.fold(0, (total, row) => total + row.dailyAreasCents);

  int get totalReturnedTickets =>
      sellers.fold(0, (total, row) => total + row.returnedTickets);
}

class TicketReportService {
  const TicketReportService();

  TicketReport build({
    required DateTime drawDate,
    required List<Seller> sellers,
    required List<SellerFinancialLedger> ledgers,
  }) {
    final ledgersBySeller = <String, SellerFinancialLedger>{
      for (final ledger in ledgers)
        if (ledger.sellerId.isNotEmpty) ledger.sellerId: ledger,
    };
    final rows = <SellerTicketSummary>[];

    for (final seller in sellers) {
      final ledger = ledgersBySeller[seller.id];
      if (ledger == null || ledger.sellerId != seller.id) continue;

      final financials = const SellerFinancialService().forDraw(
        drawDate: drawDate,
        issues: ledger.issues,
        collections: ledger.collections,
        ownerCashBacks: ledger.ownerCashBacks,
        returns: ledger.returns,
      );
      final selectedDate = dateOnly(drawDate);
      final returnedTickets = ledger.returns
          .where((record) => sameCalendarDate(record.drawDate, selectedDate))
          .fold<int>(0, (total, record) => total + record.quantity);

      rows.add(
        SellerTicketSummary(
          seller: seller,
          tickets: financials.totalTickets,
          moneyCollectedCents: financials.cashCollectedCents,
          dailyAreasCents: financials.dailyArrearsCents,
          returnedTickets: returnedTickets,
        ),
      );
    }

    return TicketReport(drawDate: dateOnly(drawDate), sellers: rows);
  }
}

final ticketReportProvider = FutureProvider.family<TicketReport, DateTime>((
  ref,
  drawDate,
) async {
  final repository = ref.watch(sellerRepositoryProvider);
  final sellers = await repository.getSellers();
  final ledgers = await Future.wait(
    sellers.map((seller) => repository.getFinancialLedger(seller.id)),
  );
  return const TicketReportService().build(
    drawDate: drawDate,
    sellers: sellers,
    ledgers: ledgers,
  );
});

final ticketDrawDateProvider =
    NotifierProvider<TicketDrawDateController, DateTime>(
      TicketDrawDateController.new,
    );

class TicketDrawDateController extends Notifier<DateTime> {
  @override
  DateTime build() => dateOnly(DateTime.now());

  void setDate(DateTime date) => state = dateOnly(date);
}
