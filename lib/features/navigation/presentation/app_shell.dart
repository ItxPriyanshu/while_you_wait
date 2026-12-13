import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../counsellor/presentation/analytics_screen.dart';
import '../../counsellor/presentation/counsellor_dashboard.dart';
import '../../counsellor/presentation/student_detail_screen.dart';
import '../../workspace/application/workspace_controller.dart';
import '../../navigation/domain/app_page.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../student/presentation/appointment_screen.dart';
import '../../student/presentation/check_in_screen.dart';
import '../../student/presentation/student_dashboard.dart';
import '../../student/presentation/urgent_support_screen.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);

    final isCounsellor = state.role == AppRole.counsellor;
    final wide = MediaQuery.sizeOf(context).width >= 1120;
    final destinations = isCounsellor
        ? const [
            _Destination(
              'Overview',
              Icons.dashboard_outlined,
              AppPage.counsellorDashboard,
            ),
            _Destination(
              'Review case',
              Icons.assignment_outlined,
              AppPage.studentDetail,
            ),
            _Destination(
              'Analytics',
              Icons.bar_chart_outlined,
              AppPage.analytics,
            ),
          ]
        : const [
            _Destination('Home', Icons.home_outlined, AppPage.studentDashboard),
            _Destination(
              'Appointment',
              Icons.event_outlined,
              AppPage.appointment,
            ),
            _Destination(
              'Privacy',
              Icons.lock_outline_rounded,
              AppPage.settings,
            ),
          ];
    final selectedIndex = destinations.indexWhere(
      (item) => item.page == state.page,
    );
    final activeIndex = selectedIndex < 0 ? 0 : selectedIndex;

    return Scaffold(
      appBar: AppBar(
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.navy,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: AppTheme.green,
                size: 21,
              ),
            ),
            if (MediaQuery.sizeOf(context).width > 460) ...[
              const SizedBox(width: 12),
              const Text(
                'While You Wait',
                style: TextStyle(
                  color: AppTheme.navy,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.45,
                ),
              ),
            ],
          ],
        ),
        actions: [
          PopupMenuButton<AppRole>(
            tooltip: 'Switch workspace',
            onSelected: controller.switchRole,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: AppRole.student,
                child: Text('Student workspace'),
              ),
              const PopupMenuItem(
                value: AppRole.counsellor,
                child: Text('Counsellor workspace'),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: isCounsellor
                            ? AppTheme.surfaceGreen
                            : AppTheme.surfaceBlue,
                        child: Text(
                          isCounsellor ? 'DS' : 'S',
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (MediaQuery.sizeOf(context).width > 520) ...[
                        const SizedBox(width: 9),
                        Text(
                          isCounsellor ? 'Dr. Sharma' : 'Sam',
                          style: const TextStyle(
                            color: AppTheme.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      const Icon(Icons.expand_more_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Row(
        children: [
          if (wide)
            _SideNavigation(
              isCounsellor: isCounsellor,
              destinations: destinations,
              selectedIndex: activeIndex,
              onSelect: (index) =>
                  controller.openPage(destinations[index].page),
            ),
          if (wide) const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: _currentPage(state.page)),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: activeIndex,
              onDestinationSelected: (index) =>
                  controller.openPage(destinations[index].page),
              destinations: destinations
                  .map(
                    (item) => NavigationDestination(
                      icon: Icon(item.icon),
                      label: item.label,
                    ),
                  )
                  .toList(),
            ),
    );
  }

  Widget _currentPage(AppPage page) {
    switch (page) {
      case AppPage.studentDashboard:
        return const StudentDashboard();
      case AppPage.checkIn:
        return const CheckInScreen();
      case AppPage.appointment:
        return const AppointmentScreen();
      case AppPage.settings:
        return const SettingsScreen();
      case AppPage.counsellorDashboard:
        return const CounsellorDashboard();
      case AppPage.studentDetail:
        return const StudentDetailScreen();
      case AppPage.analytics:
        return const AnalyticsScreen();
      case AppPage.urgentSupport:
        return const UrgentSupportScreen();
    }
  }
}

class _SideNavigation extends StatelessWidget {
  const _SideNavigation({
    required this.isCounsellor,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
  });

  final bool isCounsellor;
  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isCounsellor ? 'COUNSELLOR WORKSPACE' : 'STUDENT WORKSPACE',
            style: const TextStyle(
              color: AppTheme.mutedText,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 18),
          ...destinations.asMap().entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _SideNavigationItem(
                destination: entry.value,
                selected: entry.key == selectedIndex,
                onTap: () => onSelect(entry.key),
              ),
            ),
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.favorite_outline_rounded,
                  size: 18,
                  color: AppTheme.navy,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isCounsellor
                        ? 'Support begins with listening.'
                        : 'Your wellbeing matters.',
                    style: const TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SideNavigationItem extends StatelessWidget {
  const _SideNavigationItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.surfaceBlue : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(
                destination.icon,
                size: 20,
                color: selected ? AppTheme.navy : AppTheme.mutedText,
              ),
              const SizedBox(width: 12),
              Text(
                destination.label,
                style: TextStyle(
                  color: selected ? AppTheme.navy : AppTheme.mutedText,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon, this.page);

  final String label;
  final IconData icon;
  final AppPage page;
}
