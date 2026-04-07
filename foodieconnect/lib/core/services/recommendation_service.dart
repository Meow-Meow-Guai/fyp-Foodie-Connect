import 'dart:developer' as logger;
import '../../data/models/user_recommendation_model.dart';
import '../../features/recommendation/recommendation_repository.dart';

/// recommendation
class RecommendationService {
  static final RecommendationRepository _repository = RecommendationRepository();

  /// get recommended user list
  ///
  /// [algorithm] 推荐算法类型：weighted, switching, cascade
  /// [limit] 推荐数量限制，default 10，largest 50
  static Future<List<UserRecommendation>> getUserRecommendations({
    RecommendationAlgorithm algorithm = RecommendationAlgorithm.weighted,
    int limit = 10,
    String lang = 'en'
  }) async {
    try {
      final result = await _repository.fetchUserRecommendations(
        algorithm: algorithm,
        limit: limit,
        lang: lang
      );
      
      logger.log('Get user recommendations success, count: ${result.length}');
      
      return result;
    } catch (e) {
      logger.log('Get user recommendations failed: $e');
      String errorMessage = '获取用户推荐失败';
      
      // 根据错误类型提供更具体的错误信息
      if (e.toString().contains('网络')) {
        errorMessage = '网络连接失败，请检查网络设置';
      } else if (e.toString().contains('timeout')) {
        errorMessage = '请求超时，请稍后重试';
      } else if (e.toString().contains('401')) {
        errorMessage = '身份验证失败，请重新登录';
      } else if (e.toString().contains('403')) {
        errorMessage = '没有权限访问推荐数据';
      } else if (e.toString().contains('404')) {
        errorMessage = '推荐服务不可用';
      } else if (e.toString().contains('500')) {
        errorMessage = '服务器内部错误，请稍后重试';
      }
      
      throw Exception(errorMessage);
    }
  }

  /// 分页获取用户推荐列表
  /// 
  /// [page] 页码，从0开始
  /// [size] 每页大小，默认10，最大20
  static Future<List<UserRecommendation>> getUserRecommendationsPaginated({
    int page = 0,
    int size = 10,
    String lang = 'en'
  }) async {
    try {
      final result = await _repository.fetchUserRecommendationsPaginated(
        page: page,
        size: size,
        lang: lang
      );
      
      logger.log('Paginated user recommendations success, page: $page, count: ${result.length}');
      
      return result;
    } catch (e) {
      logger.log('Paginated get user recommendations failed: $e');
      String errorMessage = '分页获取用户推荐失败';
      
      // 根据错误类型提供更具体的错误信息
      if (e.toString().contains('网络')) {
        errorMessage = '网络连接失败，请检查网络设置';
      } else if (e.toString().contains('timeout')) {
        errorMessage = '请求超时，请稍后重试';
      } else if (e.toString().contains('401')) {
        errorMessage = '身份验证失败，请重新登录';
      } else if (e.toString().contains('403')) {
        errorMessage = '没有权限访问推荐数据';
      } else if (e.toString().contains('404')) {
        errorMessage = '推荐服务不可用';
      } else if (e.toString().contains('500')) {
        errorMessage = '服务器内部错误，请稍后重试';
      }
      
      throw Exception(errorMessage);
    }
  }

  /// get recommended detail
  /// 
  /// [recommendationId] 推荐ID
  static Future<UserRecommendation> getRecommendationDetail(int recommendationId) async {
    try {
      final result = await _repository.fetchRecommendationDetail(recommendationId);
      
      logger.log('Get recommendation detail success: $recommendationId');
      
      return result;
    } catch (e) {
      logger.log('Get recommendation detail failed: $e');
      String errorMessage = '获取推荐详情失败';
      
      // 根据错误类型提供更具体的错误信息
      if (e.toString().contains('网络')) {
        errorMessage = '网络连接失败，请检查网络设置';
      } else if (e.toString().contains('timeout')) {
        errorMessage = '请求超时，请稍后重试';
      } else if (e.toString().contains('401')) {
        errorMessage = '身份验证失败，请重新登录';
      } else if (e.toString().contains('403')) {
        errorMessage = '没有权限访问推荐数据';
      } else if (e.toString().contains('404')) {
        errorMessage = '推荐不存在';
      } else if (e.toString().contains('500')) {
        errorMessage = '服务器内部错误，请稍后重试';
      }
      
      throw Exception(errorMessage);
    }
  }

  /// recommendation status 推荐状态
  /// 
  /// [recommendationId] 推荐ID
  /// [status] 推荐状态
  static Future<bool> markRecommendationStatus({
    required int recommendationId,
    required RecommendationStatus status,
  }) async {
    try {
      final result = await _repository.updateRecommendationStatus(
        recommendationId: recommendationId,
        status: status,
      );
      
      logger.log('Mark recommendation status success: $recommendationId -> ${status.name}');
      
      return result;
    } catch (e) {
      logger.log('Mark recommendation status failed: $e');
      String errorMessage = '标记推荐状态失败';
      
      // 根据错误类型提供更具体的错误信息
      if (e.toString().contains('网络')) {
        errorMessage = '网络连接失败，请检查网络设置';
      } else if (e.toString().contains('timeout')) {
        errorMessage = '请求超时，请稍后重试';
      } else if (e.toString().contains('401')) {
        errorMessage = '身份验证失败，请重新登录';
      } else if (e.toString().contains('403')) {
        errorMessage = '没有权限修改推荐状态';
      } else if (e.toString().contains('404')) {
        errorMessage = '推荐不存在';
      } else if (e.toString().contains('500')) {
        errorMessage = '服务器内部错误，请稍后重试';
      }
      
      throw Exception(errorMessage);
    }
  }

  /// mark as seen
  /// 
  /// [recommendationIds] 推荐ID列表
  static Future<bool> batchMarkAsViewed(List<int> recommendationIds) async {
    try {
      final result = await _repository.batchMarkRecommendationsAsViewed(recommendationIds);
      
      logger.log('Batch mark as viewed success, count: ${recommendationIds.length}');
      
      return result;
    } catch (e) {
      logger.log('Batch mark as viewed failed: $e');
      String errorMessage = '批量标记已查看失败';
      
      // 根据错误类型提供更具体的错误信息
      if (e.toString().contains('网络')) {
        errorMessage = '网络连接失败，请检查网络设置';
      } else if (e.toString().contains('timeout')) {
        errorMessage = '请求超时，请稍后重试';
      } else if (e.toString().contains('401')) {
        errorMessage = '身份验证失败，请重新登录';
      } else if (e.toString().contains('403')) {
        errorMessage = '没有权限修改推荐状态';
      } else if (e.toString().contains('500')) {
        errorMessage = '服务器内部错误，请稍后重试';
      }
      
      throw Exception(errorMessage);
    }
  }

  /// get not seen list
  static Future<List<UserRecommendation>> getUnviewedRecommendations() async {
    try {
      final result = await _repository.fetchUnviewedRecommendations();
      
      logger.log('Get unviewed recommendations success, count: ${result.length}');
      
      return result;
    } catch (e) {
      logger.log('Get unviewed recommendations failed: $e');
      throw Exception('获取未查看推荐失败: $e');
    }
  }

  /// get recommendation stat info
  static Future<RecommendationStats> getRecommendationStats() async {
    try {
      final result = await _repository.fetchRecommendationStats();
      
      logger.log('Get recommendation stats success');
      
      return result;
    } catch (e) {
      logger.log('Get recommendation stats failed: $e');
      throw Exception('获取推荐统计失败: $e');
    }
  }

  /// get algo stats info
  static Future<Map<String, dynamic>> getAlgorithmStats() async {
    try {
      final result = await _repository.fetchAlgorithmStats();
      
      logger.log('Get algorithm stats success');
      
      return result;
    } catch (e) {
      logger.log('Get algorithm stats failed: $e');
      throw Exception('获取算法统计失败: $e');
    }
  }

  /// get overall algo info
  static Future<Map<String, dynamic>> getGlobalAlgorithmStats() async {
    try {
      final result = await _repository.fetchGlobalAlgorithmStats();
      
      logger.log('Get global algorithm stats success');
      
      return result;
    } catch (e) {
      logger.log('Get global algorithm stats failed: $e');
      throw Exception('获取全局算法统计失败: $e');
    }
  }

  /// delete recommendation list
  /// 
  /// [recommendationId] 推荐ID
  static Future<bool> deleteRecommendation(int recommendationId) async {
    try {
      final result = await _repository.deleteRecommendation(recommendationId);
      
      logger.log('Delete recommendation success: $recommendationId');
      
      return result;
    } catch (e) {
      logger.log('Delete recommendation failed: $e');
      throw Exception('删除推荐失败: $e');
    }
  }

  /// clear recommendation
  static Future<bool> clearAllRecommendations() async {
    try {
      final result = await _repository.clearAllRecommendations();
      
      logger.log('Clear all recommendations success');
      
      return result;
    } catch (e) {
      logger.log('Clear all recommendations failed: $e');
      throw Exception('清除所有推荐失败: $e');
    }
  }

  /// clear expired recommendation
  static Future<bool> clearExpiredRecommendations() async {
    try {
      final result = await _repository.clearExpiredRecommendations();
      
      logger.log('Clear expired recommendations success');
      
      return result;
    } catch (e) {
      logger.log('Clear expired recommendations failed: $e');
      throw Exception('清除过期推荐失败: $e');
    }
  }

  /// 预热推荐 cache
  static Future<bool> warmupRecommendationCache() async {
    try {
      final result = await _repository.warmupRecommendationCache();
      
      logger.log('Warm up recommendation cache success');
      
      return result;
    } catch (e) {
      logger.log('Warm up recommendation cache failed: $e');
      throw Exception('预热推荐缓存失败: $e');
    }
  }

  /// 便捷方法：mark interested
  static Future<bool> markAsInterested(int recommendationId) async {
    return markRecommendationStatus(
      recommendationId: recommendationId,
      status: RecommendationStatus.interested,
    );
  }

  /// 便捷方法：mark not interested
  static Future<bool> markAsNotInterested(int recommendationId) async {
    return markRecommendationStatus(
      recommendationId: recommendationId,
      status: RecommendationStatus.notInterested,
    );
  }

  /// 便捷方法：mark seen
  static Future<bool> markAsViewed(int recommendationId) async {
    return markRecommendationStatus(
      recommendationId: recommendationId,
      status: RecommendationStatus.viewed,
    );
  }
}