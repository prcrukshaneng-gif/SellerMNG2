import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  static const _destinations = <_Destination>[
    _Destination(
      label: 'Dashboard',
      location: '/dashboard',
      icon: Icons.dashboard_outlined,
    ),
    _Destination(
      label: 'Sellers',
      location: '/sellers',
      icon: Icons.people_alt_outlined,
    ),
    _Destination(
      label: 'Tickets',
      location: '/tickets',
      icon: Icons.confirmation_number_outlined,
    ),
    _Destination(
      label: 'Collections',
      location: '/collections',
      icon: Icons.account_balance_wallet_outlined,
    ),
    _Destination(
      label: 'Reports',
      location: '/reports',
      icon: Icons.bar_chart_outlined,
    ),
    _Destination(
      label: 'Settings',
      location: '/settings',
      icon: Icons.settings_outlined,
    ),
  ];

  int get _selectedIndex {
    final index = _destinations.indexWhere(
      (destination) =>
          destination.location == location ||
          location.startsWith('${destination.location}/'),
    );
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 760;

        return Scaffold(
          body: SafeArea(
            child: isMobile
                ? Column(children: [Expanded(child: child)])
                : Row(
                    children: [
                      _Sidebar(
                        destinations: _destinations,
                        selectedIndex: _selectedIndex,
                      ),
                      Expanded(child: child),
                    ],
                  ),
          ),
          bottomNavigationBar: isMobile
              ? NavigationBar(
                  selectedIndex: _selectedIndex.clamp(0, 4),
                  onDestinationSelected: (index) {
                    context.go(_destinations[index].location);
                  },
                  destinations: _destinations.take(5).map((destination) {
                    return NavigationDestination(
                      icon: Icon(destination.icon),
                      label: destination.label,
                    );
                  }).toList(),
                )
              : null,
        );
      },
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.destinations, required this.selectedIndex});

  final List<_Destination> destinations;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 248,
      color: const Color(0xFF17324D),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Brand(dark: true),
          const SizedBox(height: 36),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'WORKSPACE',
              style: TextStyle(
                color: Color(0xFF9FB2C4),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...destinations.asMap().entries.map((entry) {
            final index = entry.key;
            final destination = entry.value;
            final selected = index == selectedIndex;

            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: _SidebarItem(destination: destination, selected: selected),
            );
          }),
          const Spacer(),
          const Divider(color: Color(0xFF385168)),
          const SizedBox(height: 12),
          const Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: Color(0xFF42617B),
                child: Text(
                  'O',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Owner account',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Administrator',
                      style: TextStyle(color: Color(0xFFB4C3D0), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.destination, required this.selected});

  final _Destination destination;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFF294863) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => context.go(destination.location),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(
                destination.icon,
                size: 20,
                color: selected ? Colors.white : const Color(0xFFB4C3D0),
              ),
              const SizedBox(width: 12),
              Text(
                destination.label,
                style: TextStyle(
                  color: selected ? Colors.white : const Color(0xFFB4C3D0),
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({this.dark = false});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final textColor = dark ? Colors.white : const Color(0xFF17324D);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFF159A8A),
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(
            Icons.confirmation_number_outlined,
            color: Colors.white,
            size: 21,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Seller Manager',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              Text(
                'LOTTERY OPERATIONS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: dark
                      ? const Color(0xFFB4C3D0)
                      : const Color(0xFF718096),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Destination {
  const _Destination({
    required this.label,
    required this.location,
    required this.icon,
  });

  final String label;
  final String location;
  final IconData icon;
}
