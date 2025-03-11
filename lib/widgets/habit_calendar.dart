import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class HabitCalender extends StatefulWidget {
  const HabitCalender({
    super.key,
    required this.onDateToggled,
    required this.habitData,
  });

  final void Function(DateTime, bool) onDateToggled;
  final Map<DateTime, bool> habitData;

  @override
  State<HabitCalender> createState() {
    return _HabitCalendarState();
  }
}

class _HabitCalendarState extends State<HabitCalender> {
  final now = DateTime.now();
  DateTime? _lastSelectedDate;

  void _handleSelectionChanged(DateRangePickerSelectionChangedArgs args) {
    DateTime? dateToToggle;

    if (args.value is DateTime) {
      // Date selected
      dateToToggle = DateTime(
        args.value.year,
        args.value.month,
        args.value.day,
      );
      _lastSelectedDate = dateToToggle;
    } else if (args.value == null && _lastSelectedDate != null) {
      // Date deselected, use last value
      dateToToggle = DateTime(
        _lastSelectedDate!.year,
        _lastSelectedDate!.month,
        _lastSelectedDate!.day,
      );
    }

    if (dateToToggle != null) {
      // Update map and parent
      final currentValue = widget.habitData[dateToToggle] ?? false;
      widget.habitData[dateToToggle] = !currentValue;
      widget.onDateToggled(dateToToggle, !currentValue);

      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8),
            child: SfDateRangePicker(
              selectionColor: Colors.transparent,
              toggleDaySelection: true,
              allowViewNavigation: false,
              showNavigationArrow: true,
              backgroundColor:
                  Theme.of(context).colorScheme.surfaceContainerLow,
              selectionMode: DateRangePickerSelectionMode.single,
              initialSelectedDate: now,
              minDate: DateTime(now.year - 1, now.month, now.day),
              maxDate: now,
              view: DateRangePickerView.month,
              headerHeight: 50,
              headerStyle: DateRangePickerHeaderStyle(
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerLow,
                textStyle: TextStyle(fontSize: 20),
              ),
              onSelectionChanged: _handleSelectionChanged,
              cellBuilder: (
                BuildContext context,
                DateRangePickerCellDetails cellDetails,
              ) {
                final isCompleted = widget.habitData[cellDetails.date] ?? false;
                final isFutureDate = cellDetails.date.isAfter(now);
                return Stack(
                  children: [
                    Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 0,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border:
                              cellDetails.date ==
                                      DateTime(
                                        DateTime.now().year,
                                        DateTime.now().month,
                                        DateTime.now().day,
                                      )
                                  ? Border.all(
                                    color:
                                        Theme.of(
                                          context,
                                        ).colorScheme.onSecondaryContainer,
                                    width: 1,
                                  )
                                  : null,
                        ),
                        child: Text(
                          cellDetails.date.day.toString(),
                          style: TextStyle(
                            color:
                                isFutureDate
                                    ? Theme.of(
                                      context,
                                    ).colorScheme.onSurface.withAlpha(100)
                                    : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),

                    if (isCompleted)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Icon(
                          Icons.circle,
                          size: 8,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          SizedBox(height: 40),
          Text(
            'Tap dates to toggle completion',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
        ],
      ),
    );
  }
}
