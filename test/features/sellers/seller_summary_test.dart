import 'package:flutter_test/flutter_test.dart';
import 'package:sellermng2/features/sellers/domain/seller.dart';
import 'package:sellermng2/features/sellers/domain/seller_summary.dart';

void main() {
  final sellers = [
    Seller(
      id: 'SEL-0001',
      fullName: 'Active Seller',
      address: '',
      phoneNumber: '',
      sellingMethod: 'Street sales',
      commissionPerTicket: 5,
      status: SellerStatus.active,
      registeredAt: DateTime(2026, 1, 1),
    ),
    Seller(
      id: 'SEL-0002',
      fullName: 'Second Seller',
      address: '',
      phoneNumber: '',
      sellingMethod: 'Shop / kiosk',
      commissionPerTicket: 5,
      status: SellerStatus.active,
      registeredAt: DateTime(2026, 1, 1),
    ),
    Seller(
      id: 'SEL-0003',
      fullName: 'Inactive Seller',
      address: '',
      phoneNumber: '',
      sellingMethod: 'Street sales',
      commissionPerTicket: 5,
      status: SellerStatus.inactive,
      registeredAt: DateTime(2026, 1, 1),
    ),
  ];

  test('counts distinct registered sellers by valid draw date', () {
    final summary = SellerSummary.calculate(
      sellers: sellers,
      businessDate: DateTime(2026, 5, 15, 16),
      assignments: [
        TicketAssignment(
          sellerId: 'SEL-0001',
          drawDate: DateTime(2026, 5, 14, 20),
        ),
        TicketAssignment(sellerId: 'SEL-0001', drawDate: DateTime(2026, 5, 15)),
        TicketAssignment(sellerId: 'SEL-0001', drawDate: DateTime(2026, 5, 15)),
        TicketAssignment(
          sellerId: 'SEL-0002',
          drawDate: DateTime(2026, 5, 15, 12),
        ),
        TicketAssignment(sellerId: 'SEL-0003', drawDate: DateTime(2026, 5, 15)),
        TicketAssignment(sellerId: 'SEL-0001', drawDate: DateTime(2026, 5, 16)),
        TicketAssignment(
          sellerId: 'SEL-0002',
          drawDate: DateTime(2026, 5, 16),
          isValid: false,
        ),
        TicketAssignment(
          sellerId: 'SEL-UNKNOWN',
          drawDate: DateTime(2026, 5, 15),
        ),
      ],
    );

    expect(summary.totalSellers, 3);
    expect(summary.activeSellers, 2);
    expect(summary.inactiveSellers, 1);
    expect(summary.previousDaySellers, 1);
    expect(summary.sellingToday, 3);
    expect(summary.nextDaySellers, 1);
    expect(summary.todaySellerIds, {'SEL-0001', 'SEL-0002', 'SEL-0003'});
  });

  test('uses the selected business date rather than registration dates', () {
    final summary = SellerSummary.calculate(
      sellers: sellers,
      businessDate: DateTime(2026, 5, 16),
      assignments: [
        TicketAssignment(sellerId: 'SEL-0001', drawDate: DateTime(2026, 5, 15)),
        TicketAssignment(sellerId: 'SEL-0002', drawDate: DateTime(2026, 5, 16)),
      ],
    );

    expect(summary.previousDaySellerIds, {'SEL-0001'});
    expect(summary.todaySellerIds, {'SEL-0002'});
    expect(summary.nextDaySellers, 0);
  });
}
