class Book {
  final int id;
  final String title;
  final String? author;
  final String? isbn;
  final String? genre;
  final String? coverUrl;
  final int? totalCopies;
  final int? availableCopies;
  final List<BookCopy>? copies;

  Book({
    required this.id,
    required this.title,
    this.author,
    this.isbn,
    this.genre,
    this.coverUrl,
    this.totalCopies,
    this.availableCopies,
    this.copies,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      isbn: json['isbn'],
      genre: json['genre'],
      coverUrl: json['cover_url'],
      totalCopies: json['total_copies'],
      availableCopies: json['available_copies'],
      copies: json['copies'] != null
          ? (json['copies'] as List).map((i) => BookCopy.fromJson(i)).toList()
          : null,
    );
  }
}

class BookCopy {
  final int id;
  final int bookId;
  final String barcode;
  final String status;
  final Book? book;
  final Map<String, dynamic>? activeTransaction;

  BookCopy({
    required this.id,
    required this.bookId,
    required this.barcode,
    required this.status,
    this.book,
    this.activeTransaction,
  });

  factory BookCopy.fromJson(Map<String, dynamic> json) {
    return BookCopy(
      id: json['id'],
      bookId: json['book_id'],
      barcode: json['barcode'],
      status: json['status'],
      book: json['book'] != null ? Book.fromJson(json['book']) : null,
      activeTransaction: json['active_transaction'],
    );
  }
}
