import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../workspace/application/workspace_controller.dart';
import '../../navigation/domain/app_page.dart';
import '../../wellbeing/domain/wellbeing_check_in.dart';

class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key});

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  CheckInFeeling? _selectedFeeling;
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(
                title: 'How have you been feeling recently?',
                subtitle:
                    'Your answers help us understand how things are changing. There are no right or wrong answers.',
              ),
              ..._options.map(_buildOption),
              if (_selectedFeeling == CheckInFeeling.urgent) ...[
                const AppCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.priority_high_rounded,
                        color: AppTheme.danger,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Submitting this request flags it as urgent in the counsellor workspace. This app cannot contact emergency services for you.',
                          style: TextStyle(height: 1.45),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              const SizedBox(height: 14),
              const Text(
                'Would you like to share anything with your counsellor?',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _messageController,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Optional message',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: AppTheme.mutedText,
                  ),
                  SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Only your counselling team can view your response.',
                      style: TextStyle(color: AppTheme.mutedText, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  PrimaryButton(
                    label: _selectedFeeling == CheckInFeeling.urgent
                        ? 'Send urgent request'
                        : 'Submit check-in',
                    icon: _selectedFeeling == CheckInFeeling.urgent
                        ? Icons.priority_high_rounded
                        : Icons.check_rounded,
                    onPressed: _selectedFeeling == null ? null : _submit,
                  ),
                  OutlinedButton(
                    onPressed: () => ref
                        .read(workspaceControllerProvider.notifier)
                        .openPage(AppPage.studentDashboard),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _options = [
    (
      CheckInFeeling.better,
      'BETTER',
      'Things are improving.',
      Icons.wb_sunny_outlined,
    ),
    (
      CheckInFeeling.same,
      'SAME',
      'Things feel about the same.',
      Icons.remove_rounded,
    ),
    (
      CheckInFeeling.worse,
      'WORSE',
      'Things have been more difficult.',
      Icons.cloud_outlined,
    ),
    (
      CheckInFeeling.urgent,
      'I NEED HELP NOW',
      'I’d like someone to help me urgently.',
      Icons.support_agent_rounded,
    ),
  ];

  Widget _buildOption((CheckInFeeling, String, String, IconData) option) {
    final (feeling, title, description, icon) = option;
    final isSelected = _selectedFeeling == feeling;
    final color = switch (feeling) {
      CheckInFeeling.better => const Color(0xFF26714D),
      CheckInFeeling.same => AppTheme.navy,
      CheckInFeeling.worse => const Color(0xFF9A5B00),
      CheckInFeeling.urgent => const Color(0xFFB33B42),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        color: isSelected ? color.withValues(alpha: 0.07) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isSelected ? color : AppTheme.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: () => setState(() => _selectedFeeling = feeling),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 21),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: const TextStyle(color: AppTheme.mutedText),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isSelected ? Icons.check_circle : Icons.circle_outlined,
                  color: isSelected ? AppTheme.green : AppTheme.mutedText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    ref
        .read(workspaceControllerProvider.notifier)
        .submitCheckIn(
          _selectedFeeling!,
          message: _messageController.text.trim(),
        );
  }
}
