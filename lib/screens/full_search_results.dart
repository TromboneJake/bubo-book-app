import 'package:book_app/screens/book_info.dart';
import 'package:book_app/widgets/searchbar.dart';
import 'package:flutter/material.dart';

class FullSearchResults extends StatelessWidget {
  const FullSearchResults({
    super.key,
    required this.query,
    required this.suggestions,
  });
  final String query;
  final List<dynamic> suggestions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bubo', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Searchbar(),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 16.0,
            ),
            child: Text(
              'Search results for \'$query\'',
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              // shqrinkWrap: true,
              itemCount: suggestions.length,
              itemBuilder: (context, index) {
                final searchResult = suggestions[index];
                return Column(
                  children: [
                    ListTile(
                      visualDensity: VisualDensity(vertical: 4),
                      leading: SizedBox(
                        height: 78,
                        width: 52,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(4),
                            bottomRight: Radius.circular(4),
                          ),
                          child: Image.network(
                            searchResult['cover_i'] != null
                                ? 'http://covers.openlibrary.org/b/id/${searchResult['cover_i']}-M.jpg'
                                : 'https://placehold.co/52x78/png?text=${searchResult['title']}\n${searchResult['author_name']}',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      title: Text(searchResult['title'] ?? 'No title'),
                      subtitle: Text(
                        searchResult['author_name']?.join(', ') ??
                            'Unknown author',
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (ctx) =>
                                    BookInfoScreen(searchResult: searchResult),
                          ),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Divider(),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
