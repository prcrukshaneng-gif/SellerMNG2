import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sellers/application/seller_providers.dart';
import '../../sellers/data/seller_repository.dart';
import '../../sellers/domain/seller.dart';
import '../data/reconciliation_repository.dart';
import '../domain/reconciliation.dart';

final reconciliationRepositoryProvider = Provider<ReconciliationRepository>(
  (ref) => MockReconciliationRepository(),
);

final reconciliationSettingsProvider = Provider<LotteryPricingSettings>(
  (ref) => const LotteryPricingSettings(),
);

final reconciliationReportProvider =
    FutureProvider.family<ReconciliationReport, ReconciliationQuery>((
      ref,
      query,
    ) async {
      final boardRepository = ref.watch(reconciliationRepositoryProvider);
      final sellerRepository = ref.watch(sellerRepositoryProvider);
      final boardReceipts = await boardRepository.getBoardReceipts();
      final sellers = await sellerRepository.getSellers();
      final ledgers = await Future.wait(
        sellers.map((seller) => sellerRepository.getFinancialLedger(seller.id)),
      );
      return const ReconciliationService().calculate(
        query: query,
        boardReceipts: boardReceipts,
        ledgers: ledgers,
        settings: ref.watch(reconciliationSettingsProvider),
      );
    });

final reconciliationHistoryProvider =
    FutureProvider<List<ReconciliationReport>>((ref) async {
      final boardRepository = ref.watch(reconciliationRepositoryProvider);
      final sellerRepository = ref.watch(sellerRepositoryProvider);
      final boardReceipts = await boardRepository.getBoardReceipts();
      final sellers = await sellerRepository.getSellers();
      final ledgers = await Future.wait(
        sellers.map((seller) => sellerRepository.getFinancialLedger(seller.id)),
      );
      return const ReconciliationService().history(
        boardReceipts: boardReceipts,
        ledgers: ledgers,
        settings: ref.watch(reconciliationSettingsProvider),
      );
    });

final reconciliationProofsProvider =
    FutureProvider.family<List<BoardProof>, DateTime>(
      (ref, drawDate) =>
          ref.watch(reconciliationRepositoryProvider).getBoardProofs(drawDate),
    );

class ReconciliationQuery {
  const ReconciliationQuery({
    required this.drawDate,
    required this.issuePeriodStart,
    required this.issuePeriodEnd,
    this.lotteryType,
  });

  final DateTime drawDate;
  final DateTime issuePeriodStart;
  final DateTime issuePeriodEnd;
  final String? lotteryType;

  @override
  bool operator ==(Object other) =>
      other is ReconciliationQuery &&
      sameCalendarDate(drawDate, other.drawDate) &&
      sameCalendarDate(issuePeriodStart, other.issuePeriodStart) &&
      sameCalendarDate(issuePeriodEnd, other.issuePeriodEnd) &&
      lotteryType == other.lotteryType;

  @override
  int get hashCode => Object.hash(
    dateOnly(drawDate),
    dateOnly(issuePeriodStart),
    dateOnly(issuePeriodEnd),
    lotteryType,
  );
}

class ReconciliationReport {
  const ReconciliationReport({
    required this.drawDate,
    required this.lotteryType,
    required this.boardReceipts,
    required this.boardTickets,
    required this.sellerTickets,
    required this.ticketError,
    required this.boardCashCents,
    required this.sellerCollectionsCents,
    required this.cashErrorCents,
    required this.pricing,
    required this.availableLotteryTypes,
  });

  final DateTime drawDate;
  final String? lotteryType;
  final List<BoardTicketReceipt> boardReceipts;
  final int boardTickets;
  final int sellerTickets;
  final int ticketError;
  final int boardCashCents;
  final int sellerCollectionsCents;
  final int cashErrorCents;
  final Map<String, LotteryPrice> pricing;
  final List<String> availableLotteryTypes;
}

class ReconciliationService {
  const ReconciliationService();

  ReconciliationReport calculate({
    required ReconciliationQuery query,
    required List<BoardTicketReceipt> boardReceipts,
    required List<SellerFinancialLedger> ledgers,
    required LotteryPricingSettings settings,
  }) {
    final drawDate = dateOnly(query.drawDate);
    final selectedLottery = query.lotteryType;
    final receipts = boardReceipts.where((receipt) {
      return receipt.quantity > 0 &&
          sameCalendarDate(receipt.drawDate, drawDate) &&
          !dateOnly(receipt.issueDate)
              .isBefore(dateOnly(query.issuePeriodStart)) &&
          !dateOnly(receipt.issueDate)
              .isAfter(dateOnly(query.issuePeriodEnd)) &&
          (selectedLottery == null || receipt.lotteryType == selectedLottery);
    }).toList();
    final pricing = <String, LotteryPrice>{};
    var boardTickets = 0;
    var boardCashCents = 0;
    final availableLotteryTypes = <String>{
      ...boardReceipts
          .where((receipt) => sameCalendarDate(receipt.drawDate, drawDate))
          .map((receipt) => receipt.lotteryType),
      for (final ledger in ledgers)
        ...ledger.issues
            .where(
              (issue) =>
                  issue.isValid && sameCalendarDate(issue.drawDate, drawDate),
            )
            .map((issue) => issue.lotteryType),
    }.toList()..sort();
    for (final receipt in receipts) {
      final price = settings.forLottery(receipt.lotteryType);
      pricing[receipt.lotteryType] = price;
      boardTickets += receipt.quantity;
      boardCashCents += receipt.quantity * price.netAmountPerTicketCents;
    }

    var sellerTickets = 0;
    var sellerCollectionsCents = 0;
    for (final ledger in ledgers) {
      for (final issue in ledger.issues) {
        if (issue.isValid &&
            sameCalendarDate(issue.drawDate, drawDate) &&
            (selectedLottery == null || issue.lotteryType == selectedLottery)) {
          sellerTickets += issue.netQuantity;
        }
      }
      for (final collection in ledger.collections) {
        if (collection.isValid &&
            collection.drawDate != null &&
            sameCalendarDate(collection.drawDate!, drawDate)) {
          // Existing collections are allocated by draw date, not lottery type.
          // Keep the full draw allocation visible when a lottery filter is used.
          sellerCollectionsCents += collection.amountCents;
        }
      }
    }

    return ReconciliationReport(
      drawDate: drawDate,
      lotteryType: selectedLottery,
      boardReceipts: List.unmodifiable(receipts),
      boardTickets: boardTickets,
      sellerTickets: sellerTickets,
      ticketError: boardTickets - sellerTickets,
      boardCashCents: boardCashCents,
      sellerCollectionsCents: sellerCollectionsCents,
      cashErrorCents: boardCashCents - sellerCollectionsCents,
      pricing: Map.unmodifiable(pricing),
      availableLotteryTypes: List.unmodifiable(availableLotteryTypes),
    );
  }

  List<ReconciliationReport> history({
    required List<BoardTicketReceipt> boardReceipts,
    required List<SellerFinancialLedger> ledgers,
    required LotteryPricingSettings settings,
    int limit = 7,
  }) {
    final dates = <DateTime>{
      ...boardReceipts.map((receipt) => dateOnly(receipt.drawDate)),
      for (final ledger in ledgers) ...[
        ...ledger.issues
            .where((issue) => issue.isValid)
            .map((issue) => dateOnly(issue.drawDate)),
        ...ledger.collections
            .where(
              (collection) => collection.isValid && collection.drawDate != null,
            )
            .map((collection) => dateOnly(collection.drawDate!)),
      ],
    }.toList()..sort((first, second) => second.compareTo(first));

    return dates.take(limit).map((date) {
      return calculate(
        query: ReconciliationQuery(
          drawDate: date,
          issuePeriodStart: DateTime(2000),
          issuePeriodEnd: DateTime(2100),
        ),
        boardReceipts: boardReceipts,
        ledgers: ledgers,
        settings: settings,
      );
    }).toList();
  }
}

String reconciliationLotteryLabel(String? lotteryType) =>
    lotteryType ?? 'All Lottery Types';
