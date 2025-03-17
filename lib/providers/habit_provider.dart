import 'dart:convert';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:book_app/models/habit_entry.dart';

// Dependency Providers
final firebaseFirestoreProvider = Provider((ref) => FirebaseFirestore.instance);
final firebaseAuthProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((
  ref,
) async {
  return await SharedPreferences.getInstance();
});

// Habit Repository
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

  Stream<Map<DateTime, bool>> getHabitsStream(String userId) {
    return _habits.doc(userId).collection('entries').snapshots().map((
      snapshot,
    ) {
      return {
        for (var doc in snapshot.docs)
          DateTime.parse(doc.id): (doc.data()['completed'] as bool? ?? false),
      };
    });
  }

  Future<Map<DateTime, bool>> getHabitsOnce(String userId) async {
    final snapshot = await _habits.doc(userId).collection('entries').get();
    return {
      for (var doc in snapshot.docs)
        DateTime.parse(doc.id): (doc.data()['completed'] as bool? ?? false),
    };
  }
}

// Habit Provider and Notifier
final habitProvider = StateNotifierProvider<HabitNotifier, Map<DateTime, bool>>(
  (ref) {
    final firestore = ref.read(firebaseFirestoreProvider);
    final prefs = ref.watch(sharedPreferencesProvider).value;
    final user = ref.watch(firebaseAuthProvider).value;
    return HabitNotifier(HabitRepository(firestore), prefs, user?.uid);
  },
);

class HabitNotifier extends StateNotifier<Map<DateTime, bool>> {
  final HabitRepository _repository;
  final SharedPreferences? _prefs;
  final String? _userId;
  StreamSubscription? _subscription;
  static const String cacheKey = 'habit_cache';

  HabitNotifier(this._repository, this._prefs, this._userId) : super({}) {
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    if (_userId == null) {
      state = {};
      _subscription?.cancel();
      return;
    }

    // Load from cache first
    if (_prefs != null) {
      final cachedString = _prefs.getString('$_userId$cacheKey');
      if (cachedString != null) {
        final cachedData = Map<String, dynamic>.from(json.decode(cachedString));
        state = {
          for (var entry in cachedData.entries)
            DateTime.parse(entry.key): entry.value as bool,
        };
      }
    }

    // Fetch initial data and update cache
    final initialHabits = await _repository.getHabitsOnce(_userId);
    state = initialHabits;
    if (_prefs != null) {
      await _prefs.setString(
        '$_userId$cacheKey',
        json.encode({
          for (var e in initialHabits.entries) e.key.toIso8601String(): e.value,
        }),
      );
    }

    // Listen to Firestore updates
    _subscription?.cancel();
    _subscription = _repository
        .getHabitsStream(_userId)
        .listen(
          (habits) {
            state = habits;
            if (_prefs != null) {
              _prefs.setString(
                '$_userId$cacheKey',
                json.encode({
                  for (var e in habits.entries)
                    e.key.toIso8601String(): e.value,
                }),
              );
            }
          },
          onError: (error) {
            print("Error loading habits: $error"); // Log or handle error
          },
        );
  }

  Future<void> toggleDate(DateTime date, bool value) async {
    if (_userId == null) return;
    final newData = Map<DateTime, bool>.from(state)..[date] = value;
    state = newData;
    if (_prefs != null) {
      await _prefs.setString(
        '$_userId$cacheKey',
        json.encode({
          for (var e in newData.entries) e.key.toIso8601String(): e.value,
        }),
      );
    }
    try {
      await _repository.updateHabit(
        _userId,
        HabitEntry(date: date, completed: value),
      );
    } catch (e) {
      state = Map<DateTime, bool>.from(state)
        ..[date] = !value; // Revert on error
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
