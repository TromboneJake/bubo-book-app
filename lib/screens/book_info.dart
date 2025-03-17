import 'package:book_app/models/author.dart';
import 'package:book_app/models/book.dart';
import 'package:book_app/models/booklist.dart';
import 'package:book_app/providers/book_list_provider.dart';
import 'package:book_app/widgets/read_dates_bottom_sheet.dart';
import 'package:book_app/widgets/searchanchorbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:intl/intl.dart';

class BookInfoScreen extends ConsumerStatefulWidget {
  const BookInfoScreen({super.key, required this.searchResult});

  final dynamic searchResult;

  @override
  ConsumerState<BookInfoScreen> createState() => _BookInfoScreenState();
}

class _BookInfoScreenState extends ConsumerState<BookInfoScreen> {
  String? _selectedListId;
  late Book _book;
  bool _isLoading = true;
  String? _averageRating;
  int? _ratingCount;

  @override
  void initState() {
    super.initState();
    if (widget.searchResult is Book) {
      // If searchResult is already a book, just use it
      _book = widget.searchResult as Book;
      _getRating(_book);
      _isLoading = false;
      _selectedListId = _book.listName;
    } else {
      // Otherwise, convert from searchResult
      _book = _convertToBook(widget.searchResult);
      _getRating(_book);
      // _enhanceBookDetails();
    }
  }

  Future<void> _getRating(Book book) async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await http.get(
        Uri.parse('http://openlibrary.org/search.json?q=${book.isbn}'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['docs'] != null && (data['docs'] as List).isNotEmpty) {
          final result = data['docs'][0];
          String? workKey = result['key'];
          if (workKey != null) {
            try {
              final ratingResponse = await http.get(
                Uri.parse('http://openlibrary.org$workKey/ratings.json'),
              );
              if (ratingResponse.statusCode == 200) {
                final ratingData = jsonDecode(ratingResponse.body);
                _averageRating =
                    (ratingData['summary']['average']?.toDouble() ?? 0.0)
                        .toStringAsFixed(2);
                _ratingCount = ratingData['summary']['count'] as int?;
              }
            } catch (e) {
              print('Error fetching rating: $e');
            }
          }
        }
      }
    } catch (e) {
      print('Error fetching book');
    }
    setState(() {
      _isLoading = false;
    });
  }

  // Convert search Result to a Book with basic details and some placeholder info
  Book _convertToBook(dynamic searchResult) {
    return Book(
      title: searchResult['title'] ?? 'Unknown Title',
      // authors: searchResult['authors']?.join(', ') ?? 'Unknown author',
      authors:
          (searchResult['authors'] as List<dynamic>? ?? ['Unknown Author'])
              .map((name) => Author(name: name, olid: ''))
              .toList(),
      isbn: searchResult['industryIdentifiers'][0]['identifier'] ?? '',
      coverUrl: searchResult['imageLinks']['thumbnail'] ?? '',
      pageCount: searchResult['pageCount'] ?? 0,
      publishYear:
          DateTime.parse(searchResult['publishedDate']).year.toString(),
      description: searchResult['description'] ?? '',
      isFiction:
          (searchResult['categories'] as List<dynamic>?)?.contains('Fiction') ??
          false,
      categories:
          (searchResult['categories'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookLists = ref.watch(bookListsProvider);

    return Scaffold(
      appBar: AppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.825,
              child: SearchAnchorBar(),
            ),
          ),
        ],
      ),
      body:
          _isLoading
              ? Center(child: CircularProgressIndicator.adaptive())
              : Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 16.0),
                              child: Container(
                                width: 140,
                                height: 210,
                                decoration: BoxDecoration(
                                  color:
                                      Theme.of(
                                        context,
                                      ).colorScheme.surfaceContainerLow,
                                  borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(8),
                                    bottomRight: Radius.circular(8),
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(8),
                                    bottomRight: Radius.circular(8),
                                  ),
                                  child: Image.network(
                                    fit: BoxFit.cover,
                                    _book.coverUrl,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.network(
                                        'https://placehold.co/140x210/png?text=${_book.title}\n${_book.authors[0].name}',
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _book.title,
                                    overflow: TextOverflow.ellipsis,

                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge!.copyWith(
                                      color:
                                          Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8.0,
                                    ),

                                    child: SizedBox(
                                      width:
                                          MediaQuery.of(context).size.width / 2,
                                      child: Text(
                                        _book.authors
                                            .map((a) => a.name)
                                            .join(', '),
                                        // overflow: TextOverflow.ellipsis,
                                        maxLines: 3,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium!.copyWith(
                                          color:
                                              Theme.of(
                                                context,
                                              ).colorScheme.onSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${_book.pageCount} pages • Published ${_book.publishYear}',
                                    style: TextStyle(
                                      color:
                                          Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        _selectedListId != 'finished'
                                            ? EdgeInsets.symmetric(vertical: 16)
                                            : EdgeInsets.only(top: 16),
                                    child:
                                        _averageRating == null
                                            ? Text(
                                              'No rating available',
                                              style: TextStyle(
                                                color:
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.onSurface,
                                              ),
                                            )
                                            : Row(
                                              children: [
                                                Icon(
                                                  Icons.star,
                                                  color:
                                                      Theme.of(
                                                        context,
                                                      ).colorScheme.onSurface,
                                                ),
                                                SizedBox(width: 5),
                                                Text(
                                                  '$_averageRating',
                                                  style: TextStyle(
                                                    color:
                                                        Theme.of(
                                                          context,
                                                        ).colorScheme.onSurface,
                                                  ),
                                                ),
                                                Text(
                                                  ' ($_ratingCount ratings)',
                                                  style: TextStyle(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface
                                                        .withAlpha(200),
                                                  ),
                                                ),
                                              ],
                                            ),
                                  ),
                                  if (_selectedListId == 'finished')
                                    TextButton.icon(
                                      onPressed: () {
                                        showModalBottomSheet(
                                          context: context,
                                          builder:
                                              (ctx) => ReadDatesBottomSheet(
                                                book: _book,
                                                onSubmit: (
                                                  startDate,
                                                  endDate,
                                                ) async {
                                                  await ref
                                                      .read(
                                                        bookRepositoryProvider,
                                                      )
                                                      .updateBookReadDates(
                                                        _book,
                                                        startDate: startDate,
                                                        endDate: endDate,
                                                      );
                                                  setState(() {
                                                    // Updates book in repository so just refresh ui
                                                  });
                                                },
                                                initialStartDate:
                                                    _book.readDate['startDate'],
                                                initialEndDate:
                                                    _book.readDate['endDate'],
                                              ),
                                        );
                                      },
                                      icon: Icon(Icons.edit),
                                      label:
                                          _book.readDate['endDate'] != null
                                              ? Text(
                                                'Finished on ${DateFormat.yMMMd().format(_book.readDate['endDate']!)}',
                                              )
                                              : Text('No read date'),
                                      iconAlignment: IconAlignment.end,
                                      style: TextButton.styleFrom(
                                        minimumSize: Size.zero,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                      ),
                                    ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      DropdownMenu(
                                        inputDecorationTheme:
                                            InputDecorationTheme(
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                  ),
                                              constraints: BoxConstraints.tight(
                                                const Size.fromHeight(40),
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                        label: Text('Select a list'),
                                        width:
                                            MediaQuery.of(context).size.width /
                                            2,

                                        textStyle: TextStyle(
                                          fontSize: 12,
                                          color:
                                              Theme.of(
                                                context,
                                              ).colorScheme.onSurface,
                                        ),
                                        initialSelection: _selectedListId,
                                        hintText: 'Select a list',
                                        dropdownMenuEntries:
                                            bookLists.map((BookList list) {
                                              return DropdownMenuEntry<String>(
                                                value: list.id,
                                                label:
                                                    list.name
                                                        .replaceAll('_', " ")
                                                        .toUpperCase(),
                                              );
                                            }).toList(),
                                        onSelected: (String? newValue) {
                                          setState(() {
                                            _selectedListId = newValue;
                                          });
                                        },
                                      ),
                                      TextButton(
                                        onPressed:
                                            _selectedListId == null
                                                ? null
                                                : _selectedListId ==
                                                    _book.listName
                                                ? () async {
                                                  await ref
                                                      .read(
                                                        bookRepositoryProvider,
                                                      )
                                                      .removeBookFromList(
                                                        _selectedListId!,
                                                        _book,
                                                      );
                                                  setState(() {
                                                    _selectedListId == null;
                                                  });
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        '${_book.title} removed from ${bookLists.firstWhere((list) => list.id == _selectedListId).name.replaceAll('_', " ").toUpperCase()}',
                                                      ),
                                                    ),
                                                  );
                                                }
                                                : () async {
                                                  await ref
                                                      .read(
                                                        bookRepositoryProvider,
                                                      )
                                                      .addBookToList(
                                                        _selectedListId!,
                                                        _book,
                                                      );
                                                  setState(() {});
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        '${_book.title} moved to ${bookLists.firstWhere((list) => list.id == _selectedListId).name.replaceAll('_', " ").toUpperCase()}',
                                                      ),
                                                    ),
                                                  );
                                                },
                                        style: TextButton.styleFrom(
                                          minimumSize: Size.zero,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 3,
                                          ),
                                        ),
                                        child: Text(
                                          _book.listName != null
                                              ? _book.listName ==
                                                      _selectedListId
                                                  ? 'Remove from List'
                                                  : 'Move to List'
                                              : 'Add to List',
                                          style: TextStyle(
                                            color:
                                                Theme.of(
                                                  context,
                                                ).colorScheme.onSurface,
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
                      Padding(
                        padding: const EdgeInsets.only(bottom: 15.0),
                        child: Divider(),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 16, right: 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Description',
                              style: Theme.of(
                                context,
                              ).textTheme.titleLarge!.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              _book.description,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16),
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 15.0),
                      //   child: Divider(),
                      // ),
                      // Text(
                      //   'Section for more by author?',
                      //   style: TextStyle(
                      //     color: Theme.of(context).colorScheme.onSurface,
                      //   ),
                      // ),
                      // Text(
                      //   'Section for similar titles?',
                      //   style: TextStyle(
                      //     color: Theme.of(context).colorScheme.onSurface,
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
    );
  }
}
