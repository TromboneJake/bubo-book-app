import 'package:book_app/models/book.dart';
import 'package:book_app/models/booklist.dart';
import 'package:book_app/providers/book_list_provider.dart';
import 'package:book_app/screens/book_info.dart';
import 'package:book_app/widgets/read_dates_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ExpandedBookList extends ConsumerStatefulWidget {
  const ExpandedBookList({super.key, required this.list});
  final BookList list;

  @override
  ConsumerState<ExpandedBookList> createState() => _ExpandedBookList();
}

class _ExpandedBookList extends ConsumerState<ExpandedBookList> {
  // late List<Book> books;

  // @override
  // void initState() {
  //   super.initState();
  //   books = List.from(widget.list.books);
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.list.name.replaceAll('_', ' ').toUpperCase()),
      ),
      body: Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child:
            widget.list.books.isEmpty
                ? Center(
                  child: Text(
                    '${widget.list.name.replaceAll('_', ' ').toUpperCase()} IS EMPTY',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                )
                : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: widget.list.books.length,
                        itemBuilder: (context, index) {
                          final book = widget.list.books[index];
                          return Dismissible(
                            key: Key(book.title),
                            background: Container(
                              color:
                                  Theme.of(context).colorScheme.errorContainer,
                              child: Icon(
                                Icons.delete_forever_rounded,
                                size: 50,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onErrorContainer.withAlpha(150),
                              ),
                            ),
                            confirmDismiss: (direction) async {
                              bool? confirm = await showDialog<bool>(
                                context: context,
                                builder:
                                    (context) => AlertDialog(
                                      title: Text(
                                        'Confirm',
                                        style: TextStyle(
                                          color:
                                              Theme.of(context)
                                                  .colorScheme
                                                  .onSecondaryContainer,
                                        ),
                                      ),
                                      content: Text(
                                        'Are you sure you want to remove ${book.title} from this list?',
                                        style: TextStyle(
                                          color:
                                              Theme.of(context)
                                                  .colorScheme
                                                  .onSecondaryContainer,
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed:
                                              () => Navigator.of(
                                                context,
                                              ).pop(false), // Cancel
                                          child: Text('No'),
                                        ),
                                        ElevatedButton(
                                          onPressed:
                                              () => Navigator.of(
                                                context,
                                              ).pop(true), // Confirm
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Theme.of(
                                                  context,
                                                ).colorScheme.primary,
                                          ),
                                          child: Text(
                                            'Yes',
                                            style: TextStyle(
                                              color:
                                                  Theme.of(
                                                    context,
                                                  ).colorScheme.onPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                              );
                              return confirm ?? false;
                            },
                            onDismissed: (direction) {
                              setState(() {
                                widget.list.books.removeAt(index);
                              });
                              ref
                                  .read(bookRepositoryProvider)
                                  .removeBookFromList(widget.list.id, book);
                              ScaffoldMessenger.of(context).clearSnackBars();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${book.title} removed from ${widget.list.name.replaceAll('_', ' ').toUpperCase()}',
                                  ),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    onPressed: () {
                                      setState(() {
                                        widget.list.books.insert(index, book);
                                      });
                                      ref
                                          .read(bookRepositoryProvider)
                                          .addBookToList(widget.list.id, book);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).clearSnackBars();
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${book.title} add back to ${widget.list.name.replaceAll('_', ' ').toUpperCase()}',
                                          ),
                                        ),
                                      );
                                    },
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface
                                                  .withAlpha(200),
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          Text(
                                            book.pageCount > 0
                                                ? '${book.pageCount.toString()} pages'
                                                : 'Page count unavailable',
                                            style: TextStyle(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface
                                                  .withAlpha(150),
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          if (book.listName == 'finished')
                                            Row(
                                              children: [
                                                Text(
                                                  book.readDate['endDate'] !=
                                                          null
                                                      ? 'Finished on ${DateFormat.yMMMd().format(book.readDate['endDate']!)}'
                                                      : 'No reading data available. ',
                                                  style: TextStyle(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface
                                                        .withAlpha(150),
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                ),
                                                if (book.readDate['endDate'] ==
                                                    null)
                                                  TextButton(
                                                    style: TextButton.styleFrom(
                                                      padding: EdgeInsets.zero,
                                                      minimumSize: Size.zero,
                                                      tapTargetSize:
                                                          MaterialTapTargetSize
                                                              .shrinkWrap,
                                                    ),
                                                    onPressed: () {
                                                      showModalBottomSheet(
                                                        context: context,
                                                        builder:
                                                            (
                                                              ctx,
                                                            ) => ReadDatesBottomSheet(
                                                              book: book,
                                                              onSubmit: (
                                                                startDate,
                                                                endDate,
                                                              ) async {
                                                                await ref
                                                                    .read(
                                                                      bookRepositoryProvider,
                                                                    )
                                                                    .updateBookReadDates(
                                                                      book,
                                                                      startDate:
                                                                          startDate,
                                                                      endDate:
                                                                          endDate,
                                                                    );
                                                                setState(() {
                                                                  // Updates book in repository so just refresh ui
                                                                });
                                                              },
                                                              initialStartDate:
                                                                  book.readDate['startDate'],
                                                              initialEndDate:
                                                                  book.readDate['endDate'],
                                                            ),
                                                      );
                                                    },
                                                    child: Text(
                                                      'Add dates',
                                                      style: TextStyle(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .primary
                                                            .withAlpha(150),
                                                      ),
                                                    ),
                                                  ),
                                              ],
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
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'Swipe to remove a book from this list',
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withAlpha(100),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
      ),
    );
  }
}
