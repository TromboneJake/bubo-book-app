import 'package:flutter/material.dart';

class HabitTrackerWidget extends StatefulWidget {
  final ScrollController _gridViewController = ScrollController();

  final Map<DateTime, bool> habitData;
  final Function(DateTime, bool) onDateToggled;
  final Function() onGridTapped;
  final int daysToShow;
  final Color emptyColor;
  final Color filledColor;

  HabitTrackerWidget({
    super.key,
    required this.habitData,
    required this.onDateToggled,
    required this.onGridTapped,
    this.daysToShow = 364,
    this.emptyColor = const Color(0x77d5bdf5),
    this.filledColor = const Color(0xFF663399),
  });

  @override
  State<HabitTrackerWidget> createState() {
    return _HabitTrackerWidgetState();
  }
}

class _HabitTrackerWidgetState extends State<HabitTrackerWidget> {
  late DateTime _today;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget._gridViewController.jumpTo(
        widget._gridViewController.position.maxScrollExtent,
      );
    });
    _today = DateTime.now();
  }

  bool _isDateRead(DateTime date) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    return widget.habitData[normalizedDate] ?? false;
  }

  bool _isToday(DateTime date) {
    return date.year == _today.year &&
        date.month == _today.month &&
        date.day == _today.day;
  }

  void _toggleToday() {
    final normalizedToday = DateTime(_today.year, _today.month, _today.day);
    final currentValue = widget.habitData[normalizedToday] ?? false;
    widget.onDateToggled(normalizedToday, !currentValue);
  }

  int _getConsecutiveEntries(Map<DateTime, bool> habitData) {
    if (habitData.isEmpty) return 0;

    final sortedDates =
        habitData.keys.toList()
          ..sort((a, b) => b.compareTo(a)); // Puts latest date first

    int count = 0;

    for (final date in sortedDates) {
      if (habitData[date] == true) {
        count++;
      } else {
        final previousDate = date.subtract(Duration(days: 1));
        if (previousDate.isAfter(DateTime.now().subtract(Duration(days: 2))) &&
            habitData[previousDate] == true) {
          continue;
        } else {
          break;
        }
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onGridTapped,
      child: Card(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    Icons.auto_stories,
                    color: Theme.of(context).colorScheme.onSurface,
                    size: 30,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Keep up your reading habit!",
                      style: TextStyle(
                        fontSize: 18,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.check,
                      color:
                          _isDateRead(_today)
                              ? Theme.of(
                                context,
                              ).colorScheme.onSecondaryContainer
                              : Theme.of(context).colorScheme.onPrimary,
                    ),
                    onPressed: _toggleToday,
                    style: IconButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      backgroundColor:
                          _isDateRead(_today)
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(
                                context,
                              ).colorScheme.secondaryContainer,
                      padding: const EdgeInsets.all(8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildReadingGrid(),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4.0,
                    horizontal: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.local_fire_department_outlined,
                        size: 18,
                        color:
                            Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                      SizedBox(width: 4),
                      Text(
                        '${_getConsecutiveEntries(widget.habitData)}',
                        style: TextStyle(
                          color:
                              Theme.of(
                                context,
                              ).colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadingGrid() {
    final DateTime today = _today;

    // Calculate the start date: go back `daysToShow - 1` days from today
    final DateTime rawStart = today.subtract(
      Duration(days: widget.daysToShow - 1),
    );
    // Align to the previous Sunday
    final int daysUntilMonday = (rawStart.weekday - 1) % 7;
    final DateTime startDate = rawStart.subtract(
      Duration(days: daysUntilMonday),
    );

    // End of the week containing today (Saturday)
    final int daysToSunday = (7 - (today.weekday % 7)) % 7;
    final DateTime thisWeekEnd = today.add(Duration(days: daysToSunday));

    // Calculate the number of days from startDate to thisWeekEnd (inclusive)
    final int daysInRange = thisWeekEnd.difference(startDate).inDays + 1;
    // Number of weeks needed to cover at least daysToShow, but ensure current week is fully included
    final int weeksToShow = (daysInRange / 7).ceil();

    // Generate days starting from startDate
    final days = List.generate(
      7 * weeksToShow,
      (index) => startDate.add(Duration(days: index)),
    );

    return SizedBox(
      height: 110,
      child: GridView.count(
        controller: widget._gridViewController,
        scrollDirection: Axis.horizontal,
        crossAxisCount: 7, // 7 rows (Sunday to Saturday)
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        mainAxisSpacing: 3,
        crossAxisSpacing: 3,
        children:
            days.map((date) {
              // Only show days up to thisWeekEnd; beyond that is next week
              final bool isNextWeek = date.isAfter(thisWeekEnd);
              final bool isFutureInThisWeek =
                  date.isAfter(today) && !isNextWeek;
              // Out of range: before startDate or after thisWeekEnd
              final bool isOutOfRange = date.isBefore(startDate) || isNextWeek;
              final isRead = !isOutOfRange && _isDateRead(date);
              final isToday = _isToday(date);

              return Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color:
                      isFutureInThisWeek
                          ? widget.emptyColor.withAlpha(75)
                          // Future days in current week
                          : isRead
                          ? widget.filledColor
                          : widget.emptyColor.withAlpha(200),
                  borderRadius: BorderRadius.circular(4),
                  border:
                      isToday && !isOutOfRange
                          ? Border.all(
                            color: Theme.of(context).colorScheme.onSurface,
                            width: 1.5,
                          )
                          : null,
                ),
              );
            }).toList(),
      ),
    );
  }

  // Widget _buildReadingGrid() {
  //   final days = List.generate(
  //     widget.daysToShow,
  //     (index) => _today.subtract(Duration(days: widget.daysToShow - 1 - index)),
  //   );

  //   return SizedBox(
  //     height: 110, // Set a fixed height
  //     child: GridView.count(
  //       controller: widget._gridViewController,
  //       scrollDirection: Axis.horizontal,
  //       crossAxisCount: 7,
  //       shrinkWrap: true,
  //       padding: EdgeInsets.symmetric(horizontal: 4),
  //       mainAxisSpacing: 3,
  //       crossAxisSpacing: 3,
  //       children:
  //           days.map((date) {
  //             final isRead = _isDateRead(date);
  //             final isToday = _isToday(date);

  //             return Container(
  //               width: 20,
  //               height: 20,
  //               decoration: BoxDecoration(
  //                 color: isRead ? widget.filledColor : widget.emptyColor,
  //                 borderRadius: BorderRadius.circular(4),
  //                 border:
  //                     isToday
  //                         ? Border.all(
  //                           color: Theme.of(context).colorScheme.onSurface,
  //                           width: 1.5,
  //                         )
  //                         : null,
  //               ),
  //             );
  //           }).toList(),
  //     ),
  //   );
  // }
}
