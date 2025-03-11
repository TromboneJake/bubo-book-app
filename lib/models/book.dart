import 'package:book_app/models/author.dart';

class Book {
  final String title;
  final List<Author> authors;
  final String isbn;
  final String coverUrl;
  final int pageCount;
  final String publishYear;
  final String description;
  final bool isFinished;
  Map<String, DateTime?> readDate;
  String? listName;

  Book({
    required this.title,
    required this.authors,
    required this.isbn,
    required this.publishYear,
    this.coverUrl = '',
    this.pageCount = 0,
    this.description = '',
    this.isFinished = false,
    this.readDate = const {'startDate': null, 'endDate': null},
    this.listName,
  });

  factory Book.fromMap(Map<String, dynamic> data) {
    Map<String, DateTime?> readDateMap = {'startDate': null, 'endDate': null};
    if (data['readDate'] != null) {
      readDateMap = (data['readDate'] as Map<String, dynamic>).map(
        (key, value) =>
            MapEntry(key, value != null ? DateTime.parse(value) : null),
      );
    }

    return Book(
      title: data['title'],
      authors:
          (data['authors'] as List<dynamic>)
              .map((author) => Author.fromMap(author))
              .toList(),
      isbn: data['isbn'],
      coverUrl: data['coverUrl'] ?? '',
      pageCount: data['pageCount'] ?? 0,
      publishYear: data['publishYear'],
      description: data['description'] ?? '',
      isFinished: data['isFinished'] ?? false,
      readDate: readDateMap,
      listName: data['listName'],
    );
  }

  Map<String, dynamic> toMap() {
    final readDateForStorage = readDate.map(
      (key, value) => MapEntry(key, value?.toIso8601String()),
    );

    return {
      'title': title,
      'authors': authors.map((author) => author.toMap()).toList(),
      'isbn': isbn,
      'coverUrl': coverUrl,
      'pageCount': pageCount,
      'publishYear': publishYear,
      'description': description,
      'isFinished': isFinished,
      'readDate': readDateForStorage,
      'listName': listName,
    };
  }
}
