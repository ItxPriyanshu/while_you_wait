import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../workspace/application/workspace_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(workspaceControllerProvider).consent;
    final controller = ref.read(workspaceControllerProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(
                title: 'Privacy & preferences',
                subtitle: 'You are in control of your wellbeing information.',
              ),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Check-in notifications'),
                      subtitle: const Text(
                        'Show in-app prompts and reminders. Email or SMS delivery is not connected.',
                      ),
                      value: settings.notificationsEnabled,
                      onChanged: (value) => controller.updateConsent(
                        settings.copyWith(notificationsEnabled: value),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Preferred channel'),
                      subtitle: const Text(
                        'How you prefer to receive reminders',
                      ),
                      trailing: DropdownButton<String>(
                        value: settings.preferredChannel,
                        items: const ['In-app', 'Email', 'SMS']
                            .map(
                              (channel) => DropdownMenuItem(
                                value: channel,
                                child: Text(channel),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            controller.updateConsent(
                              settings.copyWith(preferredChannel: value),
                            );
                          }
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Check-in frequency'),
                      subtitle: const Text(
                        'How often you would like to check in',
                      ),
                      trailing: DropdownButton<String>(
                        value: settings.frequency,
                        items: const ['Adaptive', 'Weekly', 'Every two days']
                            .map(
                              (frequency) => DropdownMenuItem(
                                value: frequency,
                                child: Text(frequency),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            controller.updateConsent(
                              settings.copyWith(frequency: value),
                            );
                          }
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text(
                        'Share light context with my counsellor',
                      ),
                      subtitle: const Text(
                        'You can change this whenever you like.',
                      ),
                      value: settings.shareContext,
                      onChanged: (value) => controller.updateConsent(
                        settings.copyWith(shareContext: value),
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Pause check-ins'),
                      subtitle: const Text('You can resume them at any time.'),
                      value: settings.checkInsPaused,
                      onChanged: (value) => controller.updateConsent(
                        settings.copyWith(checkInsPaused: value),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'What counsellors can see',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Your check-in answers and any message you choose to share. Counsellors review changes and decide what support to offer.',
                      style: TextStyle(color: AppTheme.mutedText, height: 1.5),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Your privacy matters'),
                          content: const Text(
                            'No passive monitoring. No automated diagnosis. Context is shared only with your consent. Access to responses is limited to your counselling team. People make support decisions.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      ),
                      icon: const Icon(Icons.visibility_outlined),
                      label: const Text('View privacy principles'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
