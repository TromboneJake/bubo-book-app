import 'package:book_app/models/booklist.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class BookPerMonthChart extends StatelessWidget {
  const BookPerMonthChart({super.key, required this.list});

  final BookList list;

  @override
  Widget build(BuildContext context) {
    Map<int, int> countsLastYear = {for (var i = 1; i <= 12; i++) i: 0};
    Map<int, int> countsThisYear = {for (var i = 1; i <= 12; i++) i: 0};

    for (var book in list.books) {
      if (book.readDate['endDate'] != null) {
        final date = book.readDate['endDate'] as DateTime;
        if (date.year == DateTime.now().year - 1) {
          countsLastYear[date.month] = (countsLastYear[date.month] ?? 0) + 1;
        } else if (date.year == DateTime.now().year) {
          countsThisYear[date.month] = (countsThisYear[date.month] ?? 0) + 1;
        }
      }
    }

    return SizedBox(
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY:
              (countsLastYear.values
                          .followedBy(countsThisYear.values)
                          .reduce((a, b) => a > b ? a : b) +
                      1)
                  .toDouble(),
          barGroups: List.generate(12, (index) {
            final month = index + 1;
            return BarChartGroupData(
              x: month,
              barRods: [
                BarChartRodData(
                  toY: countsLastYear[month]!.toDouble(),
                  color: Theme.of(context).colorScheme.tertiary.withAlpha(100),
                  width: 5,
                  borderRadius: BorderRadius.circular(2),
                ),
                BarChartRodData(
                  toY: countsThisYear[month]!.toDouble(),
                  color: Theme.of(context).colorScheme.tertiary,
                  width: 5,
                  borderRadius: BorderRadius.circular(2),
                ),
              ],
            );
          }),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 15,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                reservedSize: 40,
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const months = [
                    'Jan',
                    'Feb',
                    'Mar',
                    'Apr',
                    'May',
                    'Jun',
                    'Jul',
                    'Aug',
                    'Sep',
                    'Oct',
                    'Nov',
                    'Dec',
                  ];
                  return RotatedBox(
                    quarterTurns: 3, // Rotates 90 degrees
                    child: Text(
                      months[value.toInt() - 1],
                      style: TextStyle(
                        color:
                            Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                    ),
                  );
                },
              ),
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            drawHorizontalLine: true,
            drawVerticalLine: false,
          ),

          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}
