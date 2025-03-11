import 'package:book_app/screens/book_info.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';

class Searchbar extends StatefulWidget {
  const Searchbar({super.key});
  @override
  State<Searchbar> createState() => _SearchbarState();
}

class _SearchbarState extends State<Searchbar> {
  final TextEditingController _controller = TextEditingController();
  List<dynamic> _suggestions = [];
  bool _isLoading = false;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  late String? result;

  Future<void> _searchBooks(String query) async {
    if (query.isEmpty) {
      setState(() {
        _suggestions = [];
      });
      _removeOverlay();
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse(
          'http://openlibrary.org/search.json?q=${Uri.encodeQueryComponent(query)}',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _suggestions = data['docs'].take(5).toList();
          _isLoading = false;
        });
        _showOverlay();
      }
    } catch (e) {
      print('Error fetching books: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showOverlay() {
    _removeOverlay();
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;

    return OverlayEntry(
      builder:
          (context) => GestureDetector(
            onTap: _removeOverlay,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              children: [
                Positioned(
                  width: size.width,
                  child: CompositedTransformFollower(
                    link: _layerLink,
                    showWhenUnlinked: false,
                    offset: Offset(0, size.height + 5.0),
                    child: Material(
                      elevation: 4.0,
                      child:
                          _isLoading
                              ? Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                              : ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount: _suggestions.length,
                                itemBuilder: (context, index) {
                                  final searchResult = _suggestions[index];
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
                                          'http://covers.openlibrary.org/b/id/${searchResult['cover_i']}-S.jpg',
                                          fit: BoxFit.cover,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return Image.network(
                                              'https://placehold.co/40x60/png?text=${searchResult['title']}\n${searchResult['author_name']}',
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      searchResult['title'] ?? 'No title',
                                    ),
                                    subtitle: Text(
                                      searchResult['author_name']?.join(', ') ??
                                          'Unknown author',
                                    ),
                                    onTap: () {
                                      _controller.text = '';
                                      setState(() {
                                        _suggestions = [];
                                      });
                                      _removeOverlay();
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
                              ),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _removeOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: SizedBox(
        width: MediaQuery.of(context).size.width - 115,
        child: TextField(
          onTapOutside: (event) {
            print('Tap outside');
            FocusManager.instance.primaryFocus?.unfocus();
          },
          controller: _controller,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          decoration: InputDecoration(
            hintText: 'Search books...',
            suffixIcon: GestureDetector(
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
                  setState(() {
                    result = res;
                  });
                  await _searchWithBarcode(context, res);
                }
              },
              child: Icon(
                Symbols.barcode_scanner,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            fillColor: Theme.of(context).colorScheme.surfaceContainer,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.symmetric(
              vertical: 10.0,
              horizontal: 15.0,
            ),
          ),
          onChanged: (value) {
            Future.delayed(Duration(milliseconds: 300), () {
              _searchBooks(value);
            });
          },
        ),
      ),
    );
  }

  Future<void> _searchWithBarcode(BuildContext context, String barcode) async {
    try {
      // Use the barcode (ISBN) to search OpenLibrary
      final response = await http.get(
        Uri.parse(
          'http://openlibrary.org/search.json?q=${Uri.encodeQueryComponent(barcode)}',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['docs'] != null && (data['docs'] as List).isNotEmpty) {
          // Take the first result from the search
          final searchResult = data['docs'][0];
          if (mounted) {
            // Ensure widget is still mounted before navigating
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => BookInfoScreen(searchResult: searchResult),
              ),
            );
          }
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
}
