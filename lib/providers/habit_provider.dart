import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_app/models/habit_entry.dart';

final firebaseFirestoreProvider = Provider((ref) => FirebaseFirestore.instance);

final habitRepositoryProvider = Provider(
  (ref) => HabitRepository(ref.read(firebaseFirestoreProvider)),
);

final habitProvider = StateNotifierProvider<HabitNotifier, Map<DateTime, bool>>(
  (ref) => HabitNotifier(ref.read(habitRepositoryProvider)),
);

class HabitRepository {
  final FirebaseFirestore _firestore;

  HabitRepository(this._firestore);

  CollectionReference get _habits => _firestore.collection('habits');

  Future<void> updateHabit(String userId, HabitEntry entry) async {
    await _habits
        .doc(userId)
        .collection('entries')
        .doc(entry.date.toIso8601String())
        .set(entry.toMap());
  }

  Stream<List<HabitEntry>> getHabits(String userId) {
    return _habits
        .doc(userId)
        .collection('entries')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => HabitEntry.fromMap(doc.data()))
                  .toList(),
        );
  }
}

class HabitNotifier extends StateNotifier<Map<DateTime, bool>> {
  final HabitRepository _repository;
  String userId = FirebaseAuth.instance.currentUser!.uid;

  HabitNotifier(this._repository) : super({}) {
    _loadHabits();
  }

  void _loadHabits() {
    _repository.getHabits(userId).listen((habits) {
      state = {for (var habit in habits) habit.date: habit.completed};
    });
  }

  Future<void> toggleDate(DateTime date, bool value) async {
    final newData = Map<DateTime, bool>.from(state);
    newData[date] = value;
    state = newData;

    await _repository.updateHabit(
      userId,
      HabitEntry(date: date, completed: value),
    );
  }
}
