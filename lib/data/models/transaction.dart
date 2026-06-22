import 'book.dart';
import 'user.dart';

class Transaction {
  final int id;
  final int userId;
  final int bookCopyId;
  final DateTime issuedAt;
  final DateTime dueAt;
  final DateTime? returnedAt;
  final String status;
  final User? user;
  final BookCopy? bookCopy;

  Transaction({
    required this.id,
    required this.userId,
    required this.bookCopyId,
    required this.issuedAt,
    required this.dueAt,
    this.returnedAt,
    required this.status,
    this.user,
    this.bookCopy,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      userId: json['user_id'],
      bookCopyId: json['book_copy_id'],
      issuedAt: DateTime.parse(json['issued_at']),
      dueAt: DateTime.parse(json['due_at']),
      returnedAt: json['returned_at'] != null ? DateTime.parse(json['returned_at']) : null,
      status: json['status'],
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      bookCopy: json['book_copy'] != null ? BookCopy.fromJson(json['book_copy']) : null,
    );
  }
}
