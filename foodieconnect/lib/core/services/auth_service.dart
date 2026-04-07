import 'dart:developer' as logger;

import 'api_service.dart';
import '../constants/app_constants.dart';
import '../../data/models/user_model.dart';
import '../utils/token_storage.dart';

class AuthService {
  static final ApiService _apiService = ApiService();

  /// login，success then put access token to ApiService returrn User
  static Future<User> login(String email, String password) async {
    final body = {'email': email, 'password': password};
    final res = await _apiService.post(
      AppConstants.loginEndpoint,
      body: body,
      requireAuth: false, // not require auth for login
    );
    final dynamic payload = res['data'] ?? res;
    final token =
        (payload['token'] as String?) ?? (payload['accessToken'] as String?);
    final userMap = payload['user'] as Map<String, dynamic>?;

    if (token == null || userMap == null) {
      try {
        logger.log('AuthService.login payload keys: ${payload.keys.toList()}');
      } catch (_) {}
      throw Exception(
        'Login returned an error message indicating a missing token or user.',
      );
    }

    _apiService.setToken(token);
    // persist tokens
    await TokenStorage.saveTokens(
      accessToken: token,
      refreshToken: payload['refreshToken'] as String?,
    );

    // 持久化 user ID
    final user = User.fromJson(userMap);
    await TokenStorage.saveUserId(user.id);

    try {
      logger.log('AuthService.login: token and userId persisted and injected');
    } catch (_) {}
    return user;
  }

  /// register，return User
  static Future<User> register(
    String email,
    String password,
    String displayName,
  ) async {
    final payload = {
      'email': email,
      'password': password,
      'displayName': displayName,
    };
    final res = await _apiService.post(
      AppConstants.registerEndpoint,
      body: payload,
      requireAuth: false, // register no need auth
    );
    final dynamic regPayload = res['data'] ?? res;
    return User.fromJson(regPayload);
  }

  /// 刷新 token
  static Future<void> refresh(String refreshToken) async {
    //  refresh token 放入 ApiService 的 Authorization（based on bn）
    _apiService.setToken(refreshToken);
    final res = await _apiService.post(
      AppConstants.refreshEndpoint,
      requireAuth: false, // refresh token no need auth
    );
    final dynamic refPayload = res['data'] ?? res;
    final token =
        (refPayload['token'] as String?) ??
        (refPayload['accessToken'] as String?);
    final refresh = refPayload['refreshToken'] as String?;
    if (token == null) throw Exception('Refresh token failed');
    _apiService.setToken(token);
    await TokenStorage.saveTokens(accessToken: token, refreshToken: refresh);
  }

  /// get user
  static Future<User> me() async {
    final res = await _apiService.get(AppConstants.meEndpoint);
    final dynamic mePayload = res['data'] ?? res;
    return User.fromJson(mePayload);
  }

  /// logout：清除本地 token 并清理 ApiService
  static Future<void> logout() async {
    _apiService.clearToken();
    await TokenStorage.deleteAll();
  }

  /// get local user ID
  static Future<int?> getCurrentUserId() async {
    return await TokenStorage.readUserId();
  }
}
