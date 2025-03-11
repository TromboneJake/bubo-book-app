// providers.dart
import 'package:book_app/models/booklist.dart';
import 'package:book_app/providers/auth_provider.dart';
import 'package:book_app/repositories/book_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final firebaseFirestoreProvider = Provider((ref) => FirebaseFirestore.instance);

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  final user = ref.watch(authProvider).value;
  if (user == null) throw Exception('User not logged in');
  return BookRepository(firestore, user.uid);
});

final bookListsProvider = StreamProvider<List<BookList>>((ref) {
  final user = ref.watch(authProvider).value;
  if (user == null) return Stream.value([]);
  final repository = ref.watch(bookRepositoryProvider);
  return repository.getBookLists();
});
