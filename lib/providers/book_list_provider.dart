// providers.dart
import 'package:book_app/models/booklist.dart';
import 'package:book_app/providers/auth_provider.dart';
import 'package:book_app/repositories/book_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

final firebaseFirestoreProvider = Provider((ref) => FirebaseFirestore.instance);

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  final user = ref.watch(authProvider).value;
  if (user == null) throw Exception('User not logged in');
  return BookRepository(firestore, user.uid);
});

final bookListsProvider = StreamProvider<List<BookList>>((ref) async* {
  final user = ref.watch(authProvider).value;
  if (user == null) yield* Stream.value([]);
  final repository = ref.watch(bookRepositoryProvider);
  final prefs = await SharedPreferences.getInstance();
  final lastSyncTime = prefs.getInt('last_sync_timestamp');
  final now = DateTime.now().millisecondsSinceEpoch;

  if (lastSyncTime == null ||
      (now - lastSyncTime > const Duration(minutes: 15).inMilliseconds)) {
    print('Syncing with Firestore - cache potentially stale');
    await repository.syncBookLists();
  }
  yield* repository.getBookLists();
});
