import 'package:material_ui/material_ui.dart';

import '../../../../core/date_format.dart';
import '../../domain/seller.dart' show dateOnly;
import '../../domain/seller_financials.dart';

class SellerDrawSummary extends StatelessWidget {
  const SellerDrawSummary({
    required this.financials,
    required this.onDrawDateChanged,
    required this.onPreviousDraw,
    required this.onNextDraw,
    required this.onRecordOwnerCashBack,
    super.key,
  });

  final SellerDrawFinancials financials;
  final ValueChanged<DateTime> onDrawDateChanged;
  final VoidCallback onPreviousDraw;
  final VoidCallback onNextDraw;
  final VoidCallback onRecordOwnerCashBack;

  @override
  Widget build(BuildContext context) {
    final issueDates = <DateTime, int>{};
    for (final issue in financials.issues) {
      final date = dateOnly(issue.issueDate);
      issueDates.update(
        date,
        (quantity) => quantity + issue.netQuantity,
        ifAbsent: () => issue.netQuantity,
      );
    }

    final collectionDates = <DateTime, int>{};
    for (final collection in financials.collections) {
      final date = dateOnly(collection.collectionDate);
      collectionDates.update(
        date,
        (amount) => amount + collection.amountCents,
        ifAbsent: () => collection.amountCents,
      );
    }

    final issueEntries = issueDates.entries.toList()
      ..sort((first, second) => first.key.compareTo(second.key));
    final collectionEntries = collectionDates.entries.toList()
      ..sort((first, second) => first.key.compareTo(second.key));

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Color(0xFFE7EBEF)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDateToolbar(context),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                horizontalMargin: 8,
                columnSpacing: 18,
                headingRowHeight: 38,
                dataRowMinHeight: 36,
                dataRowMaxHeight: 48,
                headingRowColor: WidgetStateProperty.all(
                  const Color(0xFFF0F3F7),
                ),
                columns: const [
                  DataColumn(label: Text('DESCRIPTION')),
                  DataColumn(label: Text('DATE')),
                  DataColumn(label: Text('TICKETS / AMOUNT')),
                  DataColumn(label: Text('TOTAL')),
                ],
                rows: [
                  _row(
                    description: 'Ticket Date',
                    date: _date(context, financials.drawDate),
                    amount: '—',
                    total: '',
                    strong: true,
                  ),
                  for (final entry in issueEntries)
                    _row(
                      description: 'Issue Date (Tickets Issued)',
                      date: _date(context, entry.key),
                      amount: '${entry.value}',
                      total: '',
                    ),
                  _row(
                    description: 'Total Tickets',
                    date: '',
                    amount: '',
                    total: '${financials.totalTickets}',
                    background: const Color(0xFFE5EEFC),
                    strong: true,
                  ),
                  for (final entry in collectionEntries)
                    _row(
                      description: 'Cash Back (Money Collected)',
                      date: _date(context, entry.key),
                      amount: formatLkrCents(entry.value),
                      total: '',
                    ),
                  _row(
                    description: 'Total Cash',
                    date: '',
                    amount: '',
                    total: formatLkrCents(financials.cashCollectedCents),
                    background: const Color(0xFFE0F5E7),
                    strong: true,
                  ),
                  _row(
                    description: 'Daily Arrears',
                    date: _date(context, financials.drawDate),
                    amount: _arrearsFormula(),
                    total: formatLkrCents(financials.dailyArrearsCents),
                    foreground: financials.dailyArrearsCents < 0
                        ? const Color(0xFFCC3027)
                        : const Color(0xFF203449),
                    background: financials.dailyArrearsCents < 0
                        ? const Color(0xFFFFF1F0)
                        : null,
                    strong: true,
                  ),
                  DataRow(
                    color: WidgetStateProperty.all(const Color(0xFFF5FAF7)),
                    cells: [
                      const DataCell(
                        Text(
                          'Owner Cash Back (To Seller)',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const DataCell(Text('Authorized')),
                      const DataCell(Text('Separate owner payout')),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatLkrCents(financials.ownerCashBackCents),
                              style: const TextStyle(
                                color: Color(0xFF147C70),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: 'Record authorized owner cash back',
                              visualDensity: VisualDensity.compact,
                              onPressed: onRecordOwnerCashBack,
                              icon: const Icon(
                                Icons.add_circle_outline,
                                size: 18,
                                color: Color(0xFF147C70),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  _row(
                    description: 'Returns Amount',
                    date: '',
                    amount: '',
                    total: formatLkrCents(financials.returnsAmountCents),
                  ),
                  _row(
                    description: 'Total Amount to Get',
                    date: '',
                    amount: '',
                    total: formatLkrCents(financials.amountToGetCents),
                    background: const Color(0xFFE0F5E7),
                    foreground: const Color(0xFF147C70),
                    strong: true,
                  ),
                  _row(
                    description: 'Total Arrears (Cumulative)',
                    date: '',
                    amount: financials.priorCumulativeArrearsCents == 0
                        ? 'No previous draw balance'
                        : 'Previous ${formatLkrCents(financials.priorCumulativeArrearsCents)}',
                    total: formatLkrCents(financials.cumulativeArrearsCents),
                    background: const Color(0xFFE5EEFC),
                    foreground: financials.cumulativeArrearsCents < 0
                        ? const Color(0xFFCC3027)
                        : const Color(0xFF244F9A),
                    strong: true,
                  ),
                ],
              ),
            ),
            if (financials.sellerCreditCents > 0) ...[
              const SizedBox(height: 9),
              Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 15,
                    color: Color(0xFF8A65C7),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Seller credit: ${formatLkrCents(financials.sellerCreditCents)}. A negative arrears balance is not money owed by the seller.',
                      style: const TextStyle(
                        color: Color(0xFF6D50A6),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateToolbar(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'Ticket Draw Date',
          style: TextStyle(
            color: Color(0xFF203449),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        OutlinedButton.icon(
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: financials.drawDate,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) onDrawDateChanged(dateOnly(picked));
          },
          icon: const Icon(Icons.calendar_month_outlined, size: 17),
          label: Text(_date(context, financials.drawDate)),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF203449),
            side: const BorderSide(color: Color(0xFFDCE3EA)),
            visualDensity: VisualDensity.compact,
          ),
        ),
        IconButton.outlined(
          tooltip: 'Previous draw date',
          onPressed: onPreviousDraw,
          icon: const Icon(Icons.chevron_left, color: Color(0xFF426FC3)),
        ),
        IconButton.outlined(
          tooltip: 'Next draw date',
          onPressed: onNextDraw,
          icon: const Icon(Icons.chevron_right, color: Color(0xFF426FC3)),
        ),
      ],
    );
  }

  String _date(BuildContext context, DateTime date) => formatAppDate(date);

  String _arrearsFormula() {
    final unitValues = financials.issues
        .map((issue) => issue.ticketPriceCents - issue.commissionPerTicketCents)
        .toSet();
    if (financials.issues.isNotEmpty && unitValues.length == 1) {
      return '(${formatLkrCents(unitValues.single)} × ${financials.totalTickets}) - ${formatLkrCents(financials.cashCollectedCents)}';
    }
    return '${formatLkrCents(financials.netPayableCents)} - ${formatLkrCents(financials.cashCollectedCents)}';
  }

  DataRow _row({
    required String description,
    required String date,
    required String amount,
    required String total,
    Color? background,
    Color? foreground,
    bool strong = false,
  }) {
    final style = TextStyle(
      color: foreground ?? const Color(0xFF203449),
      fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
      fontSize: 11,
    );
    return DataRow(
      color: background == null ? null : WidgetStateProperty.all(background),
      cells: [
        DataCell(Text(description, style: style)),
        DataCell(Text(date, style: style)),
        DataCell(Text(amount, style: style)),
        DataCell(Text(total, style: style)),
      ],
    );
  }
}
