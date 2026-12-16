import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/date_format.dart';
import '../application/seller_providers.dart';
import '../domain/seller.dart';
import '../domain/seller_summary.dart';
import 'add_seller_dialog.dart';
import 'widgets/seller_filter_tabs.dart';
import 'widgets/seller_list_row.dart';
import 'widgets/seller_profile_card.dart';
import 'widgets/seller_search_field.dart';
import 'widgets/seller_summary_card.dart';

enum _SellerViewMode { grid, list }

class SellerManagementPage extends ConsumerStatefulWidget {
  const SellerManagementPage({super.key});

  @override
  ConsumerState<SellerManagementPage> createState() =>
      _SellerManagementPageState();
}

class _SellerManagementPageState extends ConsumerState<SellerManagementPage> {
  final _searchController = TextEditingController();
  SellerFilter _selectedFilter = SellerFilter.all;
  _SellerViewMode _viewMode = _SellerViewMode.grid;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _selectBusinessDate(DateTime currentDate) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select business date',
    );
    if (selectedDate != null) {
      ref.read(businessDateProvider.notifier).setDate(selectedDate);
    }
  }

  Future<void> _addSeller() async {
    final draft = await showAddSellerDialog(context);
    if (draft == null || !mounted) return;

    final result = await ref
        .read(sellerControllerProvider.notifier)
        .addSeller(draft);
    if (!mounted) return;

    final seller = result.value;
    if (result.hasError || seller == null) {
      final errorMessage =
          result.error?.toString() ?? 'The seller could not be saved.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save seller: $errorMessage')),
      );
      return;
    }

    setState(() {
      _selectedFilter = SellerFilter.all;
      _searchQuery = '';
      _searchController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${seller.fullName} added as ${seller.id}.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sellersState = ref.watch(sellerControllerProvider);

    return sellersState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) =>
          _ErrorState(onRetry: () => ref.invalidate(sellerControllerProvider)),
      data: (sellers) {
        final assignments = ref.watch(sellerAssignmentsProvider);
        final businessDate = ref.watch(businessDateProvider);
        final summary = SellerSummary.calculate(
          sellers: sellers,
          assignments: assignments,
          businessDate: businessDate,
        );
        final counts = <SellerFilter, int>{
          SellerFilter.all: summary.totalSellers,
          SellerFilter.previousDay: summary.previousDaySellers,
          SellerFilter.today: summary.sellingToday,
          SellerFilter.nextDay: summary.nextDaySellers,
          SellerFilter.inactive: summary.inactiveSellers,
        };
        final visibleSellers = _filterSellers(sellers, summary);

        return _buildPage(
          sellers: visibleSellers,
          summary: summary,
          counts: counts,
          businessDate: businessDate,
        );
      },
    );
  }

  Widget _buildPage({
    required List<Seller> sellers,
    required SellerSummary summary,
    required Map<SellerFilter, int> counts,
    required DateTime businessDate,
  }) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
      children: [
        _buildPageHeader(businessDate),
        const SizedBox(height: 12),
        _buildMockDataNotice(),
        const SizedBox(height: 18),
        _buildSummaryCards(summary),
        const SizedBox(height: 24),
        SellerFilterTabs(
          selectedFilter: _selectedFilter,
          counts: counts,
          onSelected: (filter) {
            setState(() => _selectedFilter = filter);
          },
        ),
        const SizedBox(height: 16),
        _buildSearchAndViewControls(),
        const SizedBox(height: 16),
        if (sellers.isEmpty)
          _EmptyState(
            hasAnySeller: summary.totalSellers > 0,
            onAddSeller: _addSeller,
          )
        else if (_viewMode == _SellerViewMode.grid)
          _buildGrid(sellers)
        else
          _buildList(sellers),
      ],
    );
  }

  Widget _buildMockDataNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFE9F4F2),
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.info_outline, size: 16, color: Color(0xFF147C70)),
          SizedBox(width: 7),
          Flexible(
            child: Text(
              'Mock data · Changes are temporary and are not saved permanently.',
              style: TextStyle(
                color: Color(0xFF147C70),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageHeader(DateTime businessDate) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Seller Management',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF203449),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'View all registered sellers and their ticket assignments.',
                  style: TextStyle(color: Color(0xFF718096), fontSize: 13),
                ),
              ],
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _selectBusinessDate(businessDate),
                  icon: const Icon(Icons.calendar_today_outlined, size: 17),
                  label: Text(formatAppDate(businessDate)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF45576A),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFE1E7EC)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 14,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _addSeller,
                  icon: const Icon(Icons.person_add_alt_1, size: 18),
                  label: const Text('Add Seller'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF426FC3),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCards(SellerSummary summary) {
    final cards =
        <
          ({
            String title,
            String description,
            int value,
            IconData icon,
            Color color,
          })
        >[
          (
            title: 'Total Sellers',
            description: 'Total registered sellers',
            value: summary.totalSellers,
            icon: Icons.groups_outlined,
            color: const Color(0xFF4F72C8),
          ),
          (
            title: 'Active Sellers',
            description: 'Sellers with active status',
            value: summary.activeSellers,
            icon: Icons.check_circle_outline,
            color: const Color(0xFF159A8A),
          ),
          (
            title: 'Previous Day Sellers',
            description: 'Assigned for previous draw',
            value: summary.previousDaySellers,
            icon: Icons.history,
            color: const Color(0xFF8A65C7),
          ),
          (
            title: 'Selling Today',
            description: 'Assigned for today’s draw',
            value: summary.sellingToday,
            icon: Icons.confirmation_number_outlined,
            color: const Color(0xFF4F72C8),
          ),
          (
            title: 'Next Day Sellers',
            description: 'Assigned for next draw',
            value: summary.nextDaySellers,
            icon: Icons.event_available_outlined,
            color: const Color(0xFFE29A3B),
          ),
          (
            title: 'Inactive Sellers',
            description: 'Sellers with inactive status',
            value: summary.inactiveSellers,
            icon: Icons.person_off_outlined,
            color: const Color(0xFFCC6C62),
          ),
        ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1120
            ? 6
            : constraints.maxWidth >= 820
            ? 3
            : constraints.maxWidth >= 350
            ? 2
            : 1;
        const spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards.map((card) {
            return SizedBox(
              width: cardWidth,
              height: 126,
              child: SellerSummaryCard(
                title: card.title,
                description: card.description,
                value: card.value,
                icon: card.icon,
                accentColor: card.color,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildSearchAndViewControls() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final searchWidth = math.min(320.0, constraints.maxWidth);

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: searchWidth,
              child: SellerSearchField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),
            ),
            SegmentedButton<_SellerViewMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: _SellerViewMode.grid,
                  icon: Icon(Icons.grid_view_rounded, size: 17),
                  label: Text('Grid View'),
                ),
                ButtonSegment(
                  value: _SellerViewMode.list,
                  icon: Icon(Icons.view_list_rounded, size: 18),
                  label: Text('List View'),
                ),
              ],
              selected: {_viewMode},
              onSelectionChanged: (selection) {
                setState(() => _viewMode = selection.first);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildGrid(List<Seller> sellers) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sellers.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 195,
        mainAxisExtent: 226,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemBuilder: (context, index) {
        final seller = sellers[index];
        return SellerProfileCard(
          seller: seller,
          onTap: () => context.push('/sellers/${seller.id}'),
        );
      },
    );
  }

  Widget _buildList(List<Seller> sellers) {
    return Column(
      children: sellers.map((seller) {
        return SellerListRow(
          seller: seller,
          onTap: () => context.push('/sellers/${seller.id}'),
        );
      }).toList(),
    );
  }

  List<Seller> _filterSellers(List<Seller> sellers, SellerSummary summary) {
    final candidates = switch (_selectedFilter) {
      SellerFilter.all => sellers,
      SellerFilter.previousDay =>
        sellers
            .where((seller) => summary.previousDaySellerIds.contains(seller.id))
            .toList(),
      SellerFilter.today =>
        sellers
            .where((seller) => summary.todaySellerIds.contains(seller.id))
            .toList(),
      SellerFilter.nextDay =>
        sellers
            .where((seller) => summary.nextDaySellerIds.contains(seller.id))
            .toList(),
      SellerFilter.inactive =>
        sellers
            .where((seller) => seller.status == SellerStatus.inactive)
            .toList(),
    };

    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return candidates;
    return candidates
        .where((seller) => seller.fullName.toLowerCase().contains(query))
        .toList();
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 42,
              color: Color(0xFFCC6C62),
            ),
            const SizedBox(height: 12),
            const Text(
              'Seller data could not be loaded.',
              style: TextStyle(
                color: Color(0xFF203449),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasAnySeller, required this.onAddSeller});

  final bool hasAnySeller;
  final VoidCallback onAddSeller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE7EBEF)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Icon(Icons.people_outline, size: 42, color: Color(0xFF9AA6B2)),
          const SizedBox(height: 12),
          Text(
            hasAnySeller ? 'No sellers match your search.' : 'No sellers yet.',
            style: const TextStyle(
              color: Color(0xFF203449),
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!hasAnySeller) ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onAddSeller,
              icon: const Icon(Icons.person_add_alt_1, size: 18),
              label: const Text('Add Seller'),
            ),
          ],
        ],
      ),
    );
  }
}
