import '../services/api_service.dart';
import '../../data/model/login_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepository {
  final ApiService _api = ApiService();

  Future<LoginResponse> login({
    required String email,
    required String password,
    required String role,
  }) async {
    final res = await _api.post('/user/login',body:  {
      'email': email,
      'password': password,
      'role': role,
    });
    final login = LoginResponse.fromJson(res.data);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', login.token);
    await prefs.setString('userId', login.userId);
    await prefs.setString('role', login.role);
    return login;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('userId');
    await prefs.remove('role');
  }
}
