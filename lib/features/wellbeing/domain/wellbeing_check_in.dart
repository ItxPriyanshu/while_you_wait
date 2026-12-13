enum CheckInFeeling { better, same, worse, urgent }

class WellbeingCheckIn {
  const WellbeingCheckIn({
    required this.day,
    required this.feeling,
    this.message = '',
  });

  final int day;
  final CheckInFeeling feeling;
  final String message;

  String get label {
    switch (feeling) {
      case CheckInFeeling.better:
        return 'Better';
      case CheckInFeeling.same:
        return 'Same';
      case CheckInFeeling.worse:
        return 'Worse';
      case CheckInFeeling.urgent:
        return 'I need help now';
    }
  }
}
