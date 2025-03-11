import 'package:book_app/models/book.dart';
import 'package:book_app/models/booklist.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookRepository {
  final FirebaseFirestore _firestore;
  late final CollectionReference _listsCollection;

  BookRepository(this._firestore, String userId) {
    _listsCollection = _firestore.collection('users/$userId/book_lists');
  }

  Stream<List<BookList>> getBookLists() {
    return _listsCollection.snapshots().map(
      (snapshot) =>
          snapshot.docs
              .map(
                (doc) => BookList.fromMap(
                  doc.id,
                  doc.data() as Map<String, dynamic>,
                ),
              )
              .toList(),
    );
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
  }
}
