import 'package:dio/dio.dart';
import '../models/login_response.dart';

class AuthService {
  // TODO: ganti sesuai Postman (BASE_URL dan api-key)
  static const String baseUrl = 'ISI_BASE_URL_DI_SINI';
  static const String apiKey = 'ISI_API_KEY_DI_SINI';
  // TODO: ganti 'email' jadi 'username' kalau body Postman pakai username
  static const String loginField = 'email';

  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Accept': 'application/json', 'api-key': apiKey},
  ));

  Future<LoginResponse> login(String identity, String password) async {
    try {
      final res = await _dio.post('/api/login',
          data: {loginField: identity, 'password': password});
      return LoginResponse.fromJson(Map<String, dynamic>.from(res.data));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Tidak ada koneksi internet');
      }
      final msg = e.response?.data is Map
          ? (e.response!.data['message'] ?? 'Login gagal')
          : 'Login gagal';
      throw Exception(msg.toString());
    }
  }
}