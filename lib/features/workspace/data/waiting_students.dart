class WaitingStudent {
  const WaitingStudent({
    required this.name,
    required this.year,
    required this.appointment,
    required this.latestResponse,
    required this.status,
  });

  final String name;
  final String year;
  final String appointment;
  final String latestResponse;
  final String status;
}

const waitingStudents = [
  WaitingStudent(
    name: 'Sam',
    year: 'Second year',
    appointment: '25 Dec',
    latestResponse: 'Worse',
    status: 'Review today',
  ),
  WaitingStudent(
    name: 'Aarav',
    year: 'First year',
    appointment: '27 Dec',
    latestResponse: 'Same',
    status: 'Stable',
  ),
  WaitingStudent(
    name: 'Priya',
    year: 'Third year',
    appointment: '29 Dec',
    latestResponse: 'Better',
    status: 'Stable',
  ),
  WaitingStudent(
    name: 'Riya',
    year: 'Second year',
    appointment: '30 Dec',
    latestResponse: 'Same',
    status: 'Stable',
  ),
  WaitingStudent(
    name: 'Kabir',
    year: 'First year',
    appointment: '2 Jan',
    latestResponse: 'Worse',
    status: 'Review today',
  ),
  WaitingStudent(
    name: 'Ananya',
    year: 'Fourth year',
    appointment: '4 Jan',
    latestResponse: 'Same',
    status: 'Stable',
  ),
];
