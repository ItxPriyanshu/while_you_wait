class ConsentSettings {
  const ConsentSettings({
    this.notificationsEnabled = true,
    this.preferredChannel = 'In-app',
    this.frequency = 'Adaptive',
    this.shareContext = true,
    this.checkInsPaused = false,
  });

  final bool notificationsEnabled;
  final String preferredChannel;
  final String frequency;
  final bool shareContext;
  final bool checkInsPaused;

  ConsentSettings copyWith({
    bool? notificationsEnabled,
    String? preferredChannel,
    String? frequency,
    bool? shareContext,
    bool? checkInsPaused,
  }) {
    return ConsentSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      preferredChannel: preferredChannel ?? this.preferredChannel,
      frequency: frequency ?? this.frequency,
      shareContext: shareContext ?? this.shareContext,
      checkInsPaused: checkInsPaused ?? this.checkInsPaused,
    );
  }
}
