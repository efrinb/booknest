import 'package:dio/dio.dart';
import '../../core/api/api_client.dart';
import '../../core/constants/app_constants.dart';
import '../models/user.dart';

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiClient.dio.post(
        AppConstants.login,
        data: {'email': email, 'password': password},
      );
      return response.data['data'];
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Login failed';
    }
  }

  Future<User> getMe() async {
    try {
      final response = await _apiClient.dio.get(AppConstants.me);
      return User.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to fetch user';
    }
  }

  Future<void> logout() async {
    try {
      await _apiClient.dio.post(AppConstants.logout);
    } catch (_) {}
  }
}
