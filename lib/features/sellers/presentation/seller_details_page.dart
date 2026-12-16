import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/date_format.dart';
import '../application/seller_financial_service.dart';
import '../application/seller_providers.dart';
import '../data/seller_repository.dart';
import '../domain/seller.dart';
import '../domain/seller_financials.dart';
import 'seller_transaction_dialogs.dart';
import 'widgets/seller_action_panels.dart';
import 'widgets/seller_draw_summary.dart';
import 'widgets/seller_financial_cards.dart';
import 'widgets/seller_profile_panel.dart';
import 'widgets/seller_proof_gallery.dart';

class SellerDetailsPage extends ConsumerStatefulWidget {
  const SellerDetailsPage({required this.sellerId, super.key});

  final String sellerId;

  @override
  ConsumerState<SellerDetailsPage> createState() => _SellerDetailsPageState();
}

class _SellerDetailsPageState extends ConsumerState<SellerDetailsPage> {
  DateTime? _selectedDrawDate;
  bool _isUploadingProofs = false;

  @override
  Widget build(BuildContext context) {
    final sellerState = ref.watch(sellerByIdProvider(widget.sellerId));
    final ledgerState = ref.watch(sellerLedgerProvider(widget.sellerId));

    return sellerState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _ErrorPanel(
        message: 'Seller details could not be loaded.',
        onRetry: () => ref.invalidate(sellerByIdProvider(widget.sellerId)),
      ),
      data: (seller) {
        if (seller == null) {
          return _NotFoundPanel(onBack: _backToSellers);
        }
        return ledgerState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _ErrorPanel(
            message: 'Seller financial records could not be loaded.',
            onRetry: () =>
                ref.invalidate(sellerLedgerProvider(widget.sellerId)),
          ),
          data: (ledger) {
            if (ledger.sellerId != widget.sellerId) {
              return _ErrorPanel(
                message: 'Seller financial records do not match this seller.',
                onRetry: () =>
                    ref.invalidate(sellerLedgerProvider(widget.sellerId)),
              );
            }

            final drawDate = _getSelectedDrawDate(ledger);
            final financials = const SellerFinancialService().forDraw(
              drawDate: drawDate,
              issues: ledger.issues,
              collections: ledger.collections,
              ownerCashBacks: ledger.ownerCashBacks,
              returns: ledger.returns,
            );
            return _buildDetails(seller, ledger, financials);
          },
        );
      },
    );
  }

  DateTime _getSelectedDrawDate(SellerFinancialLedger ledger) {
    final current = _selectedDrawDate;
    if (current != null) return dateOnly(current);

    final now = dateOnly(DateTime.now());
    final availableDates =
        ledger.issues
            .where((issue) => issue.isValid && !issue.drawDate.isAfter(now))
            .map((issue) => dateOnly(issue.drawDate))
            .toSet()
            .toList()
          ..sort();

    _selectedDrawDate = availableDates.isEmpty ? now : availableDates.last;
    return _selectedDrawDate!;
  }

  Widget _buildDetails(
    Seller seller,
    SellerFinancialLedger ledger,
    SellerDrawFinancials financials,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        _buildBreadcrumb(seller),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 1040) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildLeftColumn(seller, financials),
                  const SizedBox(height: 12),
                  _buildRightColumn(seller, ledger, financials),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: _buildLeftColumn(seller, financials)),
                const SizedBox(width: 14),
                Expanded(
                  flex: 8,
                  child: _buildRightColumn(seller, ledger, financials),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildBreadcrumb(Seller seller) {
    return Wrap(
      spacing: 7,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton(
          tooltip: 'Back to Sellers',
          onPressed: _backToSellers,
          icon: const Icon(Icons.arrow_back, size: 19),
          style: IconButton.styleFrom(
            foregroundColor: const Color(0xFF426FC3),
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFE1E7EC)),
          ),
        ),
        TextButton(onPressed: _backToSellers, child: const Text('Sellers')),
        const Icon(Icons.chevron_right, size: 17, color: Color(0xFF8A98A6)),
        Text(
          seller.fullName,
          style: const TextStyle(
            color: Color(0xFF203449),
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildLeftColumn(Seller seller, SellerDrawFinancials financials) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SellerProfilePanel(seller: seller),
        const SizedBox(height: 10),
        SellerFinancialCards(financials: financials),
        const SizedBox(height: 10),
        SellerActionPanels(
          onTicketPreset: (preset) => _startTicketIssue(seller, preset),
          onCollectionPreset: (preset) =>
              _startCollection(seller, preset, financials),
        ),
      ],
    );
  }

  Widget _buildRightColumn(
    Seller seller,
    SellerFinancialLedger ledger,
    SellerDrawFinancials financials,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SellerDrawSummary(
          financials: financials,
          onDrawDateChanged: (date) {
            setState(() => _selectedDrawDate = dateOnly(date));
          },
          onPreviousDraw: () {
            setState(() {
              _selectedDrawDate = dateOnly(
                financials.drawDate.subtract(const Duration(days: 1)),
              );
            });
          },
          onNextDraw: () {
            setState(() {
              _selectedDrawDate = dateOnly(
                financials.drawDate.add(const Duration(days: 1)),
              );
            });
          },
          onRecordOwnerCashBack: () =>
              _recordOwnerCashBack(seller, financials.drawDate),
        ),
        const SizedBox(height: 12),
        SellerProofGallery(
          proofs: ledger.proofs,
          isUploading: _isUploadingProofs,
          onAddPhotos: () =>
              _addProofPhotos(seller: seller, drawDate: financials.drawDate),
          onDeleteProof: (proof) => _deleteProof(seller, proof),
        ),
      ],
    );
  }

  Future<void> _startTicketIssue(
    Seller seller,
    TicketActionPreset preset,
  ) async {
    final today = dateOnly(DateTime.now());
    late DateTime drawDate;
    switch (preset) {
      case TicketActionPreset.today:
        drawDate = today;
      case TicketActionPreset.tomorrow:
        drawDate = today.add(const Duration(days: 1));
      case TicketActionPreset.dayAfterTomorrow:
        drawDate = today.add(const Duration(days: 2));
      case TicketActionPreset.special:
        final selected = await showDatePicker(
          context: context,
          initialDate: _selectedDrawDate ?? today,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          helpText: 'Select special ticket draw date',
        );
        if (selected == null || !mounted) return;
        drawDate = dateOnly(selected);
    }

    final issues = await showTicketIssueDialog(
      context: context,
      seller: seller,
      initialDrawDate: drawDate,
    );
    if (issues == null || !mounted) return;

    try {
      await ref
          .read(sellerRepositoryProvider)
          .addTicketIssue(seller.id, issues);
      _refreshLedger(seller.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${issues.length} ticket issue line${issues.length == 1 ? '' : 's'} added.',
          ),
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      _showError('Could not save ticket issue: $error');
    }
  }

  Future<void> _startCollection(
    Seller seller,
    CollectionActionPreset preset,
    SellerDrawFinancials financials,
  ) async {
    final today = dateOnly(DateTime.now());
    var collectionDate = today;
    var requireDrawDate = preset == CollectionActionPreset.special;

    switch (preset) {
      case CollectionActionPreset.today:
        collectionDate = today;
      case CollectionActionPreset.yesterday:
        collectionDate = today.subtract(const Duration(days: 1));
      case CollectionActionPreset.dayBeforeYesterday:
        collectionDate = today.subtract(const Duration(days: 2));
      case CollectionActionPreset.selectDate:
        final selected = await showDatePicker(
          context: context,
          initialDate: today,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          helpText: 'Select collection date',
        );
        if (selected == null || !mounted) return;
        collectionDate = dateOnly(selected);
      case CollectionActionPreset.special:
        collectionDate = today;
    }

    final drawDates =
        ref
            .read(sellerLedgerProvider(seller.id))
            .value
            ?.issues
            .map((issue) => dateOnly(issue.drawDate))
            .toSet()
            .toList() ??
        <DateTime>[];
    drawDates.sort();

    final collection = await showCollectionDialog(
      context: context,
      seller: seller,
      initialCollectionDate: collectionDate,
      availableDrawDates: drawDates,
      requireDrawDate: requireDrawDate,
    );
    if (collection == null || !mounted) return;
    if (requireDrawDate && collection.drawDate == null) {
      _showError('Select the draw date this special collection relates to.');
      return;
    }

    try {
      await ref
          .read(sellerRepositoryProvider)
          .addCollection(seller.id, collection);
      _refreshLedger(seller.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Collection recorded successfully.')),
      );
    } on Object catch (error) {
      if (!mounted) return;
      _showError('Could not save collection: $error');
    }
  }

  Future<void> _recordOwnerCashBack(Seller seller, DateTime drawDate) async {
    final controller = TextEditingController();
    final amountCents = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Record owner cash back'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Seller: ${seller.fullName}\nDraw date: ${formatAppDate(drawDate)}',
              style: const TextStyle(color: Color(0xFF718096), fontSize: 12),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Authorized amount (LKR)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This records a separate owner-to-seller payout, not a seller collection.',
              style: TextStyle(color: Color(0xFF718096), fontSize: 11),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              try {
                final amount = parseLkrCents(controller.text);
                if (amount <= 0) {
                  throw const FormatException(
                    'Amount must be greater than zero.',
                  );
                }
                Navigator.pop(context, amount);
              } on FormatException catch (error) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(error.message)));
              }
            },
            child: const Text('Record'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (amountCents == null || !mounted) return;

    try {
      await ref
          .read(sellerRepositoryProvider)
          .recordOwnerCashBack(
            sellerId: seller.id,
            drawDate: drawDate,
            amountCents: amountCents,
          );
      _refreshLedger(seller.id);
      if (mounted) {
        _showMessage('Authorized owner cash back recorded.');
      }
    } on Object catch (error) {
      if (mounted) _showError('Could not record owner cash back: $error');
    }
  }

  Future<void> _addProofPhotos({
    required Seller seller,
    required DateTime drawDate,
  }) async {
    if (_isUploadingProofs) return;
    setState(() => _isUploadingProofs = true);
    try {
      final picker = ImagePicker();
      final selectedFiles = await picker.pickMultiImage(imageQuality: 85);
      for (final file in selectedFiles) {
        final extension = file.name.split('.').last.toLowerCase();
        if (!{'jpg', 'jpeg', 'png'}.contains(extension)) {
          _showError('${file.name}: select a JPG or PNG image.');
          continue;
        }
        final bytes = await file.readAsBytes();
        if (bytes.lengthInBytes > 5 * 1024 * 1024) {
          _showError('${file.name}: image exceeds 5 MB.');
          continue;
        }
        await ref
            .read(sellerRepositoryProvider)
            .addProof(
              sellerId: seller.id,
              fileName: file.name,
              bytes: bytes,
              drawDate: drawDate,
            );
      }
      _refreshLedger(seller.id);
    } on PlatformException catch (error) {
      if (mounted) {
        _showError(
          'Could not select proof images: ${error.message ?? error.code}',
        );
      }
    } on Object catch (error) {
      if (mounted) _showError('Could not add proof images: $error');
    } finally {
      if (mounted) setState(() => _isUploadingProofs = false);
    }
  }

  Future<void> _deleteProof(Seller seller, SellerProof proof) async {
    try {
      await ref.read(sellerRepositoryProvider).deleteProof(seller.id, proof.id);
      _refreshLedger(seller.id);
      if (mounted) _showMessage('Proof removed from this mock session.');
    } on Object catch (error) {
      if (mounted) _showError('Could not delete proof: $error');
    }
  }

  void _refreshLedger(String sellerId) {
    ref.invalidate(sellerLedgerProvider(sellerId));
    ref.invalidate(sellerAssignmentsProvider);
  }

  void _backToSellers() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/sellers');
    }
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

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40, color: Color(0xFFCC6C62)),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotFoundPanel extends StatelessWidget {
  const _NotFoundPanel({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.person_search_outlined,
              size: 42,
              color: Color(0xFF8794A2),
            ),
            const SizedBox(height: 10),
            const Text(
              'Seller not found',
              style: TextStyle(
                color: Color(0xFF203449),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'No seller record matches this ID.',
              style: TextStyle(color: Color(0xFF718096)),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to Sellers'),
            ),
          ],
        ),
      ),
    );
  }
}
