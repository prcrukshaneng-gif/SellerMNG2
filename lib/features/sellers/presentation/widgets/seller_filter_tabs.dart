import 'package:material_ui/material_ui.dart';

enum SellerFilter {
  all('All Sellers'),
  previousDay('Previous Day'),
  today('Selling Today'),
  nextDay('Next Day'),
  inactive('Inactive');

  const SellerFilter(this.label);

  final String label;
}

class SellerFilterTabs extends StatelessWidget {
  const SellerFilterTabs({
    required this.selectedFilter,
    required this.counts,
    required this.onSelected,
    super.key,
  });

  final SellerFilter selectedFilter;
  final Map<SellerFilter, int> counts;
  final ValueChanged<SellerFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: SellerFilter.values.map((filter) {
          final selected = selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              selected: selected,
              showCheckmark: false,
              onSelected: (_) => onSelected(filter),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(filter.label),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? Colors.white.withValues(alpha: 0.2)
                          : const Color(0xFFEDF1F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${counts[filter] ?? 0}',
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : const Color(0xFF607184),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              selectedColor: const Color(0xFF17324D),
              backgroundColor: Colors.white,
              side: BorderSide(
                color: selected
                    ? const Color(0xFF17324D)
                    : const Color(0xFFE1E7EC),
              ),
              labelStyle: TextStyle(
                color: selected ? Colors.white : const Color(0xFF45576A),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            ),
          );
        }).toList(),
      ),
    );
  }
}
