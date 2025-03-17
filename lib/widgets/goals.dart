import 'package:book_app/models/booklist.dart';
import 'package:book_app/providers/book_list_provider.dart';
import 'package:book_app/providers/user_provider.dart';
import 'package:book_app/widgets/edit_goal_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:week_number/iso.dart';

class GoalsCard extends ConsumerStatefulWidget {
  const GoalsCard({super.key});

  @override
  ConsumerState<GoalsCard> createState() => _GoalsState();
}

class _GoalsState extends ConsumerState<GoalsCard> {
  int finishedBookCount = 0;
  int readingGoal = 52; // Default to 52, 1 book a week
  int weekOfYear = DateTime.now().weekNumber;

  @override
  void initState() {
    super.initState();
  }

  String goalTrack(int readingGoal, int booksReadSoFar) {
    int expectedProgress = ((weekOfYear / 52) * readingGoal).toInt();
    int different = (expectedProgress - booksReadSoFar).abs();

    if (booksReadSoFar > expectedProgress) {
      return 'Excellent! You\'re ahead by $different ${different > 1 ? 'books' : 'book'}!';
    } else if (booksReadSoFar < expectedProgress - 1) {
      // Subtract 1 from expectedProgress to account for current week not over
      return '$different ${different > 1 ? 'books' : 'book'} until you\'re back on track! Keep going!';
    } else {
      return 'Great job! You\'re on track!';
    }
  }

  Future<void> updateGoal(int newGoal) async {
    await ref.read(userProvider.notifier).updateReadingGoal(newGoal);
    setState(() {
      readingGoal = newGoal;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProvider);
    final bookLists = ref.watch(bookListsProvider);
    BookList finishedList = bookLists.firstWhere(
      (list) => list.name == 'finished',
    );

    if (userState.isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    if (userState.error != null) {
      return Scaffold(
        body: Center(child: Text('Error loading goal. Try again later.')),
      );
    }

    final readingGoal = userState.readingGoal;
    final finishedBookCount =
        finishedList.books
            .where(
              (book) =>
                  book.readDate['endDate'] != null &&
                  book.readDate['endDate']!.year == DateTime.now().year,
            )
            .length;
    // Assign the value to the variable
    return Card.filled(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            SizedBox(height: 8),
            Text(
              'Your ${DateTime.now().year} Reading Goal',
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  readingGoal.toString(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  ' books',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: SizedBox(
                width: 300,
                child: LinearProgressIndicator(
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  value: (finishedBookCount / readingGoal!),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${((finishedBookCount / readingGoal) * 100).toInt()}% ',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  finishedBookCount > 1
                      ? '($finishedBookCount books)'
                      : '($finishedBookCount book)',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              goalTrack(readingGoal, finishedBookCount),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
                fontStyle: FontStyle.italic,
              ),
            ),
            SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  context: context,
                  builder:
                      (ctx) => EditGoalBottomSheet(
                        currentGoal: readingGoal,
                        updateGoal: updateGoal,
                      ),
                );
              },
              label: const Text('Edit Goal'),
              icon: Icon(Icons.edit),
              style: ButtonStyle(iconAlignment: IconAlignment.end),
            ),
          ],
        ),
      ),
    );
  }
}
