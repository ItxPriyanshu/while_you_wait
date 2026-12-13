import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../workspace/application/workspace_controller.dart';

class AppointmentScreen extends ConsumerWidget {
  const AppointmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workspaceControllerProvider);
    final controller = ref.read(workspaceControllerProvider.notifier);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeading(
                title: state.appointmentOfferSent
                    ? 'Good news, Sam.'
                    : 'Your counselling appointment',
                subtitle: state.appointmentOfferSent
                    ? 'A counsellor has an earlier appointment available for you.'
                    : 'Your current appointment details are below.',
              ),
              if (!state.appointmentOfferSent)
                AppCard(
                  child: _AppointmentDetail(
                    label: 'CURRENT APPOINTMENT',
                    date: state.currentAppointment,
                    color: AppTheme.navy,
                  ),
                )
              else ...[
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cards = [
                      _AppointmentDetail(
                        label: 'CURRENT APPOINTMENT',
                        date: state.originalAppointment,
                        color: AppTheme.mutedText,
                      ),
                      _AppointmentDetail(
                        label: 'NEW AVAILABLE APPOINTMENT',
                        date: state.availableAppointment,
                        color: const Color(0xFF42A879),
                        note: 'Released following a cancellation.',
                      ),
                    ];
                    if (constraints.maxWidth < 600) {
                      return Column(
                        children: [
                          AppCard(child: cards[0]),
                          const SizedBox(height: 14),
                          AppCard(child: cards[1]),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: AppCard(child: cards[0])),
                        const SizedBox(width: 14),
                        Expanded(child: AppCard(child: cards[1])),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'It’s completely your choice',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Accepting this offer will move your appointment. Keeping your original appointment will not affect your place.',
                        style: TextStyle(
                          color: AppTheme.mutedText,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          PrimaryButton(
                            label: 'Accept earlier appointment',
                            icon: Icons.check_rounded,
                            onPressed: controller.acceptEarlierAppointment,
                          ),
                          OutlinedButton(
                            onPressed: controller.keepOriginalAppointment,
                            child: const Text('Keep my original appointment'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const Text(
                'Appointment offers are only made for released or cancelled slots.',
                style: TextStyle(color: AppTheme.mutedText, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppointmentDetail extends StatelessWidget {
  const _AppointmentDetail({
    required this.label,
    required this.date,
    required this.color,
    this.note,
  });

  final String label;
  final DateTime date;
  final Color color;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 15),
        Text(
          formatDate(date),
          style: const TextStyle(
            color: AppTheme.navy,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (note != null) ...[
          const SizedBox(height: 10),
          Text(note!, style: const TextStyle(color: AppTheme.mutedText)),
        ],
      ],
    );
  }
}
