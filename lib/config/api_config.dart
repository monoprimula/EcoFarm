// lib/config/api_config.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get baseUrl => dotenv.env['BASE_URL'] ?? 'https://e-ticaret-backend.onrender.com/api';
  static int get apiTimeout => int.parse(dotenv.env['API_TIMEOUT'] ?? '30000');
  static bool get debugMode => dotenv.env['DEBUG_MODE'] == 'true';

  static String get cartEndpoint => '$baseUrl/cart';
  static String get userEndpoint => '$baseUrl/user';
  static String get productEndpoint => '$baseUrl/products'; // <<<<<< BURASI DÜZELTİLDİ: 'products'
  static String get orderEndpoint => '$baseUrl/orders';
  static String get authEndpoint => '$baseUrl/auth';

  static String getCartUrl([String? id]) {
    return id != null ? '$cartEndpoint/$id' : cartEndpoint;
  }

  static String getUserUrl(String userId) {
    return '$userEndpoint/$userId';
  }

  static String getProductUrl([String? productId]) {
    return productId != null ? '$productEndpoint/$productId' : productEndpoint;
  }

  static String getProductsUrl({String? sort, String? filter}) {
    String url = '$baseUrl/products';
    List<String> params = [];
    if (sort != null) params.add('sort=$sort');
    if (filter != null) params.add('filter=$filter');
    if (params.isNotEmpty) url += '?${params.join('&')}';
    return url;
  }
}