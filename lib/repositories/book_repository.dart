import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:book_app/models/book.dart';
import 'package:book_app/models/booklist.dart';

// Dependency Providers (assuming these are in a separate file)
final firebaseFirestoreProvider = Provider((ref) => FirebaseFirestore.instance);
final firebaseAuthProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((
  ref,
) async {
  return await SharedPreferences.getInstance();
});

// Book Repository
class BookRepository {
  final FirebaseFirestore _firestore;
  late final CollectionReference _listsCollection;

  BookRepository(this._firestore, String userId) {
    _listsCollection = _firestore.collection('users/$userId/book_lists');
  }

  Future<void> updateBookReadDates(
    Book book, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    Map<String, DateTime?> newReadDate = Map.from(book.readDate);
    if (startDate != null) newReadDate['startDate'] = startDate;
    if (endDate != null) newReadDate['endDate'] = endDate;
    book.readDate = newReadDate;

    if (book.listName != null) {
      String listName = book.listName!;
      await removeBookFromList(listName, book);
      await addBookToList(listName, book);
    }
  }

  Future<void> addBookToList(String listId, Book book) async {
    if (book.listName != null) {
      await removeBookFromList(book.listName!, book);
    } else {
      final querySnapshot = await _listsCollection.get();
      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final books = List<Map<String, dynamic>>.from(data['books']);
        if (books.any((b) => b['title'] == book.title)) {
          await removeBookFromList(doc.id, book);
        }
      }
    }
    book.listName = listId;
    final docRef = _listsCollection.doc(listId);
    final docSnapshot = await docRef.get();

    if (docSnapshot.exists) {
      final data = docSnapshot.data() as Map<String, dynamic>;
      final books = List<Map<String, dynamic>>.from(data['books']);
      books.add(book.toMap());
      await docRef.update({'books': books});
    } else {
      await docRef.set({
        'name': listId,
        'books': [book.toMap()],
      });
    }
  }

  Future<void> removeBookFromList(String listId, Book book) async {
    book.listName = null;
    final docRef = _listsCollection.doc(listId);
    final docSnapshot = await docRef.get();

    if (docSnapshot.exists) {
      final data = docSnapshot.data() as Map<String, dynamic>;
      final books = List<Map<String, dynamic>>.from(data['books']);
      books.removeWhere((b) => b['title'] == book.title);
      await docRef.update({'books': books});
    }
  }

  Future<void> initializeDefaultLists() async {
    const defaultLists = [
      'currently_reading',
      'to_be_read',
      'finished',
      'did_not_finish',
    ];

    for (String listName in defaultLists) {
      final docRef = _listsCollection.doc(listName);
      final docSnapshot = await docRef.get();
      if (!docSnapshot.exists) {
        await docRef.set({'name': listName, 'books': []});
      }
    }
  }

  Future<List<BookList>> getBookListsOnce() async {
    final snapshot = await _listsCollection.get();
    return snapshot.docs
        .map(
          (doc) => BookList.fromMap(doc.id, doc.data() as Map<String, dynamic>),
        )
        .toList();
  }

  Stream<List<BookList>> getBookListsStream() {
    return _listsCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map(
            (doc) =>
                BookList.fromMap(doc.id, doc.data() as Map<String, dynamic>),
          )
          .toList();
    });
  }
}

// Book Provider and Notifier
final bookProvider = StateNotifierProvider<BookNotifier, List<BookList>>((ref) {
  final firestore = ref.read(firebaseFirestoreProvider);
  final prefs = ref.watch(sharedPreferencesProvider).value;
  final user = ref.watch(firebaseAuthProvider).value;
  return BookNotifier(
    BookRepository(firestore, user?.uid ?? ''),
    prefs,
    user?.uid,
  );
});

class BookNotifier extends StateNotifier<List<BookList>> {
  final BookRepository _repository;
  final SharedPreferences? _prefs;
  final String? _userId;
  StreamSubscription? _subscription;
  static const String cacheKey = 'book_lists_cache';

  BookNotifier(this._repository, this._prefs, this._userId) : super([]) {
    _loadBookLists();
  }

  // Future<void> reorderLists(int oldIndex, int newIndex) async {
  //   if (_userId == null) return;

  //   // local reorder
  //   if (oldIndex < newIndex) {
  //     newIndex -= 1;
  //   }

  //   final List<BookList> newLists = List.from(state);
  //   final BookList item = newLists.removeAt(oldIndex);
  //   newLists.insert(newIndex, item);
  //   state = newLists; // update in ui
  //   print('New state: ${state.map((l) => l.name).toList()}');

  //   // Update order in Firestore
  //   final batch = _repository._firestore.batch();
  //   for (int i = 0; i < newLists.length; i++) {
  //     final docRef = _repository._listsCollection.doc(newLists[i].name);
  //     batch.update(docRef, {'order': i});
  //   }
  //   await batch.commit();

  //   // Update cache in SharedPreferences
  //   if (_prefs != null) {
  //     await _prefs.setString(
  //       '$_userId$cacheKey',
  //       json.encode({
  //         'timestamp': DateTime.now().millisecondsSinceEpoch,
  //         'bookLists': newLists.map((list) => list.toMap()).toList(),
  //         'listOrder': newLists.map((list) => list.name).toList(),
  //       }),
  //     );
  //   }
  // }

  Future<void> _loadBookLists() async {
    if (_userId == null || _userId.isEmpty) {
      state = [];
      _subscription?.cancel();
      return;
    }

    // Initialize default lists for new users
    await _repository.initializeDefaultLists();

    // Load from cache first
    if (_prefs != null) {
      final cachedString = _prefs.getString('$_userId$cacheKey');
      if (cachedString != null) {
        final cachedData = json.decode(cachedString) as Map<String, dynamic>;
        final List<dynamic> cachedLists = cachedData['bookLists'];
        state =
            cachedLists
                .map(
                  (data) => BookList.fromMap(
                    data['name'],
                    data as Map<String, dynamic>,
                  ),
                )
                .toList();
      }
    }

    // Fetch initial data and update cache
    final initialLists = await _repository.getBookListsOnce();
    state = initialLists;
    if (_prefs != null) {
      await _prefs.setString(
        '$_userId$cacheKey',
        json.encode({
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'bookLists': initialLists.map((list) => list.toMap()).toList(),
        }),
      );
    }

    // Listen to Firestore updates
    _subscription?.cancel();
    _subscription = _repository.getBookListsStream().listen(
      (lists) {
        state = lists;
        if (_prefs != null) {
          _prefs.setString(
            '$_userId$cacheKey',
            json.encode({
              'timestamp': DateTime.now().millisecondsSinceEpoch,
              'bookLists': lists.map((list) => list.toMap()).toList(),
            }),
          );
        }
      },
      onError: (error) {
        print("Error loading book lists: $error");
      },
    );
  }

  Future<void> syncBookLists() async {
    if (_userId == null) return;
    final lists = await _repository.getBookListsOnce();
    state = lists;
    if (_prefs != null) {
      await _prefs.setString(
        '$_userId$cacheKey',
        json.encode({
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'bookLists': lists.map((list) => list.toMap()).toList(),
        }),
      );
    }
  }

  Future<void> updateBookReadDates(
    Book book, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (_userId == null) return;
    await _repository.updateBookReadDates(
      book,
      startDate: startDate,
      endDate: endDate,
    );
    await syncBookLists(); // Refresh state and cache
  }

  Future<void> addBookToList(String listId, Book book) async {
    if (_userId == null) return;
    await _repository.addBookToList(listId, book);
    await syncBookLists(); // Refresh state and cache
  }

  Future<void> removeBookFromList(String listId, Book book) async {
    if (_userId == null) return;
    await _repository.removeBookFromList(listId, book);
    await syncBookLists(); // Refresh state and cache
  }

  Future<void> initializeDefaultLists() async {
    if (_userId == null) return;
    await _repository.initializeDefaultLists();
    await syncBookLists(); // Refresh state and cache
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
