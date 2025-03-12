import 'package:book_app/providers/auth_provider.dart';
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
  late Future<String> _usernameFuture;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _usernameFuture = ref.read(userProvider);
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
    final user = ref.watch(authProvider).value;
    final habitData = ref.watch(habitProvider);
    final bookListsAsync = ref.watch(bookListsProvider); // Use cache by default

    // This should never trigger
    if (user == null) {
      return Scaffold(
        body: Center(child: Text('Please log in to view your lists')),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FutureBuilder<String>(
                future: _usernameFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Text(
                      'Welcome back, Loading...',
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return Text(
                      'Welcome back, Error!',
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    );
                  }
                  final username = snapshot.data ?? ''; //fallback to nothing
                  return Text(
                    'Welcome back, $username',
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  );
                },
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
                padding: const EdgeInsets.all(15.0),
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
                                      .read(bookRepositoryProvider)
                                      .syncBookLists();
                                  final _ = ref.refresh(bookListsProvider);
                                  await Future.delayed(
                                    const Duration(seconds: 1),
                                  );
                                  setState(() {
                                    _isSyncing = false;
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
              bookListsAsync.when(
                data:
                    (lists) =>
                        lists.isEmpty
                            ? const Text('No lists found')
                            : Column(
                              children:
                                  lists
                                      .map((list) => BookListWidget(list: list))
                                      .toList(),
                            ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Text('Error: $error'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
