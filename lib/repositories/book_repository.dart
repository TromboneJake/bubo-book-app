import 'dart:async';
import 'dart:convert';

import 'package:book_app/models/book.dart';
import 'package:book_app/models/booklist.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookRepository {
  final FirebaseFirestore _firestore;
  late final CollectionReference _listsCollection;
  final _cacheUpdateController = StreamController<void>.broadcast();

  BookRepository(this._firestore, String userId) {
    _listsCollection = _firestore.collection('users/$userId/book_lists');
  }

  Future<void> _updateBookListsCache(List<BookList> bookLists) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final data = {
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'bookLists':
          bookLists.map((list) {
            final map = list.toMap();
            return map;
          }).toList(),
    };
    prefs.setString('book_lists_cache', jsonEncode(data));
    print(
      'Cache updated at: ${data['timestamp']} with ${bookLists.length} lists',
    );
    print('New cache content: ${prefs.getString("book_lists_cache")}');
  }

  Future<List<BookList>> _loadBookListsCache({
    Duration ttl = const Duration(hours: 1),
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('book_lists_cache');
    // print('Cache content before load: $jsonString');

    if (jsonString != null) {
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
      final timestamp = decoded['timestamp'] as int;
      final cacheAge = DateTime.now().millisecondsSinceEpoch - timestamp;
      // Check if the cache is still valid based on ttl.
      if (cacheAge > ttl.inMilliseconds) {
        print(
          'Cache expired: cache age ($cacheAge ms) exceeded ttl (${ttl.inMilliseconds} ms)',
        );
        return [];
      }
      print(
        'Loading data from cache: cached ${decoded['bookLists'].length} lists',
      );
      // print('Raw cache data: ${decoded['bookLists']}');
      final List<dynamic> cachedLists = decoded['bookLists'];
      return cachedLists
          .map(
            (data) =>
                BookList.fromMap(data['name'], data as Map<String, dynamic>),
          )
          .toList();
    }
    print('No cache found');
    return [];
  }

  Future<List<BookList>> syncBookLists() async {
    print('Syncing lists from Firestore');
    await invalidateCache();

    final snapshot = await _listsCollection.get();
    final lists =
        snapshot.docs
            .map(
              (doc) =>
                  BookList.fromMap(doc.id, doc.data() as Map<String, dynamic>),
            )
            .toList();

    print('Fetched ${lists.length} lists from Firestore');
    await _updateBookListsCache(lists);
    return lists;
  }

  Stream<List<BookList>> getBookLists() async* {
    // Initial load from cache or Firestore
    final cachedLists = await _loadBookListsCache();
    if (cachedLists.isNotEmpty) {
      print('Initial yield from cache');
      yield cachedLists;
    } else {
      print('No valid cache, fetching from Firestore');
      final snapshot = await _listsCollection.get();
      final lists =
          snapshot.docs
              .map(
                (doc) => BookList.fromMap(
                  doc.id,
                  doc.data() as Map<String, dynamic>,
                ),
              )
              .toList();
      await _updateBookListsCache(lists);
      yield lists;
    }

    await for (final _ in _cacheUpdateController.stream) {
      final updatedLists = await _loadBookListsCache();
      if (updatedLists.isNotEmpty) {
        print('Yielding updated cache data');
        yield updatedLists;
      }
    }
  }

  Future<void> _notifyCacheUpdated() async {
    _cacheUpdateController.add(null);
  }

  Future<void> updateBookReadDates(
    Book book, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    String? originalListName = book.listName;

    // update dates
    if (startDate != null) {
      book.readDate['startDate'] = startDate;
    }
    if (endDate != null) {
      book.readDate['endDate'] = endDate;
    }

    // if book is in a list it will need to be readded to give list the new version
    if (originalListName != null) {
      await removeBookFromList(originalListName, book);
      await addBookToList(originalListName, book);
    }
  }

  Future<void> addBookToList(String listId, Book book) async {
    if (book.listName != null) {
      await removeBookFromList(book.listName!, book);
    } else {
      // Check all lists to remove the book if it exists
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
    await invalidateCache();
    final snapshot = await _listsCollection.get();
    final lists =
        snapshot.docs
            .map(
              (doc) =>
                  BookList.fromMap(doc.id, doc.data() as Map<String, dynamic>),
            )
            .toList();
    await _updateBookListsCache(lists);
    await _notifyCacheUpdated();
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
      await invalidateCache();
      final snapshot = await _listsCollection.get();
      final lists =
          snapshot.docs
              .map(
                (doc) => BookList.fromMap(
                  doc.id,
                  doc.data() as Map<String, dynamic>,
                ),
              )
              .toList();
      await _updateBookListsCache(lists);
      await _notifyCacheUpdated();
    }
  }

  Future<void> initializeDefaultLists() async {
    final defaultLists = [
      'currently_reading',
      'to_be_read',
      'finished',
      'did_not_finish',
    ];

    for (String listName in defaultLists) {
      final docRef = _listsCollection.doc(listName);
      final docSnapshot = await docRef.get();

      if (!docSnapshot.exists) {
        // Create lists if they don't exist
        await _listsCollection.doc(listName).set({
          'name': listName,
          'books': [],
        });
      }
      // Do nothing if they exist because they don't have to be initialized
    }
    // Invalidate cache
    invalidateCache();
  }

  void dispose() {
    _cacheUpdateController.close();
  }

  Future<void> invalidateCache() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('book_lists_cache');
    await prefs.setInt(
      'last_sync_timestamp',
      DateTime.now().millisecondsSinceEpoch,
    );
    print('Cache invalidated and timestamp updated');
  }
}
