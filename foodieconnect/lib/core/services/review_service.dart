import '../../data/models/review_model.dart';
import '../../data/models/restaurant_model.dart';
import '../../features/review/review_repository.dart';
import 'dart:developer' as logger;

class ReviewService {
  static final ReviewRepository _reviewRepository = ReviewRepository();

  /// get restaurant reviews
  static Future<List<Review>> listByRestaurant(String restaurantId, {int page = 0, int size = 20}) async {
    try {
      return await _reviewRepository.getRestaurantReviews(restaurantId, page: page, size: size);
    } catch (e) {
      logger.log('Get restaurant reviews failed: $e');
      return <Review>[];
    }
  }

  /// create review
  static Future<Review> post(String restaurantId, int rating, String comment) async {
    try {
      return await _reviewRepository.postReview(restaurantId, rating, comment);
    } catch (e) {
      logger.log('Post review failed: $e');
      rethrow;
    }
  }

  /// review with image
  static Future<Review> postWithImages(String restaurantId, int rating, String comment, List<String> imageUrls) async {
    try {
      return await _reviewRepository.postReviewWithImages(restaurantId, rating, comment, imageUrls);
    } catch (e) {
      logger.log('Post review with images failed: $e');
      rethrow;
    }
  }

  /// review with image
  static Future<Review> postWithImageFiles(String restaurantId, int rating, String comment, List<dynamic> imageFiles) async {
    // 注意：这里的实现需要根据实际情况调整，可能需要先上传图片获取URL
    // 目前简单处理，直接调用postWithImages，imageUrls为空
    return await postWithImages(restaurantId, rating, comment, []);
  }

  /// get user review
  static Future<List<Review>> getUserReviews(int userId, {int page = 0, int size = 20}) async {
    try {
      final result = await _reviewRepository.getUserReviews(userId, page: page, size: size);
      logger.log('Get user reviews success, count: ${result.length}');
      return result;
    } catch (e) {
      logger.log('Get user reviews failed: $e');
      return [];
    }
  }

  /// based on user get recommended restaurant（high rank）
  static Future<List<Restaurant>> getRecommendedRestaurants(int userId, {double minRating = 4.0}) async {
    try {
      final result = await _reviewRepository.getRecommendedRestaurants(userId, minRating: minRating);
      logger.log('Get recommended restaurants success, count: ${result.length}');
      return result;
    } catch (e) {
      logger.log('Get recommended restaurants failed: $e');
      return [];
    }
  }

  /// get user review on restaurant type
  static Future<Review?> getUserReviewForRestaurant(int userId, int restaurantId) async {
    try {
      final result = await _reviewRepository.getUserReviewForRestaurant(userId, restaurantId);
      if (result != null) {
        logger.log('Get user restaurant review success: $userId -> $restaurantId');
      }
      return result;
    } catch (e) {
      logger.log('Get user restaurant review failed: $e');
      return null;
    }
  }

  /// get review stat
  static Future<Map<String, dynamic>> getUserReviewStats(int userId) async {
    try {
      final result = await _reviewRepository.getUserReviewStats(userId);
      logger.log('Get user review stats success: $result');
      return result;
    } catch (e) {
      logger.log('Get user review stats failed: $e');
      // 如果API调用失败，返回默认值
      return {
        'totalReviews': 0,
        'averageRating': 0.0,
        'highRatingCount': 0,
        'restaurantCount': 0,
      };
    }
  }
}