import '../domain/seller_financials.dart';
import '../domain/seller.dart' show dateOnly, sameCalendarDate;

class SellerFinancialService {
  const SellerFinancialService();

  SellerDrawFinancials forDraw({
    required DateTime drawDate,
    required List<TicketIssue> issues,
    required List<SellerCollection> collections,
    required List<OwnerCashBack> ownerCashBacks,
    required List<ApprovedTicketReturn> returns,
  }) {
    final selectedDate = dateOnly(drawDate);
    final drawIssues = issues
        .where(
          (issue) =>
              issue.isValid && sameCalendarDate(issue.drawDate, selectedDate),
        )
        .toList();
    final drawCollections = collections
        .where(
          (collection) =>
              collection.isValid &&
              collection.drawDate != null &&
              sameCalendarDate(collection.drawDate!, selectedDate),
        )
        .toList();
    final drawOwnerCashBacks = ownerCashBacks.where(
      (record) => sameCalendarDate(record.drawDate, selectedDate),
    );
    final drawReturns = returns.where(
      (record) => sameCalendarDate(record.drawDate, selectedDate),
    );

    final previousDrawDates = <DateTime>{
      ...issues
          .where(
            (issue) => issue.isValid && issue.drawDate.isBefore(selectedDate),
          )
          .map((issue) => dateOnly(issue.drawDate)),
      ...collections
          .where(
            (collection) =>
                collection.isValid &&
                collection.drawDate != null &&
                collection.drawDate!.isBefore(selectedDate),
          )
          .map((collection) => dateOnly(collection.drawDate!)),
      ...ownerCashBacks
          .where((record) => record.drawDate.isBefore(selectedDate))
          .map((record) => dateOnly(record.drawDate)),
      ...returns
          .where((record) => record.drawDate.isBefore(selectedDate))
          .map((record) => dateOnly(record.drawDate)),
    };

    var priorCumulative = 0;
    for (final previousDate in previousDrawDates) {
      final previousIssues = issues.where(
        (issue) =>
            issue.isValid && sameCalendarDate(issue.drawDate, previousDate),
      );
      final previousCollections = collections.where(
        (collection) =>
            collection.isValid &&
            collection.drawDate != null &&
            sameCalendarDate(collection.drawDate!, previousDate),
      );
      final previousOwnerCashBacks = ownerCashBacks.where(
        (record) => sameCalendarDate(record.drawDate, previousDate),
      );
      final previousReturns = returns.where(
        (record) => sameCalendarDate(record.drawDate, previousDate),
      );

      final previousNetPayable = previousIssues.fold<int>(
        0,
        (total, issue) => total + issue.netPayableCents,
      );
      final previousCollected = previousCollections.fold<int>(
        0,
        (total, collection) => total + collection.amountCents,
      );
      final previousOwnerCashBack = previousOwnerCashBacks.fold<int>(
        0,
        (total, record) => total + record.amountCents,
      );
      final previousReturnAmount = previousReturns.fold<int>(
        0,
        (total, record) => total + record.amountCents,
      );
      priorCumulative +=
          previousNetPayable -
          previousCollected -
          previousReturnAmount +
          previousOwnerCashBack;
    }

    return SellerDrawFinancials(
      drawDate: selectedDate,
      issues: List.unmodifiable(drawIssues),
      collections: List.unmodifiable(drawCollections),
      ownerCashBackCents: drawOwnerCashBacks.fold<int>(
        0,
        (total, record) => total + record.amountCents,
      ),
      returnsAmountCents: drawReturns.fold<int>(
        0,
        (total, record) => total + record.amountCents,
      ),
      priorCumulativeArrearsCents: priorCumulative,
    );
  }
}
