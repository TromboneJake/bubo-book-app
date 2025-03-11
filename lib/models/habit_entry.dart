class HabitEntry {
  final DateTime date;
  final bool completed;

  HabitEntry({required this.date, required this.completed});

  Map<String, dynamic> toMap() {
    return {'date': date.toIso8601String(), 'completed': completed};
  }

  factory HabitEntry.fromMap(Map<String, dynamic> map) {
    return HabitEntry(
      date: DateTime.parse(map['date']),
      completed: map['completed'] as bool,
    );
  }
}
