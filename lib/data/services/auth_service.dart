import 'package:dio/dio.dart';
import 'package:uts_mola/core/constants/api_constants.dart';
import 'package:uts_mola/core/network/api_exception.dart';
import 'package:uts_mola/core/network/dio_client.dart';
import 'package:uts_mola/data/models/auth_response_model.dart';
import 'package:uts_mola/data/models/profile_model.dart';

abstract interface class AuthService {
  Future<RegisterResponseModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  });

  Future<UserProfileModel> getProfile();
}

class AuthApiService implements AuthService {
  AuthApiService(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<RegisterResponseModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _dioClient.post(
      ApiConstants.register,
      data: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      options: Options(extra: {ApiConstants.skipAuthRedirectKey: true}),
    );

    final body = response.data;
    if (body is Map<String, dynamic>) {
      return RegisterResponseModel.fromJson(body);
    }

    throw const ApiException(
      type: ApiExceptionType.unknown,
      message: 'Format respons registrasi dari server tidak sesuai.',
    );
  }

  @override
  Future<UserProfileModel> getProfile() async {
    final response = await _dioClient.get(
      ApiConstants.profile,
      options: Options(extra: {ApiConstants.skipAuthRedirectKey: true}),
    );

    final body = response.data;
    if (body is Map<String, dynamic>) {
      return UserProfileModel.fromJson(body);
    }

    throw const ApiException(
      type: ApiExceptionType.unknown,
      message: 'Format data profil dari server tidak sesuai.',
    );
  }
}
