import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/date_format.dart';
import '../../sellers/application/seller_providers.dart';
import '../../sellers/domain/seller.dart';
import '../../sellers/domain/seller_financials.dart';
import '../../sellers/presentation/seller_transaction_dialogs.dart';
import '../application/ticket_report_service.dart';
import '../data/ticket_report_exporter.dart';

class TicketsPage extends ConsumerStatefulWidget {
  const TicketsPage({super.key});

  @override
  ConsumerState<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends ConsumerState<TicketsPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drawDate = ref.watch(ticketDrawDateProvider);
    final reportState = ref.watch(ticketReportProvider(drawDate));

    return reportState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFCC3027), size: 38),
            const SizedBox(height: 10),
            const Text('Ticket report could not be loaded.'),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => ref.invalidate(ticketReportProvider(drawDate)),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (report) => _buildReport(context, report),
    );
  }

  Widget _buildReport(BuildContext context, TicketReport report) {
    final visibleRows = report.sellers
        .where(
          (row) => row.seller.fullName.toLowerCase().contains(
            _searchQuery.trim().toLowerCase(),
          ),
        )
        .toList();
    final totals = _TicketTotals.fromRows(visibleRows);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        _buildPageHeader(report.drawDate),
        const SizedBox(height: 16),
        _buildSummaryCards(report),
        const SizedBox(height: 16),
        _buildTableCard(report, visibleRows, totals),
      ],
    );
  }

  Widget _buildPageHeader(DateTime drawDate) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 980;
        final controls = Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Draw Date',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            OutlinedButton.icon(
              key: const ValueKey('ticket-draw-date-picker'),
              onPressed: () => _pickDrawDate(drawDate),
              icon: const Icon(Icons.calendar_month_outlined, size: 18),
              label: Text(_formatDate(drawDate)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF203449),
                side: const BorderSide(color: Color(0xFFD5DEE8)),
                minimumSize: const Size(172, 46),
              ),
            ),
            IconButton.outlined(
              tooltip: 'Previous draw date',
              onPressed: () =>
                  _changeDrawDate(drawDate.subtract(const Duration(days: 1))),
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton.outlined(
              tooltip: 'Next draw date',
              onPressed: () =>
                  _changeDrawDate(drawDate.add(const Duration(days: 1))),
              icon: const Icon(Icons.chevron_right),
            ),
            FilledButton.icon(
              onPressed: _addTicketIssue,
              icon: const Icon(Icons.add),
              label: const Text('Add Ticket Issue'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2463EB),
                foregroundColor: Colors.white,
                minimumSize: const Size(176, 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ],
        );

        final heading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Tickets',
              style: TextStyle(
                color: Color(0xFF0E2542),
                fontSize: 29,
                height: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Seller wise ticket sales, money collection, daily areas and returns.',
              style: TextStyle(color: Color(0xFF405978), fontSize: 13),
            ),
          ],
        );

        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [heading, const SizedBox(height: 14), controls],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: heading),
            const SizedBox(width: 18),
            controls,
          ],
        );
      },
    );
  }

  Widget _buildSummaryCards(TicketReport report) {
    final cards = <_TicketSummaryCardData>[
      _TicketSummaryCardData(
        title: 'Total Tickets',
        description: 'Total tickets sold for selected draw date',
        value: _groupNumber(report.totalTickets),
        icon: Icons.confirmation_number_outlined,
        tint: const Color(0xFF2463EB),
        surface: const Color(0xFFEAF1FF),
      ),
      _TicketSummaryCardData(
        title: 'Total Money',
        description: 'Money collected against selected draw',
        value: formatLkrCents(report.totalMoneyCollectedCents),
        icon: Icons.payments_outlined,
        tint: const Color(0xFF04966C),
        surface: const Color(0xFFE6F7F0),
      ),
      _TicketSummaryCardData(
        title: 'Daily Areas',
        description: 'Combined seller balance for selected draw',
        value: formatLkrCents(report.totalDailyAreasCents),
        icon: Icons.balance_outlined,
        tint: report.totalDailyAreasCents < 0
            ? const Color(0xFFE34C24)
            : const Color(0xFF04966C),
        surface: const Color(0xFFFFF2E9),
        isBalance: true,
      ),
      _TicketSummaryCardData(
        title: 'Returned Tickets',
        description: 'Approved returns for selected draw date',
        value: _groupNumber(report.totalReturnedTickets),
        icon: Icons.undo_rounded,
        tint: const Color(0xFF8538D6),
        surface: const Color(0xFFF3EAFE),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1220 ? 4 : 2;
        const gap = 14.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: cards.map((card) {
            return SizedBox(
              width: width,
              child: _TicketSummaryCard(data: card),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildTableCard(
    TicketReport report,
    List<SellerTicketSummary> rows,
    _TicketTotals totals,
  ) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE8EDF2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final title = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.confirmation_number_outlined,
                      color: Color(0xFF17324D),
                      size: 21,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        'Seller Ticket Summary - Draw Date: ${_formatDate(report.drawDate)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF0E2542),
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                    ),
                  ],
                );
                final tools = Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    SizedBox(
                      width: 270,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        decoration: InputDecoration(
                          hintText: 'Search seller name...',
                          prefixIcon: const Icon(Icons.search),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('export-ticket-report'),
                      onPressed: () => _exportReport(report, rows, totals),
                      icon: const Icon(
                        Icons.table_view_outlined,
                        color: Color(0xFF078450),
                        size: 19,
                      ),
                      label: const Text('Export'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF182A3B),
                        side: const BorderSide(color: Color(0xFFDCE4EA)),
                        minimumSize: const Size(104, 46),
                      ),
                    ),
                  ],
                );

                if (constraints.maxWidth < 800) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [title, const SizedBox(height: 12), tools],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: title),
                    const SizedBox(width: 16),
                    tools,
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            if (rows.isEmpty)
              _buildEmptyTableState()
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 930),
                  child: DataTable(
                    horizontalMargin: 12,
                    columnSpacing: 20,
                    headingRowHeight: 54,
                    dataRowMinHeight: 52,
                    dataRowMaxHeight: 58,
                    headingRowColor: WidgetStateProperty.all(
                      const Color(0xFFEEF2F7),
                    ),
                    columns: const [
                      DataColumn(label: Text('#')),
                      DataColumn(label: Text('Seller Name')),
                      DataColumn(
                        numeric: true,
                        label: Text('Total Tickets\n(Sale for Draw)'),
                      ),
                      DataColumn(
                        numeric: true,
                        label: Text('Total Money\n(Collected for Draw)'),
                      ),
                      DataColumn(
                        numeric: true,
                        label: Text(
                          'Daily Areas\n((Price - Commission) × Tickets - Money)',
                        ),
                      ),
                      DataColumn(
                        numeric: true,
                        label: Text('Returned Tickets'),
                      ),
                    ],
                    rows: [
                      for (final entry in rows.indexed)
                        _buildSellerRow(entry.$1 + 1, entry.$2),
                      _buildTotalRow(totals),
                    ],
                  ),
                ),
              ),
            if (rows.isEmpty && _searchQuery.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                  child: const Text('Clear search'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyTableState() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 42),
    child: Column(
      children: const [
        Icon(Icons.inbox_outlined, color: Color(0xFF92A0AE), size: 38),
        SizedBox(height: 8),
        Text(
          'No seller ticket activity for this draw date.',
          style: TextStyle(color: Color(0xFF66788A)),
        ),
      ],
    ),
  );

  DataRow _buildSellerRow(int number, SellerTicketSummary row) {
    final seller = row.seller;
    final areasStyle = TextStyle(
      color: row.dailyAreasCents < 0
          ? const Color(0xFFD91D17)
          : const Color(0xFF203449),
      fontWeight: FontWeight.w700,
    );
    return DataRow(
      cells: [
        DataCell(Text('$number')),
        DataCell(
          InkWell(
            key: ValueKey('ticket-seller-${seller.id}'),
            onTap: () => context.push('/sellers/${seller.id}'),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _sellerAvatar(seller: seller),
                  const SizedBox(width: 10),
                  Text(
                    seller.fullName,
                    style: const TextStyle(
                      color: Color(0xFF203449),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        DataCell(Text(_groupNumber(row.tickets))),
        DataCell(Text(formatLkrCents(row.moneyCollectedCents))),
        DataCell(Text(formatLkrCents(row.dailyAreasCents), style: areasStyle)),
        DataCell(Text(_groupNumber(row.returnedTickets))),
      ],
    );
  }

  DataRow _buildTotalRow(_TicketTotals totals) => DataRow(
    color: WidgetStateProperty.all(const Color(0xFFE4F7E9)),
    cells: [
      const DataCell(Text('')),
      const DataCell(
        Text(
          'Total',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      DataCell(Text(_groupNumber(totals.tickets), style: _totalStyle())),
      DataCell(Text(formatLkrCents(totals.moneyCents), style: _totalStyle())),
      DataCell(
        Text(
          formatLkrCents(totals.areasCents),
          style: _totalStyle(
            color: totals.areasCents < 0 ? const Color(0xFFD91D17) : null,
          ),
        ),
      ),
      DataCell(
        Text(_groupNumber(totals.returnedTickets), style: _totalStyle()),
      ),
    ],
  );

  TextStyle _totalStyle({Color? color}) => TextStyle(
    color: color ?? const Color(0xFF0E2542),
    fontWeight: FontWeight.w800,
    fontSize: 15,
  );

  Widget _sellerAvatar({required Seller seller}) {
    final photo = seller.photoBytes;
    final initials = seller.fullName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return CircleAvatar(
      radius: 19,
      backgroundColor: const Color(0xFFDCE6EE),
      foregroundImage: photo == null ? null : MemoryImage(photo),
      child: photo == null
          ? Text(
              initials,
              style: const TextStyle(
                color: Color(0xFF27445E),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }

  Future<void> _pickDrawDate(DateTime currentDate) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select ticket draw date',
    );
    if (selectedDate != null) _changeDrawDate(selectedDate);
  }

  void _changeDrawDate(DateTime date) {
    ref.read(ticketDrawDateProvider.notifier).setDate(date);
  }

  Future<void> _addTicketIssue() async {
    final sellers = await ref.read(sellerControllerProvider.future);
    if (!mounted) return;
    final seller = await showDialog<Seller>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose seller'),
        content: SizedBox(
          width: 420,
          child: ListView(
            shrinkWrap: true,
            children: sellers
                .map(
                  (seller) => ListTile(
                    leading: _sellerAvatar(seller: seller),
                    title: Text(seller.fullName),
                    subtitle: Text(seller.id),
                    onTap: () => Navigator.pop(context, seller),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
    if (seller == null || !mounted) return;

    final drafts = await showTicketIssueDialog(
      context: context,
      seller: seller,
      initialDrawDate: ref.read(ticketDrawDateProvider),
    );
    if (drafts == null || !mounted) return;
    try {
      await ref
          .read(sellerRepositoryProvider)
          .addTicketIssue(seller.id, drafts);
      ref.invalidate(ticketReportProvider(ref.read(ticketDrawDateProvider)));
      ref.invalidate(sellerLedgerProvider(seller.id));
      ref.invalidate(sellerAssignmentsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ticket issue added successfully.')),
        );
      }
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not add ticket issue: $error')),
        );
      }
    }
  }

  void _exportReport(
    TicketReport report,
    List<SellerTicketSummary> rows,
    _TicketTotals totals,
  ) {
    final buffer = StringBuffer()
      ..writeln('<?xml version="1.0"?>')
      ..writeln('<?mso-application progid="Excel.Sheet"?>')
      ..writeln(
        '<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">',
      )
      ..writeln('<Worksheet ss:Name="Tickets"><Table>')
      ..writeln(_excelRow(['Draw Date', _formatDate(report.drawDate)]))
      ..writeln(
        _excelRow([
          'Seller Name',
          'Seller ID',
          'Total Tickets',
          'Total Money (LKR)',
          'Daily Areas (LKR)',
          'Returned Tickets',
        ]),
      );
    for (final row in rows) {
      buffer.writeln(
        _excelRow([
          row.seller.fullName,
          row.seller.id,
          '${row.tickets}',
          (row.moneyCollectedCents / 100).toStringAsFixed(2),
          (row.dailyAreasCents / 100).toStringAsFixed(2),
          '${row.returnedTickets}',
        ]),
      );
    }
    buffer
      ..writeln(
        _excelRow([
          'Total',
          '',
          '${totals.tickets}',
          (totals.moneyCents / 100).toStringAsFixed(2),
          (totals.areasCents / 100).toStringAsFixed(2),
          '${totals.returnedTickets}',
        ]),
      )
      ..writeln('</Table></Worksheet></Workbook>');
    downloadTicketReport(
      'ticket-report-${report.drawDate.year}-${report.drawDate.month.toString().padLeft(2, '0')}-${report.drawDate.day.toString().padLeft(2, '0')}.xls',
      buffer.toString(),
    );
  }

  String _excelRow(List<String> values) =>
      '<Row>${values.map((value) => '<Cell><Data ss:Type="String">${_xmlEscape(value)}</Data></Cell>').join()}</Row>';

  String _xmlEscape(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}

class _TicketSummaryCardData {
  const _TicketSummaryCardData({
    required this.title,
    required this.description,
    required this.value,
    required this.icon,
    required this.tint,
    required this.surface,
    this.isBalance = false,
  });

  final String title;
  final String description;
  final String value;
  final IconData icon;
  final Color tint;
  final Color surface;
  final bool isBalance;
}

class _TicketSummaryCard extends StatelessWidget {
  const _TicketSummaryCard({required this.data});

  final _TicketSummaryCardData data;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 112),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: const Color(0xFFE8EDF2)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0A17324D),
          blurRadius: 12,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: data.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(data.icon, color: data.tint, size: 29),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                data.title,
                style: const TextStyle(
                  color: Color(0xFF142B49),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                data.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: data.isBalance && data.value.contains('-')
                      ? const Color(0xFFD91D17)
                      : const Color(0xFF0E2542),
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                data.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF8A98A6), fontSize: 10),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _TicketTotals {
  const _TicketTotals({
    required this.tickets,
    required this.moneyCents,
    required this.areasCents,
    required this.returnedTickets,
  });

  factory _TicketTotals.fromRows(
    List<SellerTicketSummary> rows,
  ) => _TicketTotals(
    tickets: rows.fold(0, (total, row) => total + row.tickets),
    moneyCents: rows.fold(0, (total, row) => total + row.moneyCollectedCents),
    areasCents: rows.fold(0, (total, row) => total + row.dailyAreasCents),
    returnedTickets: rows.fold(0, (total, row) => total + row.returnedTickets),
  );

  final int tickets;
  final int moneyCents;
  final int areasCents;
  final int returnedTickets;
}

String _formatDate(DateTime date) => formatAppDate(date);

String _groupNumber(int value) {
  final digits = value.toString();
  final grouped = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) grouped.write(',');
    grouped.write(digits[index]);
  }
  return grouped.toString();
}
