import '../../navigation/domain/app_page.dart';
import '../../settings/domain/consent_settings.dart';
import '../../wellbeing/domain/wellbeing_check_in.dart';

class WorkspaceState {
  const WorkspaceState({
    required this.role,
    required this.page,
    required this.checkIns,
    required this.originalAppointment,
    required this.availableAppointment,
    required this.checkInScheduledAt,
    required this.consent,
    this.lastCheckInAt,
    this.alertPending = false,
    this.urgentAlert = false,
    this.appointmentOfferSent = false,
    this.appointmentAccepted = false,
    this.alertReviewed = false,
    this.followUpReviewedCount = 0,
    this.counsellorMessage = '',
    this.studentMessage = '',
    this.supportPlan = '',
  });

  final AppRole role;
  final AppPage page;
  final List<WellbeingCheckIn> checkIns;
  final DateTime originalAppointment;
  final DateTime availableAppointment;
  final DateTime checkInScheduledAt;
  final ConsentSettings consent;
  final DateTime? lastCheckInAt;
  final bool alertPending;
  final bool urgentAlert;
  final bool appointmentOfferSent;
  final bool appointmentAccepted;
  final bool alertReviewed;
  final int followUpReviewedCount;
  final String counsellorMessage;
  final String studentMessage;
  final String supportPlan;

  DateTime get currentAppointment =>
      appointmentAccepted ? availableAppointment : originalAppointment;

  DateTime get nextCheckInAt => checkInScheduledAt;

  bool get checkInDue => !DateTime.now().isBefore(checkInScheduledAt);

  bool get checkInCompleted {
    return lastCheckInAt != null &&
        DateTime.now().isBefore(checkInScheduledAt);
  }

  int get missedCheckInCount {
    final reminderAt = checkInScheduledAt.add(const Duration(hours: 24));
    final followUpAt = checkInScheduledAt.add(const Duration(hours: 48));
    final now = DateTime.now();
    if (now.isBefore(reminderAt)) return 0;
    if (now.isBefore(followUpAt)) return 1;
    return 2;
  }

  bool get needsHumanFollowUp =>
      missedCheckInCount >= 2 && missedCheckInCount > followUpReviewedCount;

  int get daysUntilAppointment {
    final today = DateTime.now();
    return currentAppointment
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
  }

  WorkspaceState copyWith({
    AppRole? role,
    AppPage? page,
    List<WellbeingCheckIn>? checkIns,
    DateTime? originalAppointment,
    DateTime? availableAppointment,
    DateTime? checkInScheduledAt,
    ConsentSettings? consent,
    DateTime? lastCheckInAt,
    bool? alertPending,
    bool? urgentAlert,
    bool? appointmentOfferSent,
    bool? appointmentAccepted,
    bool? alertReviewed,
    int? followUpReviewedCount,
    String? counsellorMessage,
    String? studentMessage,
    String? supportPlan,
  }) {
    return WorkspaceState(
      role: role ?? this.role,
      page: page ?? this.page,
      checkIns: checkIns ?? this.checkIns,
      originalAppointment: originalAppointment ?? this.originalAppointment,
      availableAppointment: availableAppointment ?? this.availableAppointment,
      checkInScheduledAt: checkInScheduledAt ?? this.checkInScheduledAt,
      consent: consent ?? this.consent,
      lastCheckInAt: lastCheckInAt ?? this.lastCheckInAt,
      alertPending: alertPending ?? this.alertPending,
      urgentAlert: urgentAlert ?? this.urgentAlert,
      appointmentOfferSent: appointmentOfferSent ?? this.appointmentOfferSent,
      appointmentAccepted: appointmentAccepted ?? this.appointmentAccepted,
      alertReviewed: alertReviewed ?? this.alertReviewed,
      followUpReviewedCount:
          followUpReviewedCount ?? this.followUpReviewedCount,
      counsellorMessage: counsellorMessage ?? this.counsellorMessage,
      studentMessage: studentMessage ?? this.studentMessage,
      supportPlan: supportPlan ?? this.supportPlan,
    );
  }
}
