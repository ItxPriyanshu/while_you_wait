import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../workspace/application/workspace_controller.dart';
import '../../workspace/data/waiting_students.dart';
import '../../navigation/domain/app_page.dart';
import '../../student/presentation/student_dashboard.dart';

class CounsellorDashboard extends ConsumerStatefulWidget {
  const CounsellorDashboard({super.key});

  @override
  ConsumerState<CounsellorDashboard> createState() =>
      _CounsellorDashboardState();
}

class _CounsellorDashboardState extends ConsumerState<CounsellorDashboard> {
  final _searchController = TextEditingController();
  String _statusFilter = 'All students';
  bool _sortByName = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);
    final pendingReviewCount =
        8 + (state.alertPending ? 1 : 0) + (state.needsHumanFollowUp ? 1 : 0);
    final query = _searchController.text.toLowerCase();
    final students = waitingStudents
        .map((student) {
          if (student.name != 'Sam') return student;
          return WaitingStudent(
            name: student.name,
            year: student.year,
            appointment: formatDate(state.currentAppointment),
            latestResponse: state.checkIns.isEmpty
                ? student.latestResponse
                : state.checkIns.last.label,
            status: state.urgentAlert && !state.alertReviewed
                ? 'Urgent'
                : state.needsHumanFollowUp
                ? 'Follow-up needed'
                : state.alertReviewed
                ? 'Reviewed'
                : state.alertPending
                ? 'Review today'
                : 'Stable',
          );
        })
        .where((student) {
          final matchesName = student.name.toLowerCase().contains(query);
          final matchesStatus =
              _statusFilter == 'All students' ||
              student.status == _statusFilter;
          return matchesName && matchesStatus;
        })
        .toList();
    if (_sortByName) {
      students.sort((a, b) => a.name.compareTo(b.name));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(
                title: 'Good morning, Dr. Sharma.',
                subtitle: 'Here’s your student wellbeing overview.',
              ),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  const _StatCard(
                    label: 'Students waiting',
                    value: '142',
                    icon: Icons.people_outline_rounded,
                  ),
                  const _StatCard(
                    label: 'Slipping patterns',
                    value: '19',
                    icon: Icons.show_chart_rounded,
                    color: AppTheme.warning,
                  ),
                  _StatCard(
                    label: 'Pending reviews',
                    value: '$pendingReviewCount',
                    icon: Icons.inbox_outlined,
                    color: AppTheme.warning,
                  ),
                  const _StatCard(
                    label: 'Available slots',
                    value: '3',
                    icon: Icons.event_available_outlined,
                    color: Color(0xFF42A879),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              if (state.needsHumanFollowUp &&
                  !(state.urgentAlert && !state.alertReviewed)) ...[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StatusPill(
                        'FOLLOW-UP TASK · MISSED CHECK-INS',
                        color: AppTheme.warning,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Sam may need a personal check-in',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sam has not responded to the scheduled check-in or its 24-hour reminder. A personal follow-up is now due.',
                        style: const TextStyle(
                          color: AppTheme.mutedText,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: () {
                          controller.markFollowUpReviewed();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Follow-up task marked complete'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Mark follow-up complete'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (state.alertPending && !state.alertReviewed)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusPill(
                        state.urgentAlert
                            ? 'URGENT · RESPOND NOW'
                            : 'EARLY WARNING · REVIEW TODAY',
                        color: state.urgentAlert
                            ? AppTheme.danger
                            : AppTheme.warning,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Sam · Second-year student',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.urgentAlert
                            ? 'Sam requested urgent help. Follow the university escalation protocol and contact Sam directly now.'
                            : 'Recent responses show a change. Human review is recommended.',
                        style: const TextStyle(color: AppTheme.mutedText),
                      ),
                      if (state.urgentAlert) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'This is an in-app flag only; it does not send an external notification.',
                          style: TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      ResponseTimeline(checkIns: state.checkIns),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          PrimaryButton(
                            label: state.urgentAlert
                                ? 'Open urgent case'
                                : 'Review case',
                            icon: state.urgentAlert
                                ? Icons.priority_high_rounded
                                : Icons.open_in_new_rounded,
                            onPressed: () =>
                                controller.openPage(AppPage.studentDetail),
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                controller.openPage(AppPage.studentDetail),
                            icon: const Icon(Icons.history_rounded),
                            label: const Text('View response history'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              controller.markAlertReviewed();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    state.urgentAlert
                                        ? 'Urgent alert acknowledged'
                                        : 'Alert marked as reviewed',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.check_rounded),
                            label: Text(
                              state.urgentAlert
                                  ? 'Acknowledge urgent alert'
                                  : 'Mark reviewed',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              if (state.alertPending && !state.alertReviewed)
                const SizedBox(height: 22),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Students on the waiting list',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => controller.openPage(AppPage.analytics),
                    icon: const Icon(Icons.bar_chart_rounded),
                    label: const Text('Analytics'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 300,
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search_rounded),
                        hintText: 'Search students',
                        isDense: true,
                      ),
                    ),
                  ),
                  DropdownButton<String>(
                    value: _statusFilter,
                    items:
                        const [
                              'All students',
                              'Stable',
                              'Review today',
                              'Reviewed',
                              'Urgent',
                              'Follow-up needed',
                            ]
                            .map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              ),
                            )
                            .toList(),
                    onChanged: (value) =>
                        setState(() => _statusFilter = value ?? 'All students'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _sortByName = !_sortByName),
                    icon: const Icon(Icons.sort_by_alpha_rounded),
                    label: Text(_sortByName ? 'Name: A–Z' : 'Sort by name'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...students.map(
                (student) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: const Color(0xFFEAF1F8),
                          child: Text(
                            student.name[0],
                            style: const TextStyle(color: AppTheme.navy),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                student.year,
                                style: const TextStyle(
                                  color: AppTheme.mutedText,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (MediaQuery.sizeOf(context).width > 650) ...[
                          Expanded(
                            child: Text(
                              student.appointment,
                              style: const TextStyle(color: AppTheme.mutedText),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              student.latestResponse,
                              style: const TextStyle(color: AppTheme.mutedText),
                            ),
                          ),
                        ],
                        StatusPill(
                          student.status,
                          color:
                              student.status == 'Stable' ||
                                  student.status == 'Reviewed'
                              ? const Color(0xFF42A879)
                              : AppTheme.warning,
                        ),
                        IconButton(
                          tooltip: 'Open student details',
                          onPressed: () =>
                              controller.openPage(AppPage.studentDetail),
                          icon: const Icon(Icons.arrow_forward_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.color = AppTheme.navy,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: AppCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.mutedText,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
