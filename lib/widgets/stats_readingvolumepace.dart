import 'package:book_app/models/booklist.dart';
import 'package:book_app/providers/book_list_provider.dart';
import 'package:book_app/providers/habit_provider.dart';
import 'package:book_app/widgets/book_per_month_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReadingVolumeAndPace extends ConsumerStatefulWidget {
  const ReadingVolumeAndPace({super.key});

  @override
  ConsumerState<ReadingVolumeAndPace> createState() =>
      _ReadingVolumeAndPaceState();
}

class _ReadingVolumeAndPaceState extends ConsumerState<ReadingVolumeAndPace> {
  @override
  Widget build(BuildContext context) {
    final habitData = ref.watch(habitProvider);
    final bookLists = ref.watch(bookListsProvider);

    final BookList finishedList = bookLists.firstWhere(
      (list) => list.name == 'finished',
    );

    final currentYear = DateTime.now().year;
    final currentMonth = DateTime.now().month;
    final int currentStreak = _getLongestStreak(habitData);

    return SizedBox(
      width: double.infinity,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reading Volume & Pace',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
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
                          finishedList.books.length.toString(),
                          style: Theme.of(
                            context,
                          ).textTheme.displaySmall!.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Lifetime',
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
                          finishedList.books
                              .where(
                                (book) =>
                                    book.readDate['endDate'] != null &&
                                    book.readDate['endDate']!.year ==
                                        currentYear,
                              )
                              .length
                              .toString(),
                          style: Theme.of(
                            context,
                          ).textTheme.displaySmall!.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'This Year',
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
                          finishedList.books
                              .where(
                                (book) =>
                                    book.readDate['endDate'] != null &&
                                    book.readDate['endDate']!.month ==
                                        currentMonth &&
                                    book.readDate['endDate']!.year ==
                                        currentYear,
                              )
                              .length
                              .toString(),
                          style: Theme.of(
                            context,
                          ).textTheme.displaySmall!.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'This Month',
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
              Padding(
                padding: const EdgeInsets.all(12),
                child: Container(
                  width: double.infinity,
                  height: 233,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(
                          'Books Read Last Year vs. This Year',
                          style: TextStyle(
                            color:
                                Theme.of(
                                  context,
                                ).colorScheme.onSecondaryContainer,
                          ),
                        ),
                        SizedBox(height: 16),
                        SizedBox(
                          height: 165,
                          child: BookPerMonthChart(list: finishedList),
                        ),
                      ],
                    ),
                  ),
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
                          _getBooksPerMonth(finishedList).toStringAsFixed(2),
                          style: Theme.of(
                            context,
                          ).textTheme.displaySmall!.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Books per Month',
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
                          currentStreak.toString(),
                          style: Theme.of(
                            context,
                          ).textTheme.displaySmall!.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Longest Reading Streak',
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
int _getLongestStreak(Map<DateTime, bool> habitData) {
  if (habitData.isEmpty) return 0;

  final sortedDates = habitData.keys.toList()..sort((a, b) => b.compareTo(a));

  int count = 0;
  int longestStreak = 0;
  DateTime? previousDate;

  for (final date in sortedDates) {
    // This will treat gaps as false in case of missing data
    if (previousDate != null && previousDate.difference(date).inDays > 1) {
      if (count > longestStreak) {
        longestStreak = count;
      }
      count = 0;
    }

    if (habitData[date] == true) {
      count++;
    } else {
      if (count > longestStreak) {
        longestStreak = count;
      }
      count = 0;
    }
    if (count > longestStreak) {
      longestStreak = count;
    }
    previousDate = date;
  }
  return longestStreak;
}

double _getBooksPerMonth(BookList list) {
  List<int> booksPerMonth;

  List<DateTime> months =
      list.books
          .where((book) => book.readDate['endDate'] != null)
          .map(
            (book) => DateTime(
              book.readDate['endDate']!.year,
              book.readDate['endDate']!.month,
            ),
          )
          .toSet()
          .toList()
        ..sort();

  if (months.isEmpty) {
    return 0;
  }

  booksPerMonth =
      months.map((month) {
        return list.books
            .where(
              (book) =>
                  book.readDate['endDate'] != null &&
                  book.readDate['endDate']!.month == month.month &&
                  book.readDate['endDate']!.year == month.year,
            )
            .length;
      }).toList();

  if (booksPerMonth.isEmpty) return 0;
  return booksPerMonth.reduce((a, b) => a + b) / booksPerMonth.length;
}
