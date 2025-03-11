import 'package:book_app/models/book.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReadDatesBottomSheet extends StatefulWidget {
  final Book book;
  final Function(DateTime?, DateTime?) onSubmit;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;

  const ReadDatesBottomSheet({
    super.key,
    required this.book,
    required this.onSubmit,
    this.initialStartDate,
    this.initialEndDate,
  });

  @override
  State<ReadDatesBottomSheet> createState() {
    return _ReadDateBottomSheetState();
  }
}

class _ReadDateBottomSheetState extends State<ReadDatesBottomSheet> {
  DateTime? _startDate;
  DateTime? _endDate;
  final DateFormat _dateFormat = DateFormat.yMMMd('en_US');

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialStartDate;
    _endDate = widget.initialEndDate;
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate ?? now : _endDate ?? now,
      firstDate: DateTime(now.year - 1, now.month, now.day),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _setToday(bool isStartDate) {
    setState(() {
      if (isStartDate) {
        _startDate = DateTime.now();
      } else {
        _endDate = DateTime.now();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reading Dates for ${widget.book.title}',
            style: Theme.of(context).textTheme.titleLarge!.copyWith(
              color: Theme.of(context).colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Start Date',
                      style: Theme.of(context).textTheme.labelLarge!.copyWith(
                        color:
                            Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _startDate != null
                          ? _dateFormat.format(_startDate!)
                          : 'Not Set',
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color:
                            Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _selectDate(context, true),
                icon: Icon(Icons.calendar_month_outlined),
                label: const Text('Pick Date'),
              ),
              TextButton(
                onPressed: () => _setToday(true),
                child: const Text('Set to Today'),
              ),
            ],
          ),
          const Divider(height: 32),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'End Date',
                      style: Theme.of(context).textTheme.labelLarge!.copyWith(
                        color:
                            Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _endDate != null
                          ? _dateFormat.format(_endDate!)
                          : 'Not Set',
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color:
                            Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _selectDate(context, false),
                icon: Icon(Icons.calendar_month_outlined),
                label: const Text('Pick Date'),
                style: ElevatedButton.styleFrom(),
              ),
              TextButton(
                onPressed: () => _setToday(false),
                child: const Text('Set to Today'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                widget.onSubmit(_startDate, _endDate);
                Navigator.pop(context);
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Save Reading Dates'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
