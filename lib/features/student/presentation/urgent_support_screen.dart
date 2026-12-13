import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../workspace/application/workspace_controller.dart';
import '../../navigation/domain/app_page.dart';

class UrgentSupportScreen extends ConsumerWidget {
  const UrgentSupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppTheme.danger,
                  size: 42,
                ),
                const SizedBox(height: 18),
                if (state.urgentAlert) ...[
                  const StatusPill(
                    'URGENT REQUEST FLAGGED',
                    color: AppTheme.danger,
                  ),
                  const SizedBox(height: 14),
                ],
                Text(
                  'You deserve support right now.',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'If you may be in immediate danger, call your local emergency services using the emergency number for your area, or go to the nearest emergency department. Do not wait for a reply in this app.',
                  style: TextStyle(color: AppTheme.mutedText, height: 1.6),
                ),
                const SizedBox(height: 18),
                const Divider(),
                const SizedBox(height: 14),
                const Text(
                  'Contact urgent university support',
                  style: TextStyle(
                    color: AppTheme.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Call your university counselling service, campus security, or its on-call support using the verified contact number published by your university. This app does not have a campus contact number configured.',
                  style: TextStyle(color: AppTheme.mutedText, height: 1.5),
                ),
                const SizedBox(height: 18),
                AppCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        color: AppTheme.danger,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.urgentAlert
                              ? 'An urgent flag is visible in the counsellor workspace. This local app does not send an external alert, so contact urgent support directly.'
                              : 'Use the direct support contacts above if you need urgent help.',
                          style: const TextStyle(height: 1.45),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Return to my dashboard',
                  onPressed: () =>
                      controller.openPage(AppPage.studentDashboard),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
