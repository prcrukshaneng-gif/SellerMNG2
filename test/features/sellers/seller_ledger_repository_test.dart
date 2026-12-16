import 'package:flutter_test/flutter_test.dart';
import 'package:sellermng2/features/sellers/data/seller_repository.dart';
import 'package:sellermng2/features/sellers/domain/seller_financials.dart';

void main() {
  test('financial ledgers are scoped to the requested seller', () async {
    final repository = MockSellerRepository();

    final first = await repository.getFinancialLedger('SEL-0001');
    final second = await repository.getFinancialLedger('SEL-0002');

    expect(first.sellerId, 'SEL-0001');
    expect(first.issues.every((issue) => issue.sellerId == 'SEL-0001'), isTrue);
    expect(
      first.collections.every(
        (collection) => collection.sellerId == 'SEL-0001',
      ),
      isTrue,
    );
    expect(first.issues.any((issue) => issue.quantity == 330), isFalse);
    expect(
      second.issues.every((issue) => issue.sellerId == 'SEL-0002'),
      isTrue,
    );
    expect(second.issues.single.quantity, 265);
    expect(second.issues.single.netQuantity, 250);

    final missing = await repository.getFinancialLedger('SEL-9999');
    expect(missing.sellerId, 'SEL-9999');
    expect(missing.issues, isEmpty);
    expect(await repository.getSeller('SEL-9999'), isNull);
  });

  test('new ticket lines share a unique transaction and collection dates stay distinct', () async {
    final repository = MockSellerRepository();
    final issueDate = DateTime(2026, 12, 15);
    final drawDate = DateTime(2026, 12, 20);
    await repository.addTicketIssue('SEL-0001', [
      TicketIssueDraft(
        issueDate: issueDate,
        drawDate: drawDate,
        lotteryType: 'Daily',
        quantity: 3,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
      ),
      TicketIssueDraft(
        issueDate: issueDate,
        drawDate: drawDate,
        lotteryType: 'Weekly',
        quantity: 4,
        ticketPriceCents: 5000,
        commissionPerTicketCents: 1000,
      ),
    ]);

    await repository.addCollection(
      'SEL-0001',
      SellerCollectionDraft(
        collectionDate: DateTime(2026, 12, 21),
        drawDate: drawDate,
        amountCents: 2500,
        paymentMethod: 'Bank transfer',
      ),
    );

    final ledger = await repository.getFinancialLedger('SEL-0001');
    final newIssues = ledger.issues
        .where(
          (issue) => issue.issueDate == issueDate && issue.drawDate == drawDate,
        )
        .toList();
    final collection = ledger.collections.last;

    expect(newIssues, hasLength(2));
    expect(
      newIssues[0].id.substring(0, newIssues[0].id.lastIndexOf('-')),
      newIssues[1].id.substring(0, newIssues[1].id.lastIndexOf('-')),
    );
    expect(collection.collectionDate, DateTime(2026, 12, 21));
    expect(collection.drawDate, drawDate);
  });

  test(
    'invalid multi-lottery issue is rejected without partial writes',
    () async {
      final repository = MockSellerRepository();
      final drawDate = DateTime(2026, 12, 22);

      await expectLater(
        repository.addTicketIssue('SEL-0001', [
          TicketIssueDraft(
            issueDate: drawDate,
            drawDate: drawDate,
            lotteryType: 'Valid',
            quantity: 1,
            ticketPriceCents: 4000,
            commissionPerTicketCents: 1000,
          ),
          TicketIssueDraft(
            issueDate: drawDate,
            drawDate: drawDate,
            lotteryType: 'Invalid',
            quantity: 0,
            ticketPriceCents: 4000,
            commissionPerTicketCents: 1000,
          ),
        ]),
        throwsArgumentError,
      );

      final ledger = await repository.getFinancialLedger('SEL-0001');
      expect(
        ledger.issues.where((issue) => issue.drawDate == drawDate),
        isEmpty,
      );
    },
  );
}
