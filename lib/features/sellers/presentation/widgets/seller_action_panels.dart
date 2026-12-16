import 'package:material_ui/material_ui.dart';

class SellerActionPanels extends StatelessWidget {
  const SellerActionPanels({
    required this.onTicketPreset,
    required this.onCollectionPreset,
    super.key,
  });

  final ValueChanged<TicketActionPreset> onTicketPreset;
  final ValueChanged<CollectionActionPreset> onCollectionPreset;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ActionPanel(
          title: 'Add Tickets',
          subtitle: '(Issue to Seller)',
          icon: Icons.receipt_long_outlined,
          actions: [
            _QuickAction(
              label: 'Today\nTickets',
              icon: Icons.calendar_today_outlined,
              color: const Color(0xFF426FC3),
              background: const Color(0xFFEAF1FF),
              onTap: () => onTicketPreset(TicketActionPreset.today),
            ),
            _QuickAction(
              label: 'Tomorrow\nTickets',
              icon: Icons.event_outlined,
              color: const Color(0xFF2585C6),
              background: Colors.white,
              onTap: () => onTicketPreset(TicketActionPreset.tomorrow),
            ),
            _QuickAction(
              label: 'Day After\nTomorrow',
              icon: Icons.event_repeat_outlined,
              color: const Color(0xFF2585C6),
              background: Colors.white,
              onTap: () => onTicketPreset(TicketActionPreset.dayAfterTomorrow),
            ),
            _QuickAction(
              label: 'Special\nTickets',
              icon: Icons.star_outline,
              color: const Color(0xFF8A49D6),
              background: const Color(0xFFF7F0FF),
              onTap: () => onTicketPreset(TicketActionPreset.special),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _ActionPanel(
          title: 'Receive Money',
          subtitle: '(Cash Collection)',
          icon: Icons.storefront_outlined,
          actions: [
            _QuickAction(
              label: 'Today\nMoney',
              icon: Icons.calendar_today_outlined,
              color: const Color(0xFF159A8A),
              background: const Color(0xFFE5F8EA),
              onTap: () => onCollectionPreset(CollectionActionPreset.today),
            ),
            _QuickAction(
              label: 'Yesterday\nMoney',
              icon: Icons.event_outlined,
              color: const Color(0xFF2585C6),
              background: Colors.white,
              onTap: () => onCollectionPreset(CollectionActionPreset.yesterday),
            ),
            _QuickAction(
              label: 'Day Before\nYesterday',
              icon: Icons.event_repeat_outlined,
              color: const Color(0xFF2585C6),
              background: Colors.white,
              onTap: () =>
                  onCollectionPreset(CollectionActionPreset.dayBeforeYesterday),
            ),
            _QuickAction(
              label: 'Select\nDate',
              icon: Icons.calendar_month_outlined,
              color: const Color(0xFF2585C6),
              background: Colors.white,
              onTap: () =>
                  onCollectionPreset(CollectionActionPreset.selectDate),
            ),
            _QuickAction(
              label: 'Special\nTickets',
              icon: Icons.star_outline,
              color: const Color(0xFF8A49D6),
              background: const Color(0xFFF7F0FF),
              onTap: () => onCollectionPreset(CollectionActionPreset.special),
            ),
          ],
        ),
      ],
    );
  }
}

enum TicketActionPreset { today, tomorrow, dayAfterTomorrow, special }

enum CollectionActionPreset {
  today,
  yesterday,
  dayBeforeYesterday,
  selectDate,
  special,
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.actions,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<_QuickAction> actions;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE7EBEF)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: const Color(0xFF17324D)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF203449),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF526477),
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 520
                    ? actions.length
                    : constraints.maxWidth >= 360
                    ? (actions.length == 5 ? 5 : 4)
                    : actions.length == 5
                    ? 3
                    : 2;
                const spacing = 7.0;
                final width =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: actions
                      .map((action) => SizedBox(width: width, child: action))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: color.withValues(
                alpha: background == Colors.white ? 0.18 : 0.35,
              ),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
