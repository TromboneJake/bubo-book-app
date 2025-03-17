import 'package:book_app/providers/book_list_provider.dart';
import 'package:book_app/providers/user_provider.dart';
import 'package:book_app/widgets/book_list.dart';
import 'package:book_app/providers/habit_provider.dart';
import 'package:flutter/material.dart';
import 'package:book_app/widgets/habit_tracker.dart';
import 'package:book_app/widgets/habit_calendar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() {
    return _DashboardScreenState();
  }
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  // late Future<String> _usernameFuture;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
  }

  void _onDateToggled(DateTime date, bool value) {
    ref.read(habitProvider.notifier).toggleDate(date, value);
  }

  void _openCalendarModal() {
    showModalBottomSheet(
      context: context,
      builder:
          (ctx) => Consumer(
            builder: (context, ref, child) {
              final habitData = ref.watch(habitProvider);
              return HabitCalender(
                onDateToggled: _onDateToggled,
                habitData: habitData,
              );
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProvider);
    final habitData = ref.watch(habitProvider);
    final bookLists = ref.watch(bookListsProvider); // Use cache by default

    if (userState.isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    if (userState.error != null) {
      return Scaffold(
        body: Center(child: Text('Error loading profile. Try again later.')),
      );
    }

    final username = userState.username ?? 'User';

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back, $username',
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 20),
              HabitTrackerWidget(
                habitData: habitData,
                onDateToggled: _onDateToggled,
                onGridTapped: _openCalendarModal,
                emptyColor: Theme.of(context).colorScheme.secondaryContainer,
                filledColor: Theme.of(context).colorScheme.primary,
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: const Divider(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Reading Lists',
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    height: 36,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child:
                          _isSyncing
                              ? Padding(
                                padding: const EdgeInsets.only(right: 17.0),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  key: ValueKey<int>(1),
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.0,
                                  ),
                                ),
                              )
                              : TextButton.icon(
                                key: ValueKey<int>(0),
                                onPressed: () async {
                                  setState(() {
                                    _isSyncing = true;
                                  });
                                  await ref
                                      .read(bookListsProvider.notifier)
                                      .syncBookLists();
                                  final _ = ref.refresh(bookListsProvider);
                                  await Future.delayed(
                                    const Duration(seconds: 1),
                                  );
                                  setState(() {
                                    _isSyncing = false;
                                    ScaffoldMessenger.of(
                                      context,
                                    ).clearSnackBars();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        duration: Duration(seconds: 2),
                                        behavior: SnackBarBehavior.floating,
                                        content: const Text('Lists synced'),
                                      ),
                                    );
                                  });
                                },
                                label: const Text('Sync lists'),
                                icon: const Icon(Icons.sync_rounded),
                                style: ButtonStyle(
                                  iconAlignment: IconAlignment.end,
                                ),
                              ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              bookLists.isEmpty
                  ? const Text('No lists found')
                  : Column(
                    children:
                        bookLists
                            .map((list) => BookListWidget(list: list))
                            .toList(),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
