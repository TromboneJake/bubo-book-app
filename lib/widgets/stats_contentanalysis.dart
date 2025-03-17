import 'package:book_app/models/book.dart';
import 'package:book_app/models/booklist.dart';
import 'package:book_app/providers/book_list_provider.dart';
import 'package:book_app/providers/habit_provider.dart';
import 'package:book_app/widgets/book_per_month_chart.dart';
import 'package:book_app/widgets/top_genre_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ContentAnalysis extends ConsumerStatefulWidget {
  const ContentAnalysis({super.key});

  @override
  ConsumerState<ContentAnalysis> createState() => _ContentAnalysisState();
}

class _ContentAnalysisState extends ConsumerState<ContentAnalysis> {
  @override
  Widget build(BuildContext context) {
    final bookLists = ref.watch(bookListsProvider);

    final BookList finishedList = bookLists.firstWhere(
      (list) => list.name == 'finished',
    );

    final mostReadAuthors = _getMostReadAuthors(finishedList).entries.toList();
    print(mostReadAuthors.length);

    return Container(
      width: double.infinity,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Content Analysis',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.all(12),
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: TopGenreChart(list: finishedList),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: 16, right: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Top Genres',
                            style: Theme.of(
                              context,
                            ).textTheme.titleSmall!.copyWith(
                              color:
                                  Theme.of(
                                    context,
                                  ).colorScheme.onSecondaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          ListView.builder(
                            shrinkWrap: true, // If inside a Column/Row
                            itemCount: _getTopGenres(finishedList).length,
                            itemBuilder: (context, index) {
                              final entry = _getTopGenres(
                                finishedList,
                              ).entries.elementAt(index);
                              return Padding(
                                padding: EdgeInsets.only(top: 8, bottom: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color:
                                            [
                                              Theme.of(
                                                context,
                                              ).colorScheme.primary, // 1st
                                              Theme.of(
                                                context,
                                              ).colorScheme.secondary, // 2nd
                                              Theme.of(
                                                context,
                                              ).colorScheme.tertiary, // 3rd
                                            ][index],
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      '${entry.key} (${((entry.value / finishedList.books.length) * 100).toStringAsFixed(0)}%)',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium!.copyWith(
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.onSecondaryContainer,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Most Read Authors',
                        style: Theme.of(context).textTheme.titleSmall!.copyWith(
                          color:
                              Theme.of(
                                context,
                              ).colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '1. ${mostReadAuthors[0].key.toString()} (${mostReadAuthors[0].value} ${mostReadAuthors[1].value > 1 ? 'books' : 'book'})',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium!.copyWith(
                                color:
                                    Theme.of(
                                      context,
                                    ).colorScheme.onSecondaryContainer,
                              ),
                            ),
                            Text(
                              '2. ${mostReadAuthors[1].key.toString()} (${mostReadAuthors[1].value} ${mostReadAuthors[1].value > 1 ? 'books' : 'book'} )',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium!.copyWith(
                                color:
                                    Theme.of(
                                      context,
                                    ).colorScheme.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '3. ${mostReadAuthors[2].key.toString()} (${mostReadAuthors[2].value} ${mostReadAuthors[1].value > 1 ? 'books' : 'book'})',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium!.copyWith(
                                color:
                                    Theme.of(
                                      context,
                                    ).colorScheme.onSecondaryContainer,
                              ),
                            ),
                            Text(
                              '4. ${mostReadAuthors[3].key.toString()} (${mostReadAuthors[3].value} ${mostReadAuthors[1].value > 1 ? 'books' : 'book'})',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium!.copyWith(
                                color:
                                    Theme.of(
                                      context,
                                    ).colorScheme.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  spacing: 50,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getAverageBookLength(finishedList).toString(),
                          style: Theme.of(
                            context,
                          ).textTheme.displaySmall!.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Average Pages',
                          style: TextStyle(
                            color:
                                Theme.of(
                                  context,
                                ).colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getFictionNonFiction(
                            finishedList,
                          )['fictionCount'].toString(),
                          style: Theme.of(
                            context,
                          ).textTheme.displaySmall!.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Fiction',
                          style: TextStyle(
                            color:
                                Theme.of(
                                  context,
                                ).colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getFictionNonFiction(
                            finishedList,
                          )['nonFictionCount'].toString(),
                          style: Theme.of(
                            context,
                          ).textTheme.displaySmall!.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Non-Fiction',
                          style: TextStyle(
                            color:
                                Theme.of(
                                  context,
                                ).colorScheme.onSecondaryContainer,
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
  }
}

// HELPERS
Map<String, int> _getTopGenres(BookList list) {
  final genreCounts = <String, int>{};
  for (var book in list.books) {
    if (book.categories.isNotEmpty) {
      String key = book.categories.join(", ");
      genreCounts[key] = (genreCounts[key] ?? 0) + 1;
    }
  }

  List<MapEntry<String, int>> sortedEntries =
      genreCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  return Map.fromEntries(sortedEntries.take(3));
}

Map<String, int> _getMostReadAuthors(BookList list) {
  final authorCounts = <String, int>{};
  for (var book in list.books) {
    if (book.authors.isNotEmpty) {
      String key = book.authors.map((author) => author.name).join(", ");
      authorCounts[key] = (authorCounts[key] ?? 0) + 1;
    }
  }

  List<MapEntry<String, int>> sortedEntries =
      authorCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  return Map.fromEntries(sortedEntries.take(4));
}

int _getAverageBookLength(BookList list) {
  List<Book> booksWithPageCount =
      list.books.where((book) => book.pageCount != 0).toList();
  if (booksWithPageCount.isEmpty) return 0;
  return booksWithPageCount.fold<int>(0, (sum, book) => sum + book.pageCount) ~/
      booksWithPageCount.length;
}

Map<String, int> _getFictionNonFiction(BookList list) {
  return {
    'fictionCount': list.books.where((book) => book.isFiction == true).length,
    'nonFictionCount':
        list.books.where((book) => book.isFiction == false).length,
  };
}
