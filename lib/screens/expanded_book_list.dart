import 'package:book_app/models/booklist.dart';
import 'package:book_app/providers/book_list_provider.dart';
import 'package:book_app/screens/book_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExpandedBookList extends ConsumerWidget {
  const ExpandedBookList({super.key, required this.list});
  final BookList list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(list.name.replaceAll('_', ' ').toUpperCase())),
      body: Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child:
            list.books.isEmpty
                ? Center(
                  child: Text(
                    '${list.name.replaceAll('_', ' ').toUpperCase()} IS EMPTY',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                )
                : ListView.builder(
                  itemCount: list.books.length,
                  itemBuilder: (context, index) {
                    final book = list.books[(list.books.length - 1) - index];
                    return Dismissible(
                      key: Key(book.title),
                      onDismissed: (direction) {
                        ref
                            .read(bookRepositoryProvider)
                            .removeBookFromList(list.id, book);
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${book.title} removed from ${list.name.replaceAll('_', ' ').toUpperCase()}',
                            ),
                          ),
                        );
                      },
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                      BookInfoScreen(searchResult: book),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(
                            top: 8,
                            right: 32,
                            bottom: 8,
                            left: 16,
                          ),
                          child: Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color:
                                      Theme.of(
                                        context,
                                      ).colorScheme.surfaceContainerLow,
                                  borderRadius: const BorderRadius.only(
                                    topRight: Radius.circular(8),
                                    bottomRight: Radius.circular(8),
                                  ),
                                ),
                                child: SizedBox(
                                  height: 150,
                                  width: 100,
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.only(
                                      topRight: Radius.circular(8),
                                      bottomRight: Radius.circular(8),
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
                              SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      book.title,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium!.copyWith(
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.onSurface,
                                      ),
                                    ),
                                    Text(
                                      book.authors
                                          .map((a) => a.name)
                                          .join(', '),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleSmall!.copyWith(
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.onSurface,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      book.description.isNotEmpty
                                          ? book.description
                                          : 'No description available',
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface.withAlpha(200),
                                      ),
                                    ),
                                    SizedBox(height: 8),

                                    Text(
                                      book.publishYear,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface.withAlpha(150),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
      ),
    );
  }
}
