import 'package:book_app/screens/book_info.dart';
import 'package:book_app/screens/expanded_book_list.dart';
import 'package:flutter/material.dart';
import 'package:book_app/models/booklist.dart';

class BookListWidget extends StatelessWidget {
  const BookListWidget({super.key, required this.list});

  final BookList list;

  @override
  Widget build(BuildContext context) {
    list.books.sort((a, b) {
      final dateA = a.readDate['endDate'];
      final dateB = b.readDate['endDate']; // Fallback for null dates

      if (dateA == null && dateB == null) {
        return 0; // They are equal so keep them in current order
      }

      if (dateA == null) {
        return -1; // Put Before Date B
      }
      if (dateB == null) {
        return 1; // Put after Date A
      }

      return dateB.compareTo(dateA); // Sort descending (most recent first)
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                list.name.replaceAll('_', ' ').toUpperCase(),
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              IconButton.outlined(
                padding: EdgeInsets.all(4),
                constraints: BoxConstraints(),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (ctx) => ExpandedBookList(list: list),
                    ),
                  );
                },
                icon: Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: Card.outlined(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children:
                      list.books.isEmpty
                          ? [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Center(
                                child: Text(
                                  'No books in this list yet',
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface.withAlpha(150),
                                  ),
                                ),
                              ),
                            ),
                          ]
                          : list.books.map((book) {
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) => BookInfoScreen(
                                                searchResult: book,
                                              ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.surfaceContainerLow,
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(8),
                                        ),
                                      ),
                                      child: SizedBox(
                                        height: 150,
                                        width: 100,
                                        child: ClipRRect(
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                          child: Image.network(
                                            book.coverUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (
                                              context,
                                              error,
                                              stackTrace,
                                            ) {
                                              return Image.network(
                                                'https://placehold.co/100x150/png?text=${book.title}\n${book.authors[0].name}',
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
