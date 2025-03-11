class Author {
  final String name;
  final String olid; // Open Library ID for the author

  Author({required this.name, required this.olid});

  factory Author.fromMap(Map<String, dynamic> data) {
    return Author(name: data['name'], olid: data['olid']);
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'olid': olid};
  }
}
