import 'dart:developer' as logger;
import '../../data/models/follow_model.dart';
import '../../data/models/user_model.dart';
import '../../features/follow/follow_repository.dart';

/// follow
class FollowService {
  static final FollowRepository _followRepository = FollowRepository();

  /// follow user
  static Future<Follow> followUser({
    required int followerId,
    required int followingId,
  }) async {
    try {
      final result = await _followRepository.followUser(
        followerId: followerId,
        followingId: followingId,
      );
      
      logger.log('Follow user success: $followerId -> $followingId');
      
      return result;
    } catch (e) {
      logger.log('Follow user failed: $e');
      rethrow;
    }
  }

  /// unfollow user
  static Future<bool> unfollowUser({
    required int followerId,
    required int followingId,
  }) async {
    try {
      await _followRepository.unfollowUser(
        followerId: followerId,
        followingId: followingId,
      );
      
      logger.log('Unfollow user success: $followerId -> $followingId');
      
      return true;
    } catch (e) {
      logger.log('Unfollow user failed: $e');
      rethrow;
    }
  }

  /// get following list
  static Future<List<User>> getFollowingList(int userId) async {
    try {
      final result = await _followRepository.getFollowingList(userId);
      
      logger.log('Get following list success, count: ${result.length}');
      
      return result;
    } catch (e) {
      logger.log('Get following list failed: $e');
      rethrow;
    }
  }

  /// get follower
  static Future<List<User>> getFollowersList(int userId) async {
    try {
      final result = await _followRepository.getFollowersList(userId);
      
      logger.log('Get followers list success, count: ${result.length}');
      
      return result;
    } catch (e) {
      logger.log('Get followers list failed: $e');
      rethrow;
    }
  }

  /// check followed?
  static Future<bool> isFollowing({
    required int userId
  }) async {
    try {
      return await _followRepository.isFollowing(userId: userId);
    } catch (e) {
      logger.log('Check follow status failed: $e');
      return false;
    }
  }

  /// following detail
  static Future<Follow?> getFollowRelation({
    required int followerId,
    required int followingId,
  }) async {
    try {
      final result = await _followRepository.getFollowRelation(
        followerId: followerId,
        followingId: followingId,
      );
      
      if (result != null) {
        logger.log('Get follow relation success: $followerId -> $followingId');
      }
      
      return result;
    } catch (e) {
      logger.log('Get follow relation failed: $e');
      return null;
    }
  }

  /// 获取用户的关注统计信息
  static Future<Map<String, int>> getFollowStats(int userId) async {
    try {
      final result = await _followRepository.getFollowStats(userId);
      
      logger.log('Get follow stats success: $result');
      
      return result;
    } catch (e) {
      logger.log('Get follow stats failed: $e');
      // 如果API调用失败，返回默认值
      return <String, int>{
        'following': 0,
        'followers': 0,
      };
    }
  }

  /// multi 关注 user
  static Future<List<Follow>> followMultipleUsers({
    required int followerId,
    required List<int> followingIds,
  }) async {
    try {
      final List<Follow> follows = [];
      
      for (final followingId in followingIds) {
        final follow = await followUser(
          followerId: followerId,
          followingId: followingId,
        );
        follows.add(follow);
      }
      
      logger.log('Batch follow users success, count: ${follows.length}');
      
      return follows;
    } catch (e) {
      logger.log('Batch follow users failed: $e');
      rethrow;
    }
  }
}