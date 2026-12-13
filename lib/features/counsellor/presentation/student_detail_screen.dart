import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../workspace/application/workspace_controller.dart';
import '../../navigation/domain/app_page.dart';
import '../../student/presentation/student_dashboard.dart';
import '../../wellbeing/domain/wellbeing_check_in.dart';

class StudentDetailScreen extends ConsumerWidget {
  const StudentDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(
                title: 'Sam’s support overview',
                subtitle:
                    'Second-year student · Waiting for a first appointment',
              ),
              AppCard(
                child: Row(
                  children: [
                    const Icon(Icons.event_outlined, color: AppTheme.navy),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Appointment in ${state.daysUntilAppointment} days · ${formatDate(state.currentAppointment)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (state.alertPending)
                      const StatusPill('REVIEW TODAY', color: AppTheme.warning),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusPill(
                      state.alertReviewed
                          ? 'REVIEW COMPLETED'
                          : 'DETERIORATION PATTERN · HUMAN REVIEW',
                      color: state.alertReviewed
                          ? const Color(0xFF42A879)
                          : AppTheme.warning,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'A change in self-reported responses was noticed.',
                      style: TextStyle(
                        color: AppTheme.navy,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This is not a diagnosis or clinical risk score. A counsellor decides what support is appropriate.',
                      style: TextStyle(color: AppTheme.mutedText, height: 1.5),
                    ),
                    const SizedBox(height: 18),
                    ResponseTimeline(checkIns: state.checkIns),
                    const SizedBox(height: 22),
                    const Text(
                      'Self-reported response history',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    _ResponseBars(checkIns: state.checkIns),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (state.consent.shareContext)
                const AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Shared with student consent',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Extension request open',
                        style: TextStyle(color: AppTheme.mutedText),
                      ),
                    ],
                  ),
                ),
              if (state.supportPlan.isNotEmpty) ...[
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Interim support plan',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(state.supportPlan),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Available appointment',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatDate(state.availableAppointment),
                      style: const TextStyle(color: AppTheme.mutedText),
                    ),
                    const Text(
                      'Released following a cancellation.',
                      style: TextStyle(color: AppTheme.mutedText),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        PrimaryButton(
                          label: state.appointmentOfferSent
                              ? 'Offer sent'
                              : 'Offer earlier appointment',
                          icon: Icons.event_available_outlined,
                          onPressed: state.appointmentOfferSent
                              ? null
                              : () => _confirmOffer(context, controller),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _contactStudent(context, controller),
                          icon: const Icon(Icons.chat_outlined),
                          label: const Text('Contact student'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _addSupportPlan(context, controller),
                          icon: const Icon(Icons.note_add_outlined),
                          label: const Text('Add interim support plan'),
                        ),
                        OutlinedButton.icon(
                          onPressed: state.alertReviewed
                              ? null
                              : () {
                                  controller.markAlertReviewed();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Alert marked as reviewed'),
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.check_circle_outline),
                          label: Text(
                            state.alertReviewed
                                ? 'Alert reviewed'
                                : 'Mark alert as reviewed',
                          ),
                        ),
                      ],
                    ),
                    if (state.counsellorMessage.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text('Message saved: ${state.counsellorMessage}'),
                    ],
                  ],
                ),
              ),
              if (state.studentMessage.isNotEmpty) ...[
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Message from Sam',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(state.studentMessage),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () =>
                    controller.openPage(AppPage.counsellorDashboard),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Back to overview'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmOffer(BuildContext context, WorkspaceController controller) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Offer the earlier appointment?'),
        content: const Text(
          'This slot was released following a cancellation. Sam can accept it or keep the current appointment.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              controller.offerEarlierAppointment();
            },
            child: const Text('Send offer'),
          ),
        ],
      ),
    );
  }

  void _contactStudent(BuildContext context, WorkspaceController controller) {
    final messageController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Message Sam'),
        content: TextField(
          controller: messageController,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Write a supportive message',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (messageController.text.trim().isEmpty) return;
              controller.saveCounsellorMessage(messageController.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Send message'),
          ),
        ],
      ),
    ).then((_) => messageController.dispose());
  }

  void _addSupportPlan(BuildContext context, WorkspaceController controller) {
    final planController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Interim support plan'),
        content: TextField(
          controller: planController,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Add a short support note',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (planController.text.trim().isEmpty) return;
              controller.saveSupportPlan(planController.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Save plan'),
          ),
        ],
      ),
    ).then((_) => planController.dispose());
  }
}

class _ResponseBars extends StatelessWidget {
  const _ResponseBars({required this.checkIns});
  final List<WellbeingCheckIn> checkIns;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: checkIns.map((checkIn) {
        final color = switch (checkIn.feeling) {
          CheckInFeeling.better => const Color(0xFF42A879),
          CheckInFeeling.same => AppTheme.navy,
          CheckInFeeling.worse => AppTheme.warning,
          CheckInFeeling.urgent => AppTheme.danger,
        };
        final height = switch (checkIn.feeling) {
          CheckInFeeling.better => 38.0,
          CheckInFeeling.same => 55.0,
          CheckInFeeling.worse => 82.0,
          CheckInFeeling.urgent => 100.0,
        };
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: height,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 6),
            Text('Day ${checkIn.day}', style: const TextStyle(fontSize: 11)),
            Text(checkIn.label, style: const TextStyle(fontSize: 11)),
          ],
        );
      }).toList(),
    );
  }
}
