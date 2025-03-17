import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Define the state
class SearchState {
  final List<dynamic> suggestions;
  final bool isLoading;
  final String query;

  SearchState({
    this.suggestions = const [],
    this.isLoading = false,
    this.query = '',
  });

  SearchState copyWith({
    List<dynamic>? suggestions,
    bool? isLoading,
    String? query,
  }) {
    return SearchState(
      suggestions: suggestions ?? this.suggestions,
      isLoading: isLoading ?? this.isLoading,
      query: query ?? this.query,
    );
  }
}

// Define the notifier
class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier() : super(SearchState());
  Timer? _debounceTimer;
  String? _latestQuery;

  Future<void> searchBooks(String query) async {
    _latestQuery = query;

    if (query == state.query && state.suggestions.isNotEmpty) {
      return; // Avoid unnecessary API calls
    }

    if (query.isEmpty) {
      state = SearchState();
      return;
    }

    state = state.copyWith(isLoading: true, query: query);

    try {
      final response = await http.get(
        Uri.parse(
          'https://www.googleapis.com/books/v1/volumes?q=${Uri.encodeQueryComponent(query)}',
        ),
      );

      if (_latestQuery == query) {
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);

          state = state.copyWith(
            suggestions: data['items'].toList(),
            isLoading: false,
          );
        } else {
          throw Exception('Failed to load books: ${response.statusCode}');
        }
      }
    } catch (e) {
      if (_latestQuery == query) {
        state = state.copyWith(suggestions: [], isLoading: false);
      }
    }
  }

  void debounceSearch(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      searchBooks(query);
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

// Define the provider
final searchProvider = StateNotifierProvider<SearchNotifier, SearchState>((
  ref,
) {
  return SearchNotifier();
});
