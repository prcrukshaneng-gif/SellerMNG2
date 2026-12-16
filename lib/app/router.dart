import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/collections/presentation/cash_collections_page.dart';
import '../features/placeholder/presentation/module_placeholder_screen.dart';
import '../features/sellers/presentation/seller_details_page.dart';
import '../features/sellers/presentation/seller_management_page.dart';
import '../features/tickets/presentation/tickets_page.dart';
import '../features/reports/presentation/reports_page.dart';
import 'app_shell.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/dashboard',
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/sellers',
          builder: (context, state) => const SellerManagementPage(),
          routes: [
            GoRoute(
              path: ':sellerId',
              builder: (context, state) => SellerDetailsPage(
                sellerId: state.pathParameters['sellerId']!,
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/tickets',
          builder: (context, state) => const TicketsPage(),
        ),
        GoRoute(
          path: '/collections',
          builder: (context, state) => const CashCollectionsPage(),
        ),
        GoRoute(
          path: '/reports',
          builder: (context, state) => const ReportsPage(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const ModulePlaceholderScreen(
            title: 'System settings',
            description: 'Company details, lottery products, users, permissions, and audit history.',
            icon: Icons.settings_outlined,
          ),
        ),
      ],
    ),
  ],
);
