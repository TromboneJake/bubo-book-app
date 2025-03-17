import 'package:book_app/models/booklist.dart';
import 'package:book_app/providers/auth_provider.dart'; // Your auth provider
import 'package:book_app/repositories/book_repository.dart'; // Adjusted BookRepository
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

final firebaseFirestoreProvider = Provider((ref) => FirebaseFirestore.instance);

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((
  ref,
) async {
  return await SharedPreferences.getInstance();
});

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  final user = ref.watch(authProvider).value;
  if (user == null) throw Exception('User not logged in');
  return BookRepository(firestore, user.uid);
});

final bookListsProvider = StateNotifierProvider<BookNotifier, List<BookList>>((
  ref,
) {
  final repository = ref.watch(bookRepositoryProvider);
  final prefs = ref.watch(sharedPreferencesProvider).value;
  final user = ref.watch(authProvider).value;
  return BookNotifier(repository, prefs, user?.uid);
});
