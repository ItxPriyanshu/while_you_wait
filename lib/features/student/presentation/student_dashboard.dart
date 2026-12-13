import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../workspace/application/workspace_controller.dart';
import '../../workspace/application/workspace_state.dart';
import '../../navigation/domain/app_page.dart';
import '../../wellbeing/domain/wellbeing_check_in.dart';

class StudentDashboard extends ConsumerWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);
    return _PageContent(
      children: [
        PageHeading(
          title: 'Good morning, Sam.',
          subtitle: 'Your wellbeing matters. We’re here while you wait.',
        ),
        if (state.appointmentOfferSent && !state.appointmentAccepted)
          _AppointmentOfferBanner(
            onTap: () => controller.openPage(AppPage.appointment),
          ),
        if (state.appointmentAccepted)
          _AppointmentUpdatedBanner(date: state.currentAppointment),
        LayoutBuilder(
          builder: (context, constraints) {
            final appointment = _AppointmentCard(state: state);
            final checkIn = _CheckInCard(
              paused: state.consent.checkInsPaused,
              completed: state.checkInCompleted,
              nextCheckInAt: state.nextCheckInAt,
              onTap: () => controller.openPage(AppPage.checkIn),
            );
            if (constraints.maxWidth < 700) {
              return Column(
                children: [appointment, const SizedBox(height: 16), checkIn],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: appointment),
                const SizedBox(width: 16),
                Expanded(child: checkIn),
              ],
            );
          },
        ),
        if (state.checkInDue &&
            state.consent.notificationsEnabled &&
            !state.consent.checkInsPaused) ...[
          const SizedBox(height: 16),
          _CheckInReminderBanner(
            reminder: state.missedCheckInCount > 0,
            onTap: () => controller.openPage(AppPage.checkIn),
          ),
        ],
        if (state.studentMessage.isNotEmpty) ...[
          const SizedBox(height: 22),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your message to the counselling team',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(state.studentMessage),
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final history = _HistoryCard(checkIns: state.checkIns);
            final support = _SupportCard(
              onContact: () => _showMessage(context, controller),
              onResources: () => _showResources(context),
              onEmergency: () => controller.openPage(AppPage.urgentSupport),
              onPrivacy: () => controller.openPage(AppPage.settings),
            );
            if (constraints.maxWidth < 700) {
              return Column(
                children: [history, const SizedBox(height: 16), support],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: history),
                const SizedBox(width: 16),
                Expanded(child: support),
              ],
            );
          },
        ),
      ],
    );
  }

  void _showMessage(BuildContext context, WorkspaceController controller) {
    final messageController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact your counsellor'),
        content: TextField(
          controller: messageController,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Write a message to your counselling team',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final message = messageController.text.trim();
              if (message.isEmpty) return;
              controller.saveStudentMessage(message);
              Navigator.pop(context);
            },
            child: const Text('Save message'),
          ),
        ],
      ),
    ).then((_) => messageController.dispose());
  }

  void _showResources(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Support resources'),
        content: const Text(
          'Try a grounding exercise, take a short break, or reach out to someone you trust. Your university support team can help you find more options.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.checkIns});

  final List<WellbeingCheckIn> checkIns;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent check-ins',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your responses over time',
            style: TextStyle(color: AppTheme.mutedText),
          ),
          const SizedBox(height: 18),
          ResponseTimeline(checkIns: checkIns),
        ],
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard({
    required this.onContact,
    required this.onResources,
    required this.onEmergency,
    required this.onPrivacy,
  });

  final VoidCallback onContact;
  final VoidCallback onResources;
  final VoidCallback onEmergency;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.chat_bubble_outline_rounded, 'Contact counsellor', onContact),
      (Icons.menu_book_outlined, 'Support resources', onResources),
      (Icons.health_and_safety_outlined, 'Emergency support', onEmergency),
      (Icons.lock_outline_rounded, 'Privacy settings', onPrivacy),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick support',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
          const SizedBox(height: 8),
          const Text(
            'Choose what would be helpful right now.',
            style: TextStyle(color: AppTheme.mutedText),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 460 ? 1 : 2;
              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: columns == 1 ? 5 : 2.4,
                children: actions
                    .map(
                      (action) => _QuickAction(
                        icon: action.$1,
                        label: action.$2,
                        onTap: action.$3,
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  const _PageContent({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.state});
  final WorkspaceState state;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.surfaceBlue,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.event_available_outlined,
              color: AppTheme.navy,
              size: 22,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Upcoming counselling appointment',
            style: TextStyle(color: AppTheme.mutedText),
          ),
          const SizedBox(height: 9),
          Text(
            formatDate(state.currentAppointment),
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: (1 - state.daysUntilAppointment / 18).clamp(0, 1).toDouble(),
            minHeight: 7,
            borderRadius: BorderRadius.circular(20),
            color: AppTheme.green,
            backgroundColor: AppTheme.surfaceGreen,
          ),
          const SizedBox(height: 10),
          Text(
            '${state.daysUntilAppointment} days to go',
            style: const TextStyle(color: AppTheme.mutedText),
          ),
        ],
      ),
    );
  }
}

class _CheckInCard extends StatelessWidget {
  const _CheckInCard({
    required this.paused,
    required this.completed,
    required this.nextCheckInAt,
    required this.onTap,
  });

  final bool paused;
  final bool completed;
  final DateTime nextCheckInAt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nextCheckInLabel = formatDate(nextCheckInAt).split(' · ').first;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.surfaceGreen,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              completed ? Icons.check_rounded : Icons.favorite_border_rounded,
              color: AppTheme.navy,
              size: 22,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            completed ? 'You’re all checked in' : 'How have you been feeling?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            completed
                ? 'Thanks for checking in. Your next check-in opens $nextCheckInLabel.'
                : 'A quick check-in helps us understand how things are changing.',
            style: const TextStyle(color: AppTheme.mutedText, height: 1.5),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: paused
                ? 'Check-ins paused'
                : completed
                ? 'Check-in complete'
                : 'Complete check-in',
            icon: completed ? Icons.check_rounded : Icons.arrow_forward_rounded,
            onPressed: paused || completed ? null : onTap,
            expanded: true,
          ),
        ],
      ),
    );
  }
}

class _CheckInReminderBanner extends StatelessWidget {
  const _CheckInReminderBanner({
    required this.reminder,
    required this.onTap,
  });

  final bool reminder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.surfaceBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppTheme.navy,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              reminder
                  ? 'Reminder: your check-in is still waiting.'
                  : 'Your scheduled check-in is ready.',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(onPressed: onTap, child: const Text('Check in')),
        ],
      ),
    );
  }
}

class _AppointmentOfferBanner extends StatelessWidget {
  const _AppointmentOfferBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: AppCard(
        child: Row(
          children: [
            const Icon(
              Icons.notifications_active_outlined,
              color: AppTheme.green,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'You have an earlier appointment available.',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            TextButton(onPressed: onTap, child: const Text('View offer')),
          ],
        ),
      ),
    );
  }
}

class _AppointmentUpdatedBanner extends StatelessWidget {
  const _AppointmentUpdatedBanner({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: AppCard(
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              color: Color(0xFF42A879),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Your earlier appointment is confirmed · ${formatDate(date)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.navy,
        side: const BorderSide(color: AppTheme.border),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class ResponseTimeline extends StatelessWidget {
  const ResponseTimeline({required this.checkIns, super.key});
  final List<WellbeingCheckIn> checkIns;

  @override
  Widget build(BuildContext context) {
    if (checkIns.isEmpty) {
      return const Text(
        'Your check-ins will appear here.',
        style: TextStyle(color: AppTheme.mutedText),
      );
    }

    return Wrap(
      spacing: 18,
      runSpacing: 12,
      children: checkIns.map((checkIn) {
        final color = switch (checkIn.feeling) {
          CheckInFeeling.better => const Color(0xFF42A879),
          CheckInFeeling.same => AppTheme.navy,
          CheckInFeeling.worse => AppTheme.warning,
          CheckInFeeling.urgent => AppTheme.danger,
        };
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: color.withValues(alpha: 0.12)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(radius: 4, backgroundColor: color),
              const SizedBox(width: 8),
              Text(
                'Day ${checkIn.day} · ${checkIn.label}',
                style: const TextStyle(
                  color: AppTheme.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
