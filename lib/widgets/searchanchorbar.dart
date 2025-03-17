import 'dart:convert';

import 'package:book_app/providers/search_provider.dart';
import 'package:book_app/screens/book_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:http/http.dart' as http;

class SearchAnchorBar extends ConsumerStatefulWidget {
  const SearchAnchorBar({super.key});

  @override
  _SearchAnchorBarState createState() => _SearchAnchorBarState();
}

class _SearchAnchorBarState extends ConsumerState<SearchAnchorBar> {
  late final SearchController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = SearchController();
    _searchController.addListener(_onSearchTextChanged);
  }

  void _onSearchTextChanged() {
    final query = _searchController.text;
    print('Text changed to: $query');
    ref.read(searchProvider.notifier).debounceSearch(query);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchTextChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchWithBarcode(BuildContext context, String barcode) async {
    // TODO: update to google books api
    try {
      final response = await http.get(
        Uri.parse(
          'https://www.googleapis.com/books/v1/volumes?q=isbn:${Uri.encodeQueryComponent(barcode)}',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['items'] != null && (data['items'] as List).isNotEmpty) {
          final searchResult = data['items'][0]['volumeInfo'];
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookInfoScreen(searchResult: searchResult),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No book found for this barcode')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search failed: ${response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error searching book: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeFocus(
      child: SearchAnchor(
        viewHintText: 'Search books, authors, etc...',
        searchController: _searchController,
        viewConstraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height * 0.5,
          maxHeight: MediaQuery.of(context).size.height * 0.5,
          minWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        builder:
            (context, controller) => SearchBar(
              controller: controller,
              hintText: 'Search books...',
              textInputAction: TextInputAction.search,
              // elevation: WidgetStateProperty.all(4.0),
              textStyle: WidgetStateProperty.all(
                TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              backgroundColor: WidgetStateProperty.all(
                Theme.of(context).colorScheme.surfaceContainer,
              ),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              trailing: [
                GestureDetector(
                  onTap: () async {
                    String? res = await SimpleBarcodeScanner.scanBarcode(
                      context,
                      barcodeAppBar: const BarcodeAppBar(
                        appBarTitle: 'Scan a book',
                        centerTitle: false,
                        enableBackButton: true,
                        backButtonIcon: Icon(Icons.arrow_back),
                      ),
                      isShowFlashIcon: true,
                      delayMillis: 2000,
                      cameraFace: CameraFace.back,
                    );
                    if (res != null && res.isNotEmpty && res != '-1') {
                      await _searchWithBarcode(context, res);
                    }
                  },
                  child: Icon(
                    Symbols.barcode_scanner,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              onTap: () {
                controller.openView();
              },
            ),
        viewBuilder:
            (suggestions) => Container(
              padding: EdgeInsets.zero,
              child: Consumer(
                builder: (_, ref, __) {
                  final searchState = ref.watch(searchProvider);

                  if (searchState.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (searchState.suggestions.isEmpty &&
                      _searchController.text.isNotEmpty &&
                      !searchState.isLoading) {
                    return ListTile(
                      title: Text('No results for "${_searchController.text}"'),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount:
                        searchState.suggestions.length > 50
                            ? 50
                            : searchState.suggestions.length,
                    itemBuilder: (_, index) {
                      final searchResult =
                          searchState.suggestions[index]['volumeInfo'];
                      return ListTile(
                        leading: SizedBox(
                          height: 60,
                          width: 40,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(4),
                              bottomRight: Radius.circular(4),
                            ),
                            child: Image.network(
                              searchResult['imageLinks']['thumbnail'] ??
                                  'https://placehold.co/40x60/png?text=${searchResult['title']}\n${searchResult['author_name']}',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        title: Text(searchResult['title'] ?? 'No title'),
                        subtitle: Text(
                          searchResult['authors']?.join(', ') ??
                              'Unknown author',
                        ),
                        onTap: () {
                          _searchController.closeView(_searchController.text);
                          ref
                              .read(searchProvider.notifier)
                              .searchBooks(''); // Reset state
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (ctx) => BookInfoScreen(
                                    searchResult: searchResult,
                                  ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
        suggestionsBuilder: (_, controller) => [], // Empty list as per snippet
      ),
    );
  }
}
