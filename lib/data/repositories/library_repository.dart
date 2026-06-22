import 'package:dio/dio.dart';
import '../../core/api/api_client.dart';
import '../../core/constants/app_constants.dart';
import '../models/book.dart';
import '../models/user.dart';

class LibraryRepository {
  final ApiClient _apiClient;

  LibraryRepository(this._apiClient);

  Future<BookCopy> lookupBook(String barcode) async {
    try {
      final response = await _apiClient.dio.get(
        AppConstants.bookLookup,
        queryParameters: {'barcode': barcode},
      );
      return BookCopy.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Book not found';
    }
  }

  Future<Map<String, dynamic>> lookupExternalBook(String barcode) async {
    try {
      final response = await _apiClient.dio.get(
        AppConstants.bookLookupExternal,
        queryParameters: {'barcode': barcode},
      );
      return response.data['data'];
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Data not found';
    }
  }

  Future<User> lookupMember(String barcode) async {
    try {
      final response = await _apiClient.dio.get(
        AppConstants.userLookup,
        queryParameters: {'barcode': barcode},
      );
      return User.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Member not found';
    }
  }

  Future<Map<String, dynamic>> issueBook(String bookBarcode, String userBarcode) async {
    try {
      final response = await _apiClient.dio.post(
        AppConstants.issueBook,
        data: {
          'book_barcode': bookBarcode,
          'user_barcode': userBarcode,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to issue book';
    }
  }

  Future<Map<String, dynamic>> returnBook(String bookBarcode) async {
    try {
      final response = await _apiClient.dio.post(
        AppConstants.returnBook,
        data: {
          'book_barcode': bookBarcode,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to return book';
    }
  }

  Future<Map<String, dynamic>> storeBook(Map<String, dynamic> bookData) async {
    try {
      final response = await _apiClient.dio.post(
        AppConstants.books,
        data: bookData,
      );
      return response.data;
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to add book';
    }
  }

  Future<void> sendPendingBook(Map<String, dynamic> bookData) async {
    try {
      await _apiClient.dio.post(
        '/books/pending', // Hardcoded for now or add to AppConstants
        data: bookData,
      );
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to send pending data';
    }
  }

  Future<List<Book>> getBooks({String? search}) async {
    try {
      final response = await _apiClient.dio.get(
        AppConstants.books,
        queryParameters: {'search': search},
      );
      final List data = response.data['data']['data'];
      return data.map((json) => Book.fromJson(json)).toList();
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to fetch books';
    }
  }

  Future<List<Map<String, dynamic>>> getFines() async {
    try {
      final response = await _apiClient.dio.get(AppConstants.fines);
      final List data = response.data['data']['data'];
      return List<Map<String, dynamic>>.from(data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to fetch fines';
    }
  }
}
