import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// State class to hold user data
class UserState {
  final String? username;
  final String? email;
  final int? readingGoal;
  final bool isLoading;
  final String? error;

  UserState({
    this.username,
    this.email,
    this.readingGoal,
    this.isLoading = false,
    this.error,
  });

  // Helper to create a new state with updated values
  UserState copyWith({
    String? username,
    String? email,
    int? readingGoal,
    bool? isLoading,
    String? error,
  }) {
    return UserState(
      username: username ?? this.username,
      email: email ?? this.email,
      readingGoal: readingGoal ?? this.readingGoal,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// Notifier to manage user state
class UserNotifier extends StateNotifier<UserState> {
  UserNotifier() : super(UserState()) {
    fetchUserData(); // Fetch data on initialization
  }

  Future<void> fetchUserData() async {
    if (state.username != null &&
        state.email != null &&
        state.readingGoal != null) {
      return; // Skip if all data is already cached
    }
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("No user logged in");
      }
      final userData =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

      if (!userData.exists) {
        throw Exception("User data not found");
      }

      final data = userData.data()!;
      state = UserState(
        username: data['username'] as String?,
        email: data['email'] as String?,
        readingGoal: data['readingGoal'] as int?,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateReadingGoal(int newGoal) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("No user logged in");
      }
      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid);
      await docRef.update({'readingGoal': newGoal});

      // Update local state after successful Firestore update
      state = state.copyWith(readingGoal: newGoal);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

// Define the provider
final userProvider = StateNotifierProvider<UserNotifier, UserState>(
  (ref) => UserNotifier(),
);
