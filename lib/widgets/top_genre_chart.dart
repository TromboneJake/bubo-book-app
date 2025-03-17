import 'package:book_app/models/booklist.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class TopGenreChart extends StatefulWidget {
  const TopGenreChart({super.key, required this.list});

  final BookList list;

  @override
  State<TopGenreChart> createState() => _TopGenreChartState();
}

class _TopGenreChartState extends State<TopGenreChart> {
  int touchedIndex = 0;

  @override
  Widget build(BuildContext context) {
    Map<String, int> sortedEntries = _getTopGenres(widget.list);
    return SizedBox(
      height: 140,
      width: 140,
      child: AspectRatio(
        aspectRatio: 1.3,
        child: AspectRatio(
          aspectRatio: 1,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      touchedIndex = -1;
                      return;
                    }
                    touchedIndex =
                        pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              sections: sections(sortedEntries, touchedIndex, widget.list),
              sectionsSpace: 0,
              centerSpaceRadius: 0,
              borderData: FlBorderData(show: false),
            ),
          ),
        ),
      ),
    );
  }
}

List<PieChartSectionData> sections(
  Map<String, int> sortedEntries,
  int touchedIndex,
  BookList list,
) {
  return List.generate(sortedEntries.length, (i) {
    final entry = sortedEntries.entries.elementAt(i);
    final value = entry.value.toDouble();
    final isTouched = i == touchedIndex;
    final title =
        isTouched
            ? '${entry.key} (${entry.value})'
            : '${(entry.value / list.books.length * 100).toInt()}%';
    final double radius = isTouched ? 90 : 80;
    return PieChartSectionData(
      value: value,
      title: title.toString(),
      radius: radius,
      color: Colors.primaries[i % Colors.primaries.length],
    );
  });
}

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
  return Map.fromEntries(sortedEntries);
}
