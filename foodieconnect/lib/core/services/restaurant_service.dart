import '../../data/models/restaurant_model.dart';
import '../../features/restaurant/restaurant_repository.dart';

class RestaurantService {
  static final RestaurantRepository _repository = RestaurantRepository();

  /// get restaurant list，return { content: List<Restaurant>, meta: {...} }
  static Future<Map<String, dynamic>> list({int page = 0, int size = 20, String? type, double? lat, double? lng, int? radius, String? keyword, String? sort}) async {
    return await _repository.fetchRestaurants(
      page: page,
      size: size,
      type: type,
      lat: lat,
      lng: lng,
      radius: radius,
      keyword: keyword,
      sort: sort,
    );
  }

  /// get restaurant info
  static Future<Restaurant> get(String id) async {
    return await _repository.fetchRestaurantDetail(id);
  }

  /// get popular restaurant
  static Future<List<Restaurant>> popular() async {
    return await _repository.fetchPopularRestaurants();
  }

  /// get menu
  static Future<Map<String, dynamic>> getMenu(String restaurantId) async {
    return await _repository.fetchRestaurantMenu(restaurantId);
  }

  /// get recommend dishes
  static Future<List<String>> getRecommendedDishes(String restaurantId) async {
    try {
      return await _repository.fetchRecommendedDishes(restaurantId);
    } catch (e) {
      return [];
    }
  }
}
