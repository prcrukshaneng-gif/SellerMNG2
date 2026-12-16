import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/date_format.dart';
import '../../sellers/application/seller_providers.dart';
import '../../sellers/domain/seller.dart';
import '../../sellers/domain/seller_financials.dart';
import '../../tickets/application/ticket_report_service.dart';
import '../../tickets/data/ticket_report_exporter.dart';
import '../application/collection_report_service.dart';
import 'collection_dialogs.dart';

class CashCollectionsPage extends ConsumerStatefulWidget {
  const CashCollectionsPage({super.key});

  @override
  ConsumerState<CashCollectionsPage> createState() =>
      _CashCollectionsPageState();
}

class _CashCollectionsPageState extends ConsumerState<CashCollectionsPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  DateTime? _selectedDrawDate;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collectionDate = ref.watch(collectionDateProvider);
    final reportState = ref.watch(collectionReportProvider(collectionDate));
    return reportState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFCC3027), size: 38),
            const SizedBox(height: 10),
            const Text('Cash collections could not be loaded.'),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () =>
                  ref.invalidate(collectionReportProvider(collectionDate)),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (report) => _buildReport(report),
    );
  }

  Widget _buildReport(CollectionReport report) {
    final selectedDrawDate =
        _selectedDrawDate ??
        (report.relatedDrawDates.isEmpty
            ? report.collectionDate
            : report.relatedDrawDates.last);
    final matchingRows = report.rows
        .where(
          (row) => row.seller.fullName.toLowerCase().contains(
            _searchQuery.trim().toLowerCase(),
          ),
        )
        .toList();
    final tableTotal = matchingRows.fold<int>(
      0,
      (total, row) => total + row.collection.amountCents,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        _buildHeader(report.collectionDate),
        const SizedBox(height: 16),
        _buildSummaryCards(report, selectedDrawDate),
        const SizedBox(height: 16),
        _buildTable(report, matchingRows, tableTotal),
      ],
    );
  }

  Widget _buildHeader(DateTime date) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final heading = const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cash Collections',
              style: TextStyle(
                color: Color(0xFF0E2542),
                fontSize: 29,
                height: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Seller wise money collection for ticket sales.',
              style: TextStyle(color: Color(0xFF405978), fontSize: 13),
            ),
          ],
        );
        final controls = Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Collection Date',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            OutlinedButton.icon(
              key: const ValueKey('collection-date-picker'),
              onPressed: () => _pickCollectionDate(date),
              icon: const Icon(Icons.calendar_month_outlined, size: 18),
              label: Text(_formatDate(date)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF203449),
                side: const BorderSide(color: Color(0xFFD5DEE8)),
                minimumSize: const Size(172, 46),
              ),
            ),
            IconButton.outlined(
              tooltip: 'Previous collection date',
              onPressed: () =>
                  _setCollectionDate(date.subtract(const Duration(days: 1))),
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton.outlined(
              tooltip: 'Next collection date',
              onPressed: () =>
                  _setCollectionDate(date.add(const Duration(days: 1))),
              icon: const Icon(Icons.chevron_right),
            ),
            FilledButton.icon(
              key: const ValueKey('add-collection'),
              onPressed: _addCollection,
              icon: const Icon(Icons.add),
              label: const Text('Add Collection'),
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
        if (constraints.maxWidth < 1040) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [heading, const SizedBox(height: 14), controls],
          );
        }
        return Row(
          children: [
            Expanded(child: heading),
            const SizedBox(width: 16),
            controls,
          ],
        );
      },
    );
  }

  Widget _buildSummaryCards(CollectionReport report, DateTime drawDate) {
    final cards = <_CollectionCardData>[
      _CollectionCardData(
        title: 'Total Collection (This Date)',
        value: formatLkrCents(report.totalCollectionCents),
        icon: Icons.payments_outlined,
        color: const Color(0xFF0A9F50),
        tint: const Color(0xFFE8F9ED),
      ),
      _CollectionCardData(
        title: 'Sellers Collected',
        value: '${report.sellersCollected}',
        icon: Icons.groups_2_outlined,
        color: const Color(0xFF813DE5),
        tint: const Color(0xFFF1EAFE),
      ),
      _CollectionCardData(
        title: 'Collection Count',
        value: '${report.collectionCount}',
        icon: Icons.receipt_long_outlined,
        color: const Color(0xFF1284D3),
        tint: const Color(0xFFE7F3FC),
      ),
      _CollectionCardData(
        title: 'Total Collection (Draw Wise)',
        value: formatLkrCents(report.totalForDraw(drawDate)),
        subtitle: 'For Draw: ${_formatDate(drawDate)}',
        icon: Icons.calendar_month_outlined,
        color: const Color(0xFFE86A00),
        tint: const Color(0xFFFFF2E7),
        onSelectDate: () => _pickRelatedDrawDate(drawDate),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1220 ? 4 : 2;
        const spacing = 14.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map(
                (data) => SizedBox(
                  width: width,
                  child: _CollectionCard(data: data),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildTable(
    CollectionReport report,
    List<CollectionReportRow> rows,
    int totalCents,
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final title = Row(
                  children: [
                    const Icon(
                      Icons.payments_outlined,
                      color: Color(0xFF17324D),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Cash Collection Summary - Collection Date: ${_formatDate(report.collectionDate)}',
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
                      key: const ValueKey('export-collections'),
                      onPressed: () => _exportReport(report, rows, totalCents),
                      icon: const Icon(
                        Icons.table_view_outlined,
                        color: Color(0xFF078450),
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
                if (constraints.maxWidth < 850) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [title, const SizedBox(height: 12), tools],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: title),
                    const SizedBox(width: 14),
                    tools,
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            if (rows.isEmpty)
              _emptyState()
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 1110),
                  child: DataTable(
                    horizontalMargin: 10,
                    columnSpacing: 18,
                    headingRowHeight: 48,
                    dataRowMinHeight: 46,
                    dataRowMaxHeight: 54,
                    headingRowColor: WidgetStateProperty.all(
                      const Color(0xFFEEF2F7),
                    ),
                    columns: const [
                      DataColumn(label: Text('#')),
                      DataColumn(label: Text('Seller Name')),
                      DataColumn(label: Text('Collection Date')),
                      DataColumn(label: Text('Related Draw Date')),
                      DataColumn(
                        numeric: true,
                        label: Text('Amount Collected\n(LKR)'),
                      ),
                      DataColumn(label: Text('Notes')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: [
                      for (final entry in rows.indexed)
                        _collectionRow(entry.$1 + 1, entry.$2),
                      _totalRow(totalCents),
                    ],
                  ),
                ),
              ),
            if (rows.isEmpty && _searchQuery.isNotEmpty)
              TextButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                child: const Text('Clear search'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 42),
    child: Column(
      children: [
        Icon(Icons.inbox_outlined, color: Color(0xFF92A0AE), size: 38),
        SizedBox(height: 8),
        Text(
          'No collections for this date.',
          style: TextStyle(color: Color(0xFF66788A)),
        ),
      ],
    ),
  );

  DataRow _collectionRow(int number, CollectionReportRow row) {
    final collection = row.collection;
    return DataRow(
      cells: [
        DataCell(Text('$number')),
        DataCell(
          InkWell(
            key: ValueKey('collection-seller-${row.seller.id}'),
            onTap: () => context.push('/sellers/${row.seller.id}'),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SellerAvatar(seller: row.seller),
                  const SizedBox(width: 9),
                  Text(
                    row.seller.fullName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
        DataCell(Text(_formatDate(collection.collectionDate))),
        DataCell(
          Text(
            collection.drawDate == null
                ? '—'
                : _formatDate(collection.drawDate!),
          ),
        ),
        DataCell(
          Text(
            _formatAmount(collection.amountCents),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        DataCell(
          SizedBox(
            width: 170,
            child: Text(
              collection.notes.isEmpty ? '—' : collection.notes,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton.outlined(
                key: ValueKey('view-collection-${collection.id}'),
                tooltip: 'View collection',
                onPressed: () =>
                    showCollectionDetails(context: context, row: row),
                icon: const Icon(Icons.visibility_outlined, size: 18),
                style: IconButton.styleFrom(
                  foregroundColor: const Color(0xFF2463EB),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.outlined(
                key: ValueKey('edit-collection-${collection.id}'),
                tooltip: 'Edit collection',
                onPressed: () => _editCollection(row),
                icon: const Icon(Icons.edit_outlined, size: 18),
                style: IconButton.styleFrom(
                  foregroundColor: const Color(0xFF17324D),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  DataRow _totalRow(int totalCents) => DataRow(
    color: WidgetStateProperty.all(const Color(0xFFE4F7E9)),
    cells: [
      const DataCell(Text('')),
      const DataCell(
        Text(
          'Total',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      const DataCell(Text('')),
      const DataCell(Text('')),
      DataCell(
        Text(
          formatLkrCents(totalCents),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      const DataCell(Text('')),
      const DataCell(Text('')),
    ],
  );

  Future<void> _pickCollectionDate(DateTime currentDate) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select collection date',
    );
    if (selected != null) _setCollectionDate(selected);
  }

  void _setCollectionDate(DateTime date) {
    ref.read(collectionDateProvider.notifier).setDate(date);
  }

  Future<void> _pickRelatedDrawDate(DateTime currentDate) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select draw date for the draw-wise total',
    );
    if (selected != null && mounted) {
      setState(() => _selectedDrawDate = dateOnly(selected));
    }
  }

  Future<void> _addCollection() async {
    try {
      final sellers = await ref.read(sellerControllerProvider.future);
      if (!mounted) return;
      final report = await ref.read(
        collectionReportProvider(ref.read(collectionDateProvider)).future,
      );
      if (!mounted) return;
      final result = await showCollectionEditor(
        context: context,
        sellers: sellers,
        initialCollectionDate: ref.read(collectionDateProvider),
        availableDrawDates: report.relatedDrawDates,
      );
      if (result == null || !mounted) return;
      await ref
          .read(sellerRepositoryProvider)
          .addCollection(result.seller.id, result.draft);
      _refreshAfterChange(result.seller.id);
      if (mounted) _showMessage('Collection recorded successfully.');
    } on Object catch (error) {
      if (mounted) _showError('Could not save collection: $error');
    }
  }

  Future<void> _editCollection(CollectionReportRow row) async {
    try {
      final sellers = await ref.read(sellerControllerProvider.future);
      if (!mounted) return;
      final report = await ref.read(
        collectionReportProvider(ref.read(collectionDateProvider)).future,
      );
      if (!mounted) return;
      final result = await showCollectionEditor(
        context: context,
        sellers: sellers,
        initialCollectionDate: row.collection.collectionDate,
        availableDrawDates: report.relatedDrawDates,
        existing: row,
      );
      if (result == null || !mounted) return;
      await ref
          .read(sellerRepositoryProvider)
          .updateCollection(
            sellerId: row.seller.id,
            collectionId: row.collection.id,
            collection: result.draft,
          );
      _refreshAfterChange(row.seller.id);
      if (mounted) {
        _showMessage(
          'Collection updated; the previous value was kept in the audit history.',
        );
      }
    } on Object catch (error) {
      if (mounted) _showError('Could not update collection: $error');
    }
  }

  void _refreshAfterChange(String sellerId) {
    ref.invalidate(collectionReportProvider);
    ref.invalidate(sellerLedgerProvider(sellerId));
    ref.invalidate(ticketReportProvider);
  }

  void _exportReport(
    CollectionReport report,
    List<CollectionReportRow> rows,
    int totalCents,
  ) {
    final buffer = StringBuffer()
      ..writeln('<?xml version="1.0"?>')
      ..writeln('<?mso-application progid="Excel.Sheet"?>')
      ..writeln(
        '<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">',
      )
      ..writeln('<Worksheet ss:Name="Collections"><Table>')
      ..writeln(
        _excelRow(['Collection Date', _formatDate(report.collectionDate)]),
      )
      ..writeln(
        _excelRow([
          'Seller Name',
          'Collection Date',
          'Related Draw Date',
          'Amount Collected (LKR)',
          'Notes',
        ]),
      );
    for (final row in rows) {
      buffer.writeln(
        _excelRow([
          row.seller.fullName,
          _formatDate(row.collection.collectionDate),
          row.collection.drawDate == null
              ? ''
              : _formatDate(row.collection.drawDate!),
          _formatAmount(row.collection.amountCents),
          row.collection.notes,
        ]),
      );
    }
    buffer
      ..writeln(_excelRow(['Total', '', '', _formatAmount(totalCents), '']))
      ..writeln('</Table></Worksheet></Workbook>');
    downloadTicketReport(
      'cash-collections-${report.collectionDate.year}-${report.collectionDate.month.toString().padLeft(2, '0')}-${report.collectionDate.day.toString().padLeft(2, '0')}.xls',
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFB63D35),
      ),
    );
  }
}

class _CollectionCardData {
  const _CollectionCardData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.tint,
    this.subtitle,
    this.onSelectDate,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color tint;
  final String? subtitle;
  final VoidCallback? onSelectDate;
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.data});

  final _CollectionCardData data;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 120),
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
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: data.tint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(data.icon, color: data.color, size: 30),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                data.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF142B49),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              if (data.subtitle != null)
                InkWell(
                  onTap: data.onSelectDate,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      data.subtitle!,
                      style: const TextStyle(
                        color: Color(0xFF405978),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                data.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF0E2542),
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SellerAvatar extends StatelessWidget {
  const _SellerAvatar({required this.seller});

  final Seller seller;

  @override
  Widget build(BuildContext context) {
    final photo = seller.photoBytes;
    final initials = seller.fullName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return CircleAvatar(
      radius: 19,
      backgroundColor: const Color(0xFFE1EAF1),
      foregroundImage: photo == null ? null : MemoryImage(photo),
      child: photo == null
          ? Text(
              initials,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            )
          : null,
    );
  }
}

String _formatDate(DateTime date) => formatAppDate(date);

String _formatAmount(int cents) {
  final formatted = formatLkrCents(cents);
  return formatted.startsWith('LKR ') ? formatted.substring(4) : formatted;
}
