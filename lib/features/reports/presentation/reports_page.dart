import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/date_format.dart';
import '../../sellers/domain/seller_financials.dart';
import '../../sellers/domain/seller.dart' show dateOnly, sameCalendarDate;
import '../application/reconciliation_service.dart';
import '../domain/reconciliation.dart';
import 'board_receipt_dialog.dart';

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  static const _tabs = <_ReportTabData>[
    _ReportTabData('Draw Reconciliation', Icons.balance_outlined),
    _ReportTabData('Seller Summary', Icons.groups_outlined),
    _ReportTabData('Ticket Issue Report', Icons.confirmation_number_outlined),
    _ReportTabData('Collection Report', Icons.payments_outlined),
    _ReportTabData('Returns Report', Icons.undo_rounded),
    _ReportTabData('Daily Summary', Icons.bar_chart_outlined),
  ];

  DateTime _drawDate = DateTime(2026, 12, 13);
  DateTime _issuePeriodStart = DateTime(2026, 12, 10);
  DateTime _issuePeriodEnd = DateTime(2026, 12, 13);
  String? _lotteryType;
  String _selectedTab = 'Draw Reconciliation';
  bool _isUploadingProof = false;
  late ReconciliationQuery _appliedQuery = _query;

  ReconciliationQuery get _query => ReconciliationQuery(
    drawDate: _drawDate,
    issuePeriodStart: _issuePeriodStart,
    issuePeriodEnd: _issuePeriodEnd,
    lotteryType: _lotteryType,
  );

  @override
  Widget build(BuildContext context) {
    if (_selectedTab != 'Draw Reconciliation') {
      return _buildComingSoon();
    }
    final reportState = ref.watch(reconciliationReportProvider(_appliedQuery));
    final historyState = ref.watch(reconciliationHistoryProvider);
    final proofState = ref.watch(reconciliationProofsProvider(_drawDate));

    return reportState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _errorState(
        'Reconciliation report could not be loaded.',
        onRetry: () =>
            ref.invalidate(reconciliationReportProvider(_appliedQuery)),
      ),
      data: (report) => historyState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _errorState(
          'Reconciliation history could not be loaded.',
          onRetry: () => ref.invalidate(reconciliationHistoryProvider),
        ),
        data: (history) => proofState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _errorState(
            'Board proof images could not be loaded.',
            onRetry: () =>
                ref.invalidate(reconciliationProofsProvider(_drawDate)),
          ),
          data: (proofs) => _buildReconciliation(report, history, proofs),
        ),
      ),
    );
  }

  Widget _buildReconciliation(
    ReconciliationReport report,
    List<ReconciliationReport> history,
    List<BoardProof> proofs,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        _buildTitle(),
        const SizedBox(height: 11),
        _buildTabs(),
        const SizedBox(height: 9),
        _buildFilters(report.availableLotteryTypes),
        const SizedBox(height: 9),
        _buildSummaryCards(report),
        const SizedBox(height: 9),
        _buildDetailSections(report, proofs),
        const SizedBox(height: 10),
        _buildHistory(history),
      ],
    );
  }

  Widget _buildTitle() => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Reports',
        style: TextStyle(
          color: Color(0xFF0E2542),
          fontSize: 28,
          height: 1.05,
          fontWeight: FontWeight.w800,
        ),
      ),
      SizedBox(height: 3),
      Text(
        'Reconciliation and analysis reports for lottery operations.',
        style: TextStyle(color: Color(0xFF405978), fontSize: 13),
      ),
    ],
  );

  Widget _buildTabs() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: _tabs.map((tab) {
        final selected = _selectedTab == tab.label;
        return Padding(
          padding: const EdgeInsets.only(right: 9),
          child: SizedBox(
            width: 200,
            child: selected
                ? FilledButton.icon(
                    onPressed: () => setState(() => _selectedTab = tab.label),
                    icon: Icon(tab.icon, size: 19),
                    label: Text(
                      tab.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF1264D9),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(43),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  )
                : OutlinedButton.icon(
                    onPressed: () => setState(() => _selectedTab = tab.label),
                    icon: Icon(tab.icon, size: 19),
                    label: Text(
                      tab.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0E2542),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFDCE4EA)),
                      minimumSize: const Size.fromHeight(43),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
          ),
        );
      }).toList(),
    ),
  );

  Widget _buildFilters(List<String> availableLotteries) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: const Color(0xFFE7ECF2)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0717324D),
          blurRadius: 10,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final controls = Wrap(
          spacing: 9,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Draw Date',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
            OutlinedButton.icon(
              key: const ValueKey('reconciliation-draw-date'),
              onPressed: _pickDrawDate,
              icon: const Icon(Icons.calendar_month_outlined, size: 16),
              label: Text(_dateLabel(_drawDate)),
              style: _filterButtonStyle(const Size(170, 40)),
            ),
            const SizedBox(width: 5),
            const Text(
              'Issue Period (Board)',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
            OutlinedButton.icon(
              key: const ValueKey('reconciliation-issue-period'),
              onPressed: _pickIssuePeriod,
              icon: const Icon(Icons.date_range_outlined, size: 16),
              label: Text(
                '${_dateLabel(_issuePeriodStart)}   →   ${_dateLabel(_issuePeriodEnd)}',
              ),
              style: _filterButtonStyle(const Size(270, 40)),
            ),
            const SizedBox(width: 5),
            const Text(
              'Lottery Type',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<String?>(
                key: ValueKey(
                  'lottery-type-${_lotteryType ?? 'all'}-${availableLotteries.join('|')}',
                ),
                initialValue: _lotteryType,
                isExpanded: true,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All Lottery Types'),
                  ),
                  ...availableLotteries.map(
                    (type) => DropdownMenuItem<String?>(
                      value: type,
                      child: Text(type),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _lotteryType = value;
                    _appliedQuery = _query;
                  });
                },
              ),
            ),
            FilledButton.icon(
              key: const ValueKey('generate-reconciliation'),
              onPressed: _generateReport,
              icon: const Icon(Icons.search, size: 18),
              label: const Text('Generate Report'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1264D9),
                foregroundColor: Colors.white,
                minimumSize: const Size(164, 42),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ],
        );
        return Align(alignment: Alignment.centerLeft, child: controls);
      },
    ),
  );

  ButtonStyle _filterButtonStyle(Size size) => OutlinedButton.styleFrom(
    foregroundColor: const Color(0xFF233A54),
    side: const BorderSide(color: Color(0xFFD8E1EA)),
    minimumSize: size,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
  );

  Widget _buildSummaryCards(ReconciliationReport report) {
    final ticketColor = _differenceColor(report.ticketError);
    final cashColor = _differenceColor(report.cashErrorCents);
    final cards = <_SummaryCardData>[
      _SummaryCardData(
        'Board Tickets Issued',
        _integer(report.boardTickets),
        Icons.confirmation_number_outlined,
        const Color(0xFF2878DD),
        const Color(0xFFEAF3FE),
      ),
      _SummaryCardData(
        'Tickets Issued to Sellers',
        _integer(report.sellerTickets),
        Icons.payments_outlined,
        const Color(0xFF078D45),
        const Color(0xFFE9F8ED),
      ),
      _SummaryCardData(
        'Ticket Error (Difference)',
        _signed(report.ticketError),
        Icons.balance_outlined,
        ticketColor,
        _differenceTint(report.ticketError),
        caption: '(Board − Sellers)',
      ),
      _SummaryCardData(
        'Board Cash (LKR)',
        formatLkrCents(report.boardCashCents),
        Icons.payments_outlined,
        const Color(0xFF078D45),
        const Color(0xFFE9F8ED),
      ),
      _SummaryCardData(
        'Seller Collections (LKR)',
        formatLkrCents(report.sellerCollectionsCents),
        Icons.account_balance_outlined,
        const Color(0xFF2878DD),
        const Color(0xFFEAF3FE),
      ),
      _SummaryCardData(
        'Cash Error (Difference)',
        formatLkrCents(report.cashErrorCents),
        Icons.balance_outlined,
        cashColor,
        _differenceTint(report.cashErrorCents),
        caption: '(Board − Sellers)',
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1500
            ? 6
            : constraints.maxWidth >= 930
            ? 3
            : 2;
        const gap = 10.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: cards
              .map(
                (card) => SizedBox(
                  width: width,
                  child: _SummaryCard(data: card),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildDetailSections(
    ReconciliationReport report,
    List<BoardProof> proofs,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final ticket = _ticketDetailCard(report);
      final bills = _proofsCard(proofs, report.drawDate);
      if (constraints.maxWidth < 1280) {
        return Column(children: [ticket, const SizedBox(height: 10), bills]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 4, child: ticket),
          const SizedBox(width: 10),
          Expanded(flex: 5, child: bills),
        ],
      );
    },
  );

  Widget _ticketDetailCard(ReconciliationReport report) => _DetailCard(
    title: 'Ticket Reconciliation — Draw: ${_dateLabel(report.drawDate)}',
    icon: Icons.confirmation_number_outlined,
    trailing: TextButton.icon(
      key: const ValueKey('add-board-receipt'),
      onPressed: () => _addBoardReceipt(report.availableLotteryTypes),
      icon: const Icon(Icons.add, size: 17),
      label: const Text('Enter tickets'),
    ),
    child: Column(
      children: [
        _reconcileLine(
          'Board tickets entered by owner (A)',
          _integer(report.boardTickets),
        ),
        _reconcileLine(
          'Total tickets issued to all sellers (B)',
          _integer(report.sellerTickets),
        ),
        _reconcileLine(
          'Ticket Error (A − B)',
          _signed(report.ticketError),
          emphasize: true,
          error: report.ticketError,
        ),
        const SizedBox(height: 7),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Board issue period: ${_dateLabel(_issuePeriodStart)} – ${_dateLabel(_issuePeriodEnd)}',
            style: const TextStyle(color: Color(0xFF7B8998), fontSize: 10),
          ),
        ),
      ],
    ),
  );

  Widget _proofsCard(List<BoardProof> proofs, DateTime drawDate) => _DetailCard(
    title: 'Board Bills / Proofs',
    icon: Icons.photo_library_outlined,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF3FE),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'Owner can attach a Board ticket issue photo for this draw.',
            style: TextStyle(color: Color(0xFF325A85), fontSize: 10),
          ),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final ticketProofs = proofs
                .where(
                  (proof) => proof.kind == BoardProofKind.ticketIssueStatement,
                )
                .toList();
            return SizedBox(
              width: constraints.maxWidth,
              child: _ProofKindSlot(
                title: 'Board ticket issue photo',
                proofs: ticketProofs,
                isUploading: _isUploadingProof,
                onAdd: () => _addBoardProof(
                  drawDate,
                  BoardProofKind.ticketIssueStatement,
                ),
                onDelete: _deleteBoardProof,
              ),
            );
          },
        ),
      ],
    ),
  );

  Widget _buildHistory(List<ReconciliationReport> history) {
    final byDate = {
      for (final report in history) dateOnly(report.drawDate): report,
    };
    final dates = <DateTime>{
      ...history.map((report) => dateOnly(report.drawDate)),
      dateOnly(_drawDate),
    }.toList()..sort((first, second) => second.compareTo(first));
    final visibleDates = dates.take(7).toList();
    final recorded = visibleDates
        .map((date) => byDate[date])
        .whereType<ReconciliationReport>()
        .toList();
    final totals = _HistoryTotals.fromReports(recorded);

    return Container(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE7ECF2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0717324D),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                color: Color(0xFF17324D),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Reconciliation History (Latest Draw Dates)',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: Color(0xFF0E2542),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF3FC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  visibleDates.isEmpty
                      ? 'No recorded draws'
                      : 'Showing ${visibleDates.length} recorded date${visibleDates.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                    color: Color(0xFF315785),
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          if (visibleDates.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No reconciliation records are available.',
                textAlign: TextAlign.center,
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                horizontalMargin: 8,
                columnSpacing: 16,
                headingRowHeight: 42,
                dataRowMinHeight: 33,
                dataRowMaxHeight: 42,
                headingRowColor: WidgetStateProperty.all(
                  const Color(0xFFEEF2F7),
                ),
                columns: const [
                  DataColumn(label: Text('#')),
                  DataColumn(label: Text('Draw Date')),
                  DataColumn(numeric: true, label: Text('Board Tickets\n(A)')),
                  DataColumn(numeric: true, label: Text('Seller Tickets\n(B)')),
                  DataColumn(
                    numeric: true,
                    label: Text('Ticket Error\n(A − B)'),
                  ),
                  DataColumn(numeric: true, label: Text('Board Cash\n(LKR)')),
                  DataColumn(
                    numeric: true,
                    label: Text('Seller Collections\n(LKR)'),
                  ),
                  DataColumn(numeric: true, label: Text('Cash Error\n(C − D)')),
                ],
                rows: [
                  for (final entry in visibleDates.indexed)
                    _historyRow(entry.$1 + 1, entry.$2, byDate[entry.$2]),
                  _historyTotalRow(totals),
                ],
              ),
            ),
          if (history.length < 7)
            const Padding(
              padding: EdgeInsets.only(top: 5),
              child: Text(
                'Only recorded draw dates are included; missing history is not shown as zero.',
                style: TextStyle(color: Color(0xFF83909D), fontSize: 10),
              ),
            ),
        ],
      ),
    );
  }

  DataRow _historyRow(int index, DateTime date, ReconciliationReport? report) {
    if (report == null) {
      return DataRow(
        cells: [
          DataCell(Text('$index')),
          DataCell(Text(_dateLabel(date))),
          const DataCell(Text('—')),
          const DataCell(Text('—')),
          const DataCell(Text('—')),
          const DataCell(Text('—')),
          const DataCell(Text('—')),
          const DataCell(Text('—')),
        ],
      );
    }
    return DataRow(
      selected: sameCalendarDate(report.drawDate, _drawDate),
      onSelectChanged: (_) {
        setState(() {
          _drawDate = dateOnly(report.drawDate);
          _appliedQuery = _query;
        });
      },
      cells: [
        DataCell(Text('$index')),
        DataCell(Text(_dateLabel(report.drawDate))),
        DataCell(Text(_integer(report.boardTickets))),
        DataCell(Text(_integer(report.sellerTickets))),
        DataCell(
          Text(
            _signed(report.ticketError),
            style: _errorStyle(report.ticketError),
          ),
        ),
        DataCell(Text(formatLkrCents(report.boardCashCents))),
        DataCell(Text(formatLkrCents(report.sellerCollectionsCents))),
        DataCell(
          Text(
            formatLkrCents(report.cashErrorCents),
            style: _errorStyle(report.cashErrorCents),
          ),
        ),
      ],
    );
  }

  DataRow _historyTotalRow(_HistoryTotals totals) => DataRow(
    color: WidgetStateProperty.all(const Color(0xFFE3F7E7)),
    cells: [
      const DataCell(Text('')),
      const DataCell(
        Text('Total (Recorded)', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      DataCell(
        Text(_integer(totals.boardTickets), style: _historyTotalStyle()),
      ),
      DataCell(
        Text(_integer(totals.sellerTickets), style: _historyTotalStyle()),
      ),
      DataCell(
        Text(
          _signed(totals.ticketError),
          style: _historyTotalStyle(
            color: _differenceColor(totals.ticketError),
          ),
        ),
      ),
      DataCell(
        Text(
          formatLkrCents(totals.boardCashCents),
          style: _historyTotalStyle(),
        ),
      ),
      DataCell(
        Text(
          formatLkrCents(totals.sellerCollectionsCents),
          style: _historyTotalStyle(),
        ),
      ),
      DataCell(
        Text(
          formatLkrCents(totals.cashErrorCents),
          style: _historyTotalStyle(
            color: _differenceColor(totals.cashErrorCents),
          ),
        ),
      ),
    ],
  );

  Widget _reconcileLine(
    String label,
    String value, {
    bool emphasize = false,
    int? error,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 5),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: emphasize ? _differenceTint(error ?? 0) : const Color(0xFFF5F7FA),
      borderRadius: BorderRadius.circular(7),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: emphasize
                  ? _differenceColor(error ?? 0)
                  : const Color(0xFF24364A),
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          value,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: emphasize
                ? _differenceColor(error ?? 0)
                : const Color(0xFF162A44),
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ],
    ),
  );

  Widget _buildComingSoon() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.description_outlined,
            size: 42,
            color: Color(0xFF7B8998),
          ),
          const SizedBox(height: 10),
          Text(
            '$_selectedTab is not available yet.',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () =>
                setState(() => _selectedTab = 'Draw Reconciliation'),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Return to Draw Reconciliation'),
          ),
        ],
      ),
    ),
  );

  Widget _errorState(String message, {required VoidCallback onRetry}) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.error_outline, size: 38, color: Color(0xFFB94438)),
        const SizedBox(height: 8),
        Text(message),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ],
    ),
  );

  Future<void> _pickDrawDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _drawDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select lottery draw date',
    );
    if (selected == null || !mounted) return;
    setState(() {
      _drawDate = dateOnly(selected);
      _appliedQuery = _query;
    });
  }

  Future<void> _pickIssuePeriod() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(
        start: _issuePeriodStart,
        end: _issuePeriodEnd,
      ),
      helpText: 'Select Lottery Board issue period',
    );
    if (range == null || !mounted) return;
    setState(() {
      _issuePeriodStart = dateOnly(range.start);
      _issuePeriodEnd = dateOnly(range.end);
    });
  }

  void _generateReport() {
    setState(() => _appliedQuery = _query);
    ref.invalidate(reconciliationReportProvider(_query));
  }

  Future<void> _addBoardReceipt(List<String> lotteryTypes) async {
    final draft = await showBoardReceiptDialog(
      context: context,
      drawDate: _drawDate,
      lotteryTypes: lotteryTypes,
    );
    if (draft == null || !mounted) return;
    try {
      await ref
          .read(reconciliationRepositoryProvider)
          .addBoardReceipt(
            drawDate: draft.drawDate,
            issueDate: draft.issueDate,
            lotteryType: draft.lotteryType,
            quantity: draft.quantity,
            notes: draft.notes,
          );
      _refreshReports();
      if (mounted) {
        _showMessage(
          'Board ticket receipt saved. Board cash was recalculated.',
        );
      }
    } on Object catch (error) {
      if (mounted) _showError('Could not save Board receipt: $error');
    }
  }

  Future<void> _addBoardProof(DateTime drawDate, BoardProofKind kind) async {
    if (_isUploadingProof) return;
    setState(() => _isUploadingProof = true);
    try {
      final files = await ImagePicker().pickMultiImage(imageQuality: 85);
      for (final file in files) {
        final extension = file.name.split('.').last.toLowerCase();
        if (!{'jpg', 'jpeg', 'png'}.contains(extension)) {
          _showError('${file.name}: choose a JPG or PNG image.');
          continue;
        }
        final bytes = await file.readAsBytes();
        if (bytes.lengthInBytes > 5 * 1024 * 1024) {
          _showError('${file.name}: the image exceeds 5 MB.');
          continue;
        }
        await ref
            .read(reconciliationRepositoryProvider)
            .addBoardProof(
              drawDate: drawDate,
              kind: kind,
              fileName: file.name,
              bytes: bytes,
            );
      }
      ref.invalidate(reconciliationProofsProvider(dateOnly(drawDate)));
    } on PlatformException catch (error) {
      if (mounted) {
        _showError(
          'Could not select bill images: ${error.message ?? error.code}',
        );
      }
    } on Object catch (error) {
      if (mounted) _showError('Could not save bill images: $error');
    } finally {
      if (mounted) setState(() => _isUploadingProof = false);
    }
  }

  Future<void> _deleteBoardProof(BoardProof proof) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Board proof?'),
        content: const Text(
          'This removes the selected photo from the local reconciliation session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(reconciliationRepositoryProvider).deleteBoardProof(proof.id);
    ref.invalidate(reconciliationProofsProvider(dateOnly(proof.drawDate)));
  }

  void _refreshReports() {
    ref.invalidate(reconciliationReportProvider);
    ref.invalidate(reconciliationHistoryProvider);
  }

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

class _ReportTabData {
  const _ReportTabData(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _SummaryCardData {
  const _SummaryCardData(
    this.title,
    this.value,
    this.icon,
    this.color,
    this.tint, {
    this.caption,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color tint;
  final String? caption;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.data});

  final _SummaryCardData data;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 78),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE5EBF1)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0717324D),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: data.tint,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(data.icon, color: data.color, size: 25),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF283B52),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                data.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: data.color,
                ),
              ),
              if (data.caption != null)
                Text(
                  data.caption!,
                  style: const TextStyle(fontSize: 9, color: Color(0xFF617184)),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE7ECF2)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0717324D),
          blurRadius: 9,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xFF17324D), size: 19),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF102944),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

class _ProofKindSlot extends StatelessWidget {
  const _ProofKindSlot({
    required this.title,
    required this.proofs,
    required this.isUploading,
    required this.onAdd,
    required this.onDelete,
  });

  final String title;
  final List<BoardProof> proofs;
  final bool isUploading;
  final VoidCallback onAdd;
  final ValueChanged<BoardProof> onDelete;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(7),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFBFD),
      border: Border.all(color: const Color(0xFFE5EBF1)),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: Color(0xFF40536A),
          ),
        ),
        const SizedBox(height: 5),
        if (proofs.isEmpty)
          OutlinedButton.icon(
            onPressed: isUploading ? null : onAdd,
            icon: isUploading
                ? const SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_upload_outlined, size: 17),
            label: const Text(
              'Add Bill Photo\nJPG, PNG · max 5 MB',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 9),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(110, 83),
              foregroundColor: const Color(0xFF286DC1),
              side: const BorderSide(
                color: Color(0xFFB9C9D8),
                style: BorderStyle.solid,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          )
        else
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              ...proofs.map(
                (proof) => _ProofThumbnail(
                  proof: proof,
                  onDelete: () => onDelete(proof),
                ),
              ),
              OutlinedButton(
                onPressed: isUploading ? null : onAdd,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(42, 68),
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(Icons.add_photo_alternate_outlined, size: 18),
              ),
            ],
          ),
      ],
    ),
  );
}

class _ProofThumbnail extends StatelessWidget {
  const _ProofThumbnail({required this.proof, required this.onDelete});

  final BoardProof proof;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 83,
    height: 76,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(7),
      child: Stack(
        fit: StackFit.expand,
        children: [
          InkWell(
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => Dialog(
                child: Stack(
                  children: [
                    InteractiveViewer(
                      child: Image.memory(proof.bytes, fit: BoxFit.contain),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton.filled(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            child: Image.memory(proof.bytes, fit: BoxFit.cover),
          ),
          Positioned(
            top: 1,
            right: 1,
            child: IconButton.filledTonal(
              tooltip: 'Delete Board proof',
              visualDensity: VisualDensity.compact,
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, size: 14),
              style: IconButton.styleFrom(
                minimumSize: const Size(25, 25),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
              color: const Color(0xB817324D),
              child: Text(
                proof.fileName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 8),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _HistoryTotals {
  const _HistoryTotals({
    required this.boardTickets,
    required this.sellerTickets,
    required this.ticketError,
    required this.boardCashCents,
    required this.sellerCollectionsCents,
    required this.cashErrorCents,
  });

  factory _HistoryTotals.fromReports(
    List<ReconciliationReport> reports,
  ) => _HistoryTotals(
    boardTickets: reports.fold(0, (sum, report) => sum + report.boardTickets),
    sellerTickets: reports.fold(0, (sum, report) => sum + report.sellerTickets),
    ticketError: reports.fold(0, (sum, report) => sum + report.ticketError),
    boardCashCents: reports.fold(
      0,
      (sum, report) => sum + report.boardCashCents,
    ),
    sellerCollectionsCents: reports.fold(
      0,
      (sum, report) => sum + report.sellerCollectionsCents,
    ),
    cashErrorCents: reports.fold(
      0,
      (sum, report) => sum + report.cashErrorCents,
    ),
  );

  final int boardTickets;
  final int sellerTickets;
  final int ticketError;
  final int boardCashCents;
  final int sellerCollectionsCents;
  final int cashErrorCents;
}

TextStyle _historyTotalStyle({Color color = const Color(0xFF102944)}) =>
    TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11);

TextStyle _errorStyle(int difference) => TextStyle(
  color: _differenceColor(difference),
  fontWeight: FontWeight.w700,
  fontSize: 10,
);

Color _differenceColor(int difference) => difference > 0
    ? const Color(0xFFC82722)
    : difference < 0
    ? const Color(0xFFE77900)
    : const Color(0xFF168440);

Color _differenceTint(int difference) => difference == 0
    ? const Color(0xFFEAF8EE)
    : difference < 0
    ? const Color(0xFFFFF3E4)
    : const Color(0xFFFFEEEE);

String _dateLabel(DateTime date) => formatAppDate(date);

String _integer(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final output = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) output.write(',');
    output.write(digits[index]);
  }
  return '${negative ? '-' : ''}${output.toString()}';
}

String _signed(int value) =>
    value > 0 ? '+${_integer(value)}' : _integer(value);
