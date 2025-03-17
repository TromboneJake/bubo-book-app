import 'package:flutter/material.dart';

class EditGoalBottomSheet extends StatefulWidget {
  const EditGoalBottomSheet({
    super.key,
    required this.currentGoal,
    required this.updateGoal,
  });
  final int currentGoal;
  final void Function(int newGoal) updateGoal;

  @override
  State<EditGoalBottomSheet> createState() => _EditGoalBottomSheetState();
}

class _EditGoalBottomSheetState extends State<EditGoalBottomSheet> {
  final _goalController = TextEditingController();
  String? newGoal;

  void _submitGoal() {
    if (_goalController.text.trim().isEmpty) {
      showAdaptiveDialog(
        context: context,
        builder:
            (ctx) => AlertDialog.adaptive(
              title: Text(
                'Invalid input',
                style: TextStyle(color: Theme.of(ctx).primaryColorLight),
              ),
              content: Text(
                'Please enter a number',
                style: TextStyle(color: Theme.of(ctx).primaryColorLight),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                  },
                  child: const Text('Okay'),
                ),
              ],
            ),
      );
      return;
    }
    widget.updateGoal(int.parse(_goalController.text));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Edit Your 2025 Reading Goal',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.0),
            Text(
              'How many books do you want to read in 2025?',
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 16.0),
            TextField(
              autofocus: true,
              keyboardType: TextInputType.number,
              controller: _goalController,
              decoration: InputDecoration(
                label: Text('Reading Goal'),
                border: OutlineInputBorder(),
              ),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            SizedBox(height: 16.0),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submitGoal,
                child: Text('Update Reading Goal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
