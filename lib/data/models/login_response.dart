class LoginResponse {
  final String token;
  LoginResponse({required this.token});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? json['data'] as Map : {};
    final token = json['token'] ??
        json['access_token'] ??
        data['token'] ??
        data['access_token'];
    if (token == null) throw Exception('Token tidak ditemukan di response');
    return LoginResponse(token: token.toString());
  }
}