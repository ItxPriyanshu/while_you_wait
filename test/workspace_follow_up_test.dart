import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:while_you_wait/features/navigation/domain/app_page.dart';
import 'package:while_you_wait/features/settings/domain/consent_settings.dart';
import 'package:while_you_wait/features/wellbeing/domain/wellbeing_check_in.dart';
import 'package:while_you_wait/features/workspace/application/workspace_controller.dart';
import 'package:while_you_wait/features/workspace/application/workspace_state.dart';

void main() {
  WorkspaceState createState(DateTime scheduledAt) {
    final now = DateTime.now();
    return WorkspaceState(
      role: AppRole.student,
      page: AppPage.studentDashboard,
      checkIns: const [],
      originalAppointment: now,
      availableAppointment: now,
      checkInScheduledAt: scheduledAt,
      consent: const ConsentSettings(),
    );
  }

  test('shows the day-one prompt without counting a missed response', () {
    final state = createState(DateTime.now());

    expect(state.checkInDue, isTrue);
    expect(state.missedCheckInCount, 0);
    expect(state.needsHumanFollowUp, isFalse);
  });

  test('shows a reminder after 24 hours without a response', () {
    final scheduledAt = DateTime.now().subtract(const Duration(hours: 25));
    final state = createState(scheduledAt);

    expect(state.missedCheckInCount, 1);
    expect(state.needsHumanFollowUp, isFalse);
  });

  test('flags counsellor follow-up after 48 hours without a response', () {
    final scheduledAt = DateTime.now().subtract(const Duration(hours: 49));
    final state = createState(scheduledAt);

    expect(state.missedCheckInCount, 2);
    expect(state.needsHumanFollowUp, isTrue);
  });

  test('urgent responses create a priority counsellor alert', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container
        .read(workspaceControllerProvider.notifier)
        .submitCheckIn(CheckInFeeling.urgent);

    final state = container.read(workspaceControllerProvider);
    expect(state.urgentAlert, isTrue);
    expect(state.alertPending, isTrue);
    expect(state.page, AppPage.urgentSupport);
  });
}
