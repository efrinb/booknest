import 'package:flutter/material.dart';
import '../../data/models/book.dart';
import '../../data/models/user.dart';
import '../../data/repositories/library_repository.dart';

class LibraryProvider extends ChangeNotifier {
  final LibraryRepository _libraryRepository;

  LibraryProvider(this._libraryRepository);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  BookCopy? _scannedBook;
  BookCopy? get scannedBook => _scannedBook;

  User? _scannedMember;
  User? get scannedMember => _scannedMember;

  void clearScannedData() {
    _scannedBook = null;
    _scannedMember = null;
    notifyListeners();
  }

  Future<BookCopy> lookupBook(String barcode) async {
    _isLoading = true;
    notifyListeners();
    try {
      _scannedBook = await _libraryRepository.lookupBook(barcode);
      return _scannedBook!;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> lookupExternalBook(String barcode) async {
    _isLoading = true;
    notifyListeners();
    try {
      return await _libraryRepository.lookupExternalBook(barcode);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<User> lookupMember(String barcode) async {
    _isLoading = true;
    notifyListeners();
    try {
      _scannedMember = await _libraryRepository.lookupMember(barcode);
      return _scannedMember!;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> issueBook(String bookBarcode, String userBarcode) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _libraryRepository.issueBook(bookBarcode, userBarcode);
      return result['message'] ?? 'Book issued successfully';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> returnBook(String bookBarcode) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _libraryRepository.returnBook(bookBarcode);
      return result;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addBook(Map<String, dynamic> bookData) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _libraryRepository.storeBook(bookData);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendPendingBook(Map<String, dynamic> bookData) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _libraryRepository.sendPendingBook(bookData);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Book>> getBooks({String? search}) async {
    _isLoading = true;
    notifyListeners();
    try {
      return await _libraryRepository.getBooks(search: search);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> getFines() async {
    _isLoading = true;
    notifyListeners();
    try {
      return await _libraryRepository.getFines();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
