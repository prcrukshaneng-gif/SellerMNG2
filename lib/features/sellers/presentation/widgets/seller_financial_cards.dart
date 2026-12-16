import 'package:material_ui/material_ui.dart';

import '../../domain/seller_financials.dart';

class SellerFinancialCards extends StatelessWidget {
  const SellerFinancialCards({required this.financials, super.key});

  final SellerDrawFinancials financials;

  @override
  Widget build(BuildContext context) {
    final dailyColor = financials.dailyArrearsCents < 0
        ? const Color(0xFFCC3027)
        : const Color(0xFFE29A3B);
    final cards = [
      _SummaryMetric(
        title: 'Total Tickets (This Draw)',
        value: '${financials.totalTickets}',
        icon: Icons.confirmation_number_outlined,
        color: const Color(0xFF426FC3),
      ),
      _SummaryMetric(
        title: 'Total Cash (This Draw)',
        value: formatLkrCents(financials.cashCollectedCents),
        icon: Icons.payments_outlined,
        color: const Color(0xFF159A8A),
      ),
      _SummaryMetric(
        title: 'Daily Arrears (This Draw)',
        value: formatLkrCents(financials.dailyArrearsCents),
        icon: Icons.functions,
        color: dailyColor,
        subtitle: financials.sellerCreditCents > 0
            ? 'Seller credit'
            : 'Seller balance',
      ),
      _SummaryMetric(
        title: 'Total Amount to Get',
        value: formatLkrCents(financials.amountToGetCents),
        icon: Icons.account_balance_wallet_outlined,
        color: const Color(0xFF159A8A),
        subtitle: 'Owner payout / authorized balance',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 450 ? 2 : 1;
        const spacing = 10.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map(
                (metric) => SizedBox(
                  width: width,
                  height: 92,
                  child: _MetricCard(metric: metric),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _SummaryMetric {
  const _SummaryMetric({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final _SummaryMetric metric;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: Color(0xFFE7EBEF)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: metric.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(metric.icon, size: 20, color: metric.color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    metric.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF405367),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      metric.value,
                      style: TextStyle(
                        color: metric.color,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (metric.subtitle != null)
                    Text(
                      metric.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF8794A2),
                        fontSize: 9,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
