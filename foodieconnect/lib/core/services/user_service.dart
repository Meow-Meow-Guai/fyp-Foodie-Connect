import 'dart:developer' as logger;
import 'dart:io';
import '../../data/models/user_model.dart';
import '../../features/user/user_repository.dart';

/// user
class UserService {
  static final UserRepository _repository = UserRepository();

  /// get user info
  static Future<User> getUserInfo(int userId) async {
    try {
      return await _repository.fetchUserInfo(userId);
    } catch (e) {
      logger.log('Get user info failed: $e');
      throw Exception('获取用户信息失败: $e');
    }
  }

  /// upload icon
  static Future<User> updateUserAvatar({required File avatarFile}) async {
    try {
      final result = await _repository.updateUserAvatar(avatarFile: avatarFile);

      logger.log('Avatar upload success');

      return result;
    } catch (e) {
      logger.log('Update user avatar failed: $e');
      throw Exception('更新用户头像失败: $e');
    }
  }

  /// update info
  static Future<User> updateUserInfo({
    String? displayName,
    String? bio,
    String? avatarUrl,
  }) async {
    try {
      return await _repository.updateUserInfo(
        displayName: displayName,
        bio: bio,
        avatarUrl: avatarUrl,
      );
    } catch (e) {
      logger.log('Update user info failed: $e');
      throw Exception('更新用户信息失败: $e');
    }
  }
}
