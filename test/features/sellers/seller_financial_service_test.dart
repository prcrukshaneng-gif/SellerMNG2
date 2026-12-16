import 'package:flutter_test/flutter_test.dart';
import 'package:sellermng2/features/sellers/application/seller_financial_service.dart';
import 'package:sellermng2/features/sellers/domain/seller_financials.dart';

void main() {
  const service = SellerFinancialService();
  final drawDate = DateTime(2026, 12, 13);

  test('matches sample draw totals and keeps seller credit negative', () {
    final issues = [
      TicketIssue(
        id: 'one',
        sellerId: 'SEL-0001',
        issueDate: DateTime(2026, 12, 11),
        drawDate: drawDate,
        lotteryType: 'Weekly',
        quantity: 100,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
      ),
      TicketIssue(
        id: 'two',
        sellerId: 'SEL-0001',
        issueDate: DateTime(2026, 12, 12),
        drawDate: drawDate,
        lotteryType: 'Weekly',
        quantity: 120,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
      ),
      TicketIssue(
        id: 'three',
        sellerId: 'SEL-0001',
        issueDate: drawDate,
        drawDate: drawDate,
        lotteryType: 'Daily',
        quantity: 110,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
      ),
    ];
    final collections = [
      SellerCollection(
        id: 'c1',
        sellerId: 'SEL-0001',
        collectionDate: drawDate,
        drawDate: drawDate,
        amountCents: 400000,
        paymentMethod: 'Cash',
      ),
      SellerCollection(
        id: 'c2',
        sellerId: 'SEL-0001',
        collectionDate: DateTime(2026, 12, 14),
        drawDate: drawDate,
        amountCents: 500000,
        paymentMethod: 'Bank transfer',
      ),
      SellerCollection(
        id: 'c3',
        sellerId: 'SEL-0001',
        collectionDate: DateTime(2026, 12, 15),
        drawDate: drawDate,
        amountCents: 300000,
        paymentMethod: 'Cash',
      ),
    ];

    final result = service.forDraw(
      drawDate: drawDate,
      issues: issues,
      collections: collections,
      ownerCashBacks: [
        OwnerCashBack(
          sellerId: 'SEL-0001',
          drawDate: drawDate,
          amountCents: 100000,
          authorizedAt: DateTime(2026, 12, 15),
        ),
      ],
      returns: const [],
    );

    expect(result.totalTickets, 330);
    expect(result.ticketValueCents, 1320000);
    expect(result.commissionCents, 330000);
    expect(result.netPayableCents, 990000);
    expect(result.cashCollectedCents, 1200000);
    expect(result.dailyArrearsCents, -210000);
    expect(result.sellerCreditCents, 210000);
    expect(result.amountToGetCents, 100000);
    expect(formatLkrCents(result.dailyArrearsCents), 'LKR -2,100');
    expect(parseLkrCents('12,000.50'), 1200050);
  });

  test('changing draw date isolates tickets and allocated collections', () {
    final issues = [
      TicketIssue(
        id: 'current',
        sellerId: 'SEL-0001',
        issueDate: DateTime(2026, 12, 11),
        drawDate: drawDate,
        lotteryType: 'Weekly',
        quantity: 100,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
      ),
      TicketIssue(
        id: 'next',
        sellerId: 'SEL-0001',
        issueDate: DateTime(2026, 12, 14),
        drawDate: DateTime(2026, 12, 14),
        lotteryType: 'Daily',
        quantity: 5,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
      ),
    ];
    final collections = [
      SellerCollection(
        id: 'allocated',
        sellerId: 'SEL-0001',
        collectionDate: DateTime(2026, 12, 15),
        drawDate: drawDate,
        amountCents: 10000,
        paymentMethod: 'Cash',
      ),
      SellerCollection(
        id: 'unallocated',
        sellerId: 'SEL-0001',
        collectionDate: DateTime(2026, 12, 15),
        amountCents: 25000,
        paymentMethod: 'Cash',
      ),
    ];

    final result = service.forDraw(
      drawDate: DateTime(2026, 12, 14),
      issues: issues,
      collections: collections,
      ownerCashBacks: const [],
      returns: const [],
    );

    expect(result.totalTickets, 5);
    expect(result.cashCollectedCents, 0);
    expect(result.dailyArrearsCents, 15000);
  });

  test('approved return reduces payable and invalid issues are excluded', () {
    final result = service.forDraw(
      drawDate: drawDate,
      issues: [
        TicketIssue(
          id: 'valid',
          sellerId: 'SEL-0001',
          issueDate: drawDate,
          drawDate: drawDate,
          lotteryType: 'Daily',
          quantity: 10,
          ticketPriceCents: 4000,
          commissionPerTicketCents: 1000,
        ),
        TicketIssue(
          id: 'cancelled',
          sellerId: 'SEL-0001',
          issueDate: drawDate,
          drawDate: drawDate,
          lotteryType: 'Daily',
          quantity: 100,
          ticketPriceCents: 4000,
          commissionPerTicketCents: 1000,
          isValid: false,
        ),
      ],
      collections: [
        SellerCollection(
          id: 'partial',
          sellerId: 'SEL-0001',
          collectionDate: drawDate,
          drawDate: drawDate,
          amountCents: 10000,
          paymentMethod: 'Cash',
        ),
      ],
      ownerCashBacks: const [],
      returns: [
        ApprovedTicketReturn(
          sellerId: 'SEL-0001',
          drawDate: drawDate,
          amountCents: 5000,
          returnedAt: drawDate,
        ),
      ],
    );

    expect(result.totalTickets, 10);
    expect(result.dailyArrearsCents, 15000);
  });
}
