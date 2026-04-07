import '../../data/models/recommendation_model.dart';
import '../../features/restaurant_recommendation/restaurant_recommendation_repository.dart';
import 'dart:developer' as logger;

/// Restaurant Recommendation
class RestaurantRecommendationService {
  static final RestaurantRecommendationRepository _repository =
      RestaurantRecommendationRepository();

  /// recommend restaurant
  static Future<Map<String, dynamic>> recommendRestaurant({
    required String restaurantId,
    String? comment,
    int? rating,
  }) async {
    try {
      final result = await _repository.recommendRestaurant(
        restaurantId: restaurantId,
        comment: comment,
        rating: rating,
      );
      logger.log('Recommend restaurant success');
      return result;
    } catch (e) {
      logger.log('Recommend restaurant failed: $e');
      throw Exception('推荐餐厅失败: $e');
    }
  }

  /// get my recommendation list
  static Future<List<RecommendationWithRestaurant>>
  getMyRecommendations() async {
    try {
      final result =
          await RestaurantRecommendationRepository.getMyRecommendations();
      logger.log('Get my recommendations success, count: ${result.length}');
      return result;
    } catch (e) {
      logger.log('Get my recommendations failed: $e');
      return [];
    }
  }

  /// get user recommendation
  static Future<List<RecommendationWithRestaurant>> getUserRecommendations(
    int userId,
  ) async {
    try {
      final result =
          await RestaurantRecommendationRepository.getUserRecommendations(
            userId,
          );
      logger.log('Get user recommendations success, count: ${result.length}');
      return result;
    } catch (e) {
      logger.log('Get user recommendations failed: $e');
      return [];
    }
  }

  /// delete recommend
  static Future<void> deleteRecommendation(int recommendationId) async {
    try {
      await _repository.deleteRecommendation(recommendationId);
      logger.log('Delete recommendation success');
    } catch (e) {
      logger.log('Delete recommendation failed: $e');
      throw Exception('删除推荐失败: $e');
    }
  }
}
