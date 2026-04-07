import 'dart:io';
import 'dart:developer' as logger;
import '../../data/models/dish_review_model.dart';
import '../../features/dish_review/dish_review_repository.dart';
import 'api_service.dart';

/// dish review
class DishReviewService {
  static final DishReviewRepository _repository = DishReviewRepository();
  static final ApiService _apiService = ApiService();

  /// get all dish list
  static Future<List<DishReview>> listByMenuItem(
    String restaurantId,
    String menuItemId, {
    int page = 0,
    int size = 20,
    String sortBy = 'latest',
  }) async {
    try {
      return await _repository.getDishReviews(
        restaurantId,
        menuItemId,
        page: page,
        size: size,
        sortBy: sortBy,
      );
    } catch (e) {
      logger.log('Get dish review failed: $e');
      return <DishReview>[];
    }
  }

  /// create dish review
  static Future<DishReview> create(
    String restaurantId,
    String menuItemId,
    int rating,
    String comment,
  ) async {
    try {
      return await _repository.createDishReview(
        restaurantId,
        menuItemId,
        rating,
        comment,
        [],
      );
    } catch (e) {
      logger.log('Create dish review failed: $e');
      rethrow;
    }
  }

  /// create dish review with image
  static Future<DishReview> createWithImages(
    String restaurantId,
    String menuItemId,
    int rating,
    String comment,
    List<String> imageUrls,
  ) async {
    try {
      return await _repository.createDishReview(
        restaurantId,
        menuItemId,
        rating,
        comment,
        imageUrls,
      );
    } catch (e) {
      logger.log('Create dish review with images failed: $e');
      rethrow;
    }
  }

  /// create review with image files
  static Future<DishReview> createWithImageFiles(
    String restaurantId,
    String menuItemId,
    int rating,
    String comment,
    List<File> imageFiles,
  ) async {
    try {
      // upload photo then URL
      final List<String> imageUrls = [];
      if (imageFiles.isNotEmpty) {
        imageUrls.addAll(await _apiService.uploadImagesAndGetUrls(imageFiles));
      }

      // create review
      return await createWithImages(
        restaurantId,
        menuItemId,
        rating,
        comment,
        imageUrls,
      );
    } catch (e) {
      logger.log('Create dish review with image files failed: $e');
      rethrow;
    }
  }

  /// update review
  static Future<DishReview> update(
    String restaurantId,
    String reviewId,
    int rating,
    String comment,
  ) async {
    try {
      return await _repository.updateDishReview(
        restaurantId,
        reviewId,
        rating,
        comment,
        [],
      );
    } catch (e) {
      logger.log('Update dish review failed: $e');
      rethrow;
    }
  }

  /// update review with image
  static Future<DishReview> updateWithImages(
    String restaurantId,
    String reviewId,
    int rating,
    String comment,
    List<String> imageUrls,
  ) async {
    try {
      return await _repository.updateDishReview(
        restaurantId,
        reviewId,
        rating,
        comment,
        imageUrls,
      );
    } catch (e) {
      logger.log('Update dish review with images failed: $e');
      rethrow;
    }
  }

  /// update review with image file
  static Future<DishReview> updateWithImageFiles(
    String restaurantId,
    String reviewId,
    int rating,
    String comment,
    List<File> imageFiles,
  ) async {
    try {
      // upload photo get url
      final List<String> imageUrls = [];
      if (imageFiles.isNotEmpty) {
        imageUrls.addAll(await _apiService.uploadImagesAndGetUrls(imageFiles));
      }

      // update review
      return await updateWithImages(
        restaurantId,
        reviewId,
        rating,
        comment,
        imageUrls,
      );
    } catch (e) {
      logger.log('Update dish review with image files failed: $e');
      rethrow;
    }
  }

  /// delete review
  static Future<void> delete(
    String restaurantId,
    String reviewId,
  ) async {
    try {
      await _repository.deleteDishReview(restaurantId, reviewId);
    } catch (e) {
      logger.log('Delete dish review failed: $e');
      rethrow;
    }
  }

  /// get dish review stats
  static Future<DishReviewStats> getStats(
    String restaurantId,
    String menuItemId,
  ) async {
    try {
      return await _repository.getDishReviewStats(
        restaurantId,
        menuItemId,
      );
    } catch (e) {
      logger.log('Get dish rating stats failed: $e');
      return DishReviewStats(
        averageRating: 0.0,
        totalReviews: 0,
        ratingDistribution: {},
      );
    }
  }

  /// check reviewed
  static Future<DishReviewCheck?> checkReviewed(
    String restaurantId,
    String menuItemId,
  ) async {
    try {
      return await _repository.checkUserReviewed(
        restaurantId,
        menuItemId,
      );
    } catch (e) {
      logger.log('Check if reviewed failed: $e');
      return null;
    }
  }

  /// get user review
  static Future<List<DishReview>> getMyReviews(
    String restaurantId, {
    int page = 0,
    int size = 20,
    String? menuItemId,
  }) async {
    try {
      return await _repository.getMyDishReviews(
        restaurantId,
        page: page,
        size: size,
        menuItemId: menuItemId,
      );
    } catch (e) {
      logger.log('Get user dish reviews failed: $e');
      return <DishReview>[];
    }
  }

  /// get dish detail
  static Future<DishReview?> getDetail(
    String restaurantId,
    String menuItemId,
    String reviewId,
  ) async {
    try {
      return await _repository.getDishReviewDetail(
        restaurantId,
        menuItemId,
        reviewId,
      );
    } catch (e) {
      logger.log('Get dish review details failed: $e');
      return null;
    }
  }
}
