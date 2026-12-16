import 'seller.dart';

class SellerSummary {
  const SellerSummary({
    required this.totalSellers,
    required this.activeSellers,
    required this.previousDaySellers,
    required this.sellingToday,
    required this.nextDaySellers,
    required this.inactiveSellers,
    required this.previousDaySellerIds,
    required this.todaySellerIds,
    required this.nextDaySellerIds,
  });

  factory SellerSummary.calculate({
    required List<Seller> sellers,
    required List<TicketAssignment> assignments,
    required DateTime businessDate,
  }) {
    final today = dateOnly(businessDate);
    final previousDate = DateTime(today.year, today.month, today.day - 1);
    final nextDate = DateTime(today.year, today.month, today.day + 1);
    final registeredSellerIds = sellers.map((seller) => seller.id).toSet();

    Set<String> sellerIdsFor(DateTime drawDate) {
      return assignments
          .where(
            (assignment) =>
                assignment.isValid &&
                registeredSellerIds.contains(assignment.sellerId) &&
                sameCalendarDate(assignment.drawDate, drawDate),
          )
          .map((assignment) => assignment.sellerId)
          .toSet();
    }

    final previousDayIds = sellerIdsFor(previousDate);
    final todayIds = sellerIdsFor(today);
    final nextDayIds = sellerIdsFor(nextDate);

    return SellerSummary(
      totalSellers: sellers.length,
      activeSellers: sellers
          .where((seller) => seller.status == SellerStatus.active)
          .length,
      previousDaySellers: previousDayIds.length,
      sellingToday: todayIds.length,
      nextDaySellers: nextDayIds.length,
      inactiveSellers: sellers
          .where((seller) => seller.status == SellerStatus.inactive)
          .length,
      previousDaySellerIds: previousDayIds,
      todaySellerIds: todayIds,
      nextDaySellerIds: nextDayIds,
    );
  }

  final int totalSellers;
  final int activeSellers;
  final int previousDaySellers;
  final int sellingToday;
  final int nextDaySellers;
  final int inactiveSellers;
  final Set<String> previousDaySellerIds;
  final Set<String> todaySellerIds;
  final Set<String> nextDaySellerIds;
}
