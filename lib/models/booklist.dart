import 'package:book_app/models/book.dart';

class BookList {
  final String id;
  final String name;
  final List<Book> books;

  BookList({required this.id, required this.name, required this.books});

  factory BookList.fromMap(String id, Map<String, dynamic> data) {
    return BookList(
      id: id,
      name: data['name'],
      books:
          (data['books'] as List<dynamic>? ?? [])
              .map((book) => Book.fromMap(book))
              .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'books': books.map((book) => book.toMap()).toList()};
  }
}
