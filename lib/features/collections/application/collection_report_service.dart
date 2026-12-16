import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sellers/application/seller_providers.dart';
import '../../sellers/data/seller_repository.dart';
import '../../sellers/domain/seller.dart';
import '../../sellers/domain/seller_financials.dart';

class CollectionReportRow {
  const CollectionReportRow({
    required this.seller,
    required this.collection,
    this.proof,
  });

  final Seller seller;
  final SellerCollection collection;
  final SellerProof? proof;
}

class CollectionReport {
  const CollectionReport({
    required this.collectionDate,
    required this.rows,
    required this.drawTotalsCents,
  });

  final DateTime collectionDate;
  final List<CollectionReportRow> rows;
  final Map<DateTime, int> drawTotalsCents;

  int get totalCollectionCents =>
      rows.fold(0, (total, row) => total + row.collection.amountCents);

  int get sellersCollected => rows.map((row) => row.seller.id).toSet().length;

  int get collectionCount => rows.length;

  int totalForDraw(DateTime drawDate) =>
      drawTotalsCents[dateOnly(drawDate)] ?? 0;

  List<DateTime> get relatedDrawDates => {
    for (final row in rows)
      if (row.collection.drawDate != null) dateOnly(row.collection.drawDate!),
  }.toList()..sort();
}

class CollectionReportService {
  const CollectionReportService();

  CollectionReport build({
    required DateTime collectionDate,
    required List<Seller> sellers,
    required List<SellerFinancialLedger> ledgers,
  }) {
    final sellersById = {for (final seller in sellers) seller.id: seller};
    final rows = <CollectionReportRow>[];
    final drawTotals = <DateTime, int>{};
    for (final ledger in ledgers) {
      final seller = sellersById[ledger.sellerId];
      if (seller == null || seller.id != ledger.sellerId) continue;
      for (final collection in ledger.collections) {
        if (!collection.isValid) continue;
        final drawDate = collection.drawDate;
        if (drawDate != null) {
          final key = dateOnly(drawDate);
          drawTotals.update(
            key,
            (amount) => amount + collection.amountCents,
            ifAbsent: () => collection.amountCents,
          );
        }
        if (!sameCalendarDate(collection.collectionDate, collectionDate)) {
          continue;
        }
        final proofs =
            ledger.proofs
                .where((proof) => proof.relatedTransactionId == collection.id)
                .toList()
              ..sort(
                (first, second) =>
                    second.uploadedAt.compareTo(first.uploadedAt),
              );
        rows.add(
          CollectionReportRow(
            seller: seller,
            collection: collection,
            proof: proofs.isEmpty ? null : proofs.first,
          ),
        );
      }
    }
    rows.sort((first, second) {
      final nameOrder = first.seller.fullName.compareTo(second.seller.fullName);
      return nameOrder != 0
          ? nameOrder
          : first.collection.id.compareTo(second.collection.id);
    });
    return CollectionReport(
      collectionDate: dateOnly(collectionDate),
      rows: List.unmodifiable(rows),
      drawTotalsCents: Map.unmodifiable(drawTotals),
    );
  }
}

final collectionReportProvider =
    FutureProvider.family<CollectionReport, DateTime>((
      ref,
      collectionDate,
    ) async {
      final repository = ref.watch(sellerRepositoryProvider);
      final sellers = await repository.getSellers();
      final ledgers = await Future.wait(
        sellers.map((seller) => repository.getFinancialLedger(seller.id)),
      );
      return const CollectionReportService().build(
        collectionDate: collectionDate,
        sellers: sellers,
        ledgers: ledgers,
      );
    });

final collectionDateProvider =
    NotifierProvider<CollectionDateController, DateTime>(
      CollectionDateController.new,
    );

class CollectionDateController extends Notifier<DateTime> {
  @override
  DateTime build() => dateOnly(DateTime.now());

  void setDate(DateTime date) => state = dateOnly(date);
}
