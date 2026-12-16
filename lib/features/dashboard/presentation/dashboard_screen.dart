import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final dashboardMetricsProvider = Provider<List<DashboardMetric>>((ref) {
  return const [
    DashboardMetric(
      title: 'Active sellers',
      value: '128',
      detail: '+8 this month',
      icon: Icons.people_alt_outlined,
      color: Color(0xFF4F72C8),
    ),
    DashboardMetric(
      title: 'Tickets issued today',
      value: '4,860',
      detail: 'LKR 486,000 value',
      icon: Icons.confirmation_number_outlined,
      color: Color(0xFF159A8A),
    ),
    DashboardMetric(
      title: 'Cash collected today',
      value: 'LKR 352,400',
      detail: '24 collections',
      icon: Icons.account_balance_wallet_outlined,
      color: Color(0xFFE29A3B),
    ),
    DashboardMetric(
      title: 'Outstanding balance',
      value: 'LKR 133,600',
      detail: 'Across 18 sellers',
      icon: Icons.pending_actions_outlined,
      color: Color(0xFFCC6C62),
    ),
  ];
});

final recentTransactionsProvider = Provider<List<DashboardTransaction>>((ref) {
  return const [
    DashboardTransaction(
      seller: 'Nimal Perera',
      reference: 'Collection · #COL-1042',
      amount: 'LKR 18,500',
      time: '10:42 AM',
      status: 'Completed',
    ),
    DashboardTransaction(
      seller: 'Kumari Fernando',
      reference: 'Ticket issue · #TKT-2088',
      amount: 'LKR 32,000',
      time: '10:18 AM',
      status: 'Issued',
    ),
    DashboardTransaction(
      seller: 'Saman Jayasuriya',
      reference: 'Collection · #COL-1041',
      amount: 'LKR 12,000',
      time: '09:56 AM',
      status: 'Completed',
    ),
    DashboardTransaction(
      seller: 'Anusha Silva',
      reference: 'Ticket issue · #TKT-2087',
      amount: 'LKR 24,500',
      time: '09:32 AM',
      status: 'Issued',
    ),
  ];
});

class DashboardMetric {
  const DashboardMetric({
    required this.title,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;
}

class DashboardTransaction {
  const DashboardTransaction({
    required this.seller,
    required this.reference,
    required this.amount,
    required this.time,
    required this.status,
  });

  final String seller;
  final String reference;
  final String amount;
  final String time;
  final String status;
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = ref.watch(dashboardMetricsProvider);
    final transactions = ref.watch(recentTransactionsProvider);

    return ListView(
      padding: const EdgeInsets.all(28),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dashboard',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF203449),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Here is your business overview for today.',
                  style: TextStyle(color: Color(0xFF718096)),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE9F4F2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline, size: 16, color: Color(0xFF147C70)),
                  SizedBox(width: 6),
                  Text(
                    'Sample data',
                    style: TextStyle(
                      color: Color(0xFF147C70),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1100
                ? 4
                : constraints.maxWidth >= 680
                ? 2
                : 1;
            const spacing = 16.0;
            final cardWidth =
                (constraints.maxWidth - (spacing * (columns - 1))) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final metric in metrics)
                  SizedBox(
                    width: cardWidth,
                    child: _MetricCard(metric: metric),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        const _ActivityChartCard(),
        const SizedBox(height: 24),
        _RecentTransactionsCard(transactions: transactions),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final DashboardMetric metric;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE7EBEF)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    metric.title,
                    style: const TextStyle(
                      color: Color(0xFF718096),
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: metric.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(metric.icon, size: 19, color: metric.color),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              metric.value,
              style: const TextStyle(
                color: Color(0xFF203449),
                fontSize: 23,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              metric.detail,
              style: const TextStyle(color: Color(0xFF8794A2), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityChartCard extends StatelessWidget {
  const _ActivityChartCard();

  @override
  Widget build(BuildContext context) {
    const ticketColor = Color(0xFF4F72C8);
    const collectionColor = Color(0xFF159A8A);

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE7EBEF)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily activity',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF203449),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Ticket issues and cash collections',
                        style: TextStyle(
                          color: Color(0xFF8794A2),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _ChartLegend(color: ticketColor, label: 'Tickets'),
                const SizedBox(width: 16),
                _ChartLegend(color: collectionColor, label: 'Collections'),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 190,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: 6,
                  minY: 0,
                  maxY: 5,
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (value) =>
                        FlLine(color: const Color(0xFFE7EBEF), strokeWidth: 1),
                  ),
                  lineBarsData: [
                    _chartLine(ticketColor, const [
                      FlSpot(0, 2.2),
                      FlSpot(1, 3.1),
                      FlSpot(2, 2.7),
                      FlSpot(3, 3.8),
                      FlSpot(4, 3.2),
                      FlSpot(5, 4.2),
                      FlSpot(6, 4.5),
                    ]),
                    _chartLine(collectionColor, const [
                      FlSpot(0, 1.4),
                      FlSpot(1, 2.1),
                      FlSpot(2, 1.8),
                      FlSpot(3, 2.5),
                      FlSpot(4, 2.2),
                      FlSpot(5, 3.1),
                      FlSpot(6, 2.8),
                    ]),
                  ],
                ),
                duration: const Duration(milliseconds: 250),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 14, right: 14, top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ChartAxisLabel('Mon'),
                  _ChartAxisLabel('Tue'),
                  _ChartAxisLabel('Wed'),
                  _ChartAxisLabel('Thu'),
                  _ChartAxisLabel('Fri'),
                  _ChartAxisLabel('Sat'),
                  _ChartAxisLabel('Sun'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartBarData _chartLine(Color color, List<FlSpot> spots) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: 3,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        color: color.withValues(alpha: 0.07),
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF718096), fontSize: 12),
        ),
      ],
    );
  }
}

class _ChartAxisLabel extends StatelessWidget {
  const _ChartAxisLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(color: Color(0xFF8794A2), fontSize: 11),
    );
  }
}

class _RecentTransactionsCard extends StatelessWidget {
  const _RecentTransactionsCard({required this.transactions});

  final List<DashboardTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE7EBEF)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent transactions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF203449),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                horizontalMargin: 0,
                columnSpacing: 44,
                headingRowHeight: 40,
                dataRowMinHeight: 54,
                dataRowMaxHeight: 58,
                columns: const [
                  DataColumn(label: Text('SELLER')),
                  DataColumn(label: Text('TRANSACTION')),
                  DataColumn(label: Text('AMOUNT')),
                  DataColumn(label: Text('TIME')),
                  DataColumn(label: Text('STATUS')),
                ],
                rows: transactions.map((transaction) {
                  final isCollection = transaction.status == 'Completed';
                  final statusColor = isCollection
                      ? const Color(0xFF147C70)
                      : const Color(0xFF4F72C8);

                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          transaction.seller,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      DataCell(Text(transaction.reference)),
                      DataCell(
                        Text(
                          transaction.amount,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      DataCell(Text(transaction.time)),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            transaction.status,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
