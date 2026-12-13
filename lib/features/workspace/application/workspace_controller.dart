import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../navigation/domain/app_page.dart';
import '../../settings/domain/consent_settings.dart';
import '../../wellbeing/domain/wellbeing_check_in.dart';
import '../../wellbeing/domain/wellbeing_pattern_service.dart';
import 'workspace_state.dart';

final workspaceControllerProvider =
    NotifierProvider<WorkspaceController, WorkspaceState>(
      WorkspaceController.new,
    );

class WorkspaceController extends Notifier<WorkspaceState> {
  final _patternService = WellbeingPatternService();
  Timer? _clockTimer;

  @override
  WorkspaceState build() {
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      state = state.copyWith();
    });
    ref.onDispose(() => _clockTimer?.cancel());
    return _initialState();
  }

  void openPage(AppPage page) {
    state = state.copyWith(page: page);
  }

  void switchRole(AppRole role) {
    state = state.copyWith(
      role: role,
      page: role == AppRole.student
          ? AppPage.studentDashboard
          : AppPage.counsellorDashboard,
    );
  }

  void submitCheckIn(CheckInFeeling feeling, {String message = ''}) {
    final nextDay = state.checkIns.isEmpty ? 1 : state.checkIns.last.day + 2;
    final submittedAt = DateTime.now();
    final checkIns = [
      ...state.checkIns,
      WellbeingCheckIn(day: nextDay, feeling: feeling, message: message),
    ];
    final pattern = _patternService.evaluate(checkIns);
    final interval = _checkInInterval(feeling);
    final nextCheckInAt = DateTime(
      submittedAt.year,
      submittedAt.month,
      submittedAt.day + interval,
      submittedAt.hour,
      submittedAt.minute,
    );

    state = state.copyWith(
      checkIns: checkIns,
      lastCheckInAt: submittedAt,
      checkInScheduledAt: nextCheckInAt,
      followUpReviewedCount: 0,
      alertPending: pattern.needsReview,
      urgentAlert: pattern.isUrgent,
      alertReviewed: false,
      page: feeling == CheckInFeeling.urgent
          ? AppPage.urgentSupport
          : AppPage.studentDashboard,
      role: AppRole.student,
    );
  }

  void offerEarlierAppointment() {
    state = state.copyWith(appointmentOfferSent: true);
  }

  void acceptEarlierAppointment() {
    state = state.copyWith(
      appointmentAccepted: true,
      role: AppRole.student,
      page: AppPage.studentDashboard,
    );
  }

  void keepOriginalAppointment() {
    state = state.copyWith(
      appointmentOfferSent: false,
      role: AppRole.student,
      page: AppPage.studentDashboard,
    );
  }

  void markAlertReviewed() {
    state = state.copyWith(alertPending: false, alertReviewed: true);
  }

  void markFollowUpReviewed() {
    state = state.copyWith(followUpReviewedCount: state.missedCheckInCount);
  }

  void saveCounsellorMessage(String message) {
    state = state.copyWith(counsellorMessage: message);
  }

  void saveStudentMessage(String message) {
    state = state.copyWith(studentMessage: message);
  }

  void saveSupportPlan(String plan) {
    state = state.copyWith(supportPlan: plan);
  }

  void updateConsent(ConsentSettings consent) {
    state = state.copyWith(consent: consent);
  }

  int _checkInInterval(CheckInFeeling feeling) {
    if (state.consent.frequency == 'Weekly') return 7;
    if (state.consent.frequency == 'Every two days') return 2;
    if (feeling == CheckInFeeling.worse || feeling == CheckInFeeling.urgent) {
      return 1;
    }
    return 3;
  }

  WorkspaceState _initialState() {
    final today = DateTime.now();
    return WorkspaceState(
      role: AppRole.student,
      page: AppPage.studentDashboard,
      checkIns: const [
        WellbeingCheckIn(day: 1, feeling: CheckInFeeling.same),
        WellbeingCheckIn(day: 4, feeling: CheckInFeeling.same),
      ],
      originalAppointment: DateTime(
        today.year,
        today.month,
        today.day + 12,
        14,
      ),
      availableAppointment: DateTime(
        today.year,
        today.month,
        today.day + 6,
        14,
      ),
      checkInScheduledAt: DateTime(
        today.year,
        today.month,
        today.day,
        9,
      ),
      consent: const ConsentSettings(),
    );
  }
}
