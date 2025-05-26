import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ProductApiService {
  static const Duration timeout = Duration(seconds: 30);

  // Product model
  static Product fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      discountPrice: (json['discountPrice'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      images: List<String>.from(json['images'] ?? []),
      status: json['status'] ?? 'active',
      category: json['category'] != null 
          ? List<Category>.from(json['category'].map((x) => Category.fromJson(x)))
          : [],
      subcategory: json['subcategory'] != null 
          ? Category.fromJson(json['subcategory'])
          : null,
      seller: json['seller'] != null 
          ? Seller.fromJson(json['seller'])
          : null,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      hasDiscount: json['hasDiscount'] ?? false,
      finalPrice: (json['finalPrice'] ?? 0).toDouble(),
      discountPercentage: json['discountPercentage'] ?? 0,
      isInStock: json['isInStock'] ?? false,
      isActive: json['isActive'] ?? false,
    );
  }

  // Tüm ürünleri getir
  static Future<List<Product>> getAllProducts({
    String? category,
    String? subcategory,
    String? status,
  }) async {
    try {
      String url = ApiConfig.productEndpoint;
      List<String> params = [];
      
      if (category != null) params.add('category=$category');
      if (subcategory != null) params.add('subcategory=$subcategory');
      if (status != null) params.add('status=$status');
      
      if (params.isNotEmpty) {
        url += '?${params.join('&')}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => fromJson(item)).toList();
      } else {
        throw Exception('Ürünler getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API hatası: $e');
    }
  }

  // Ürün detayı getir
  static Future<Product> getProductById(String productId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.getProductUrl(productId)),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('Ürün bulunamadı');
      } else {
        throw Exception('Ürün detayı getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API hatası: $e');
    }
  }

  // Benzer ürünleri getir
  static Future<List<Product>> getSimilarProducts(String productId, {int limit = 4}) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.getProductUrl(productId)}/similar?limit=$limit'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => fromJson(item)).toList();
      } else {
        throw Exception('Benzer ürünler getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API hatası: $e');
    }
  }

  // Kategori ID'sine göre ürünleri getir
  static Future<List<Product>> getProductsByCategoryId(String categoryId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.productEndpoint}/category/$categoryId'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => fromJson(item)).toList();
      } else {
        throw Exception('Kategori ürünleri getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API hatası: $e');
    }
  }

  // Satıcı ID'sine göre ürünleri getir
  static Future<List<Product>> getProductsBySellerId(String sellerId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.productEndpoint}/seller/$sellerId'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => fromJson(item)).toList();
      } else {
        throw Exception('Satıcı ürünleri getirilemedi: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API hatası: $e');
    }
  }

  // Ürün arama
  static Future<List<Product>> searchProducts(String searchTerm, {String? status}) async {
    try {
      String url = '${ApiConfig.productEndpoint}/search?searchTerm=$searchTerm';
      if (status != null) {
        url += '&status=$status';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => fromJson(item)).toList();
      } else {
        throw Exception('Ürün araması başarısız: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API hatası: $e');
    }
  }
}

// Product Model
class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double discountPrice;
  final int stock;
  final List<String> images;
  final String status;
  final List<Category> category;
  final Category? subcategory;
  final Seller? seller;
  final String createdAt;
  final String updatedAt;
  final bool hasDiscount;
  final double finalPrice;
  final int discountPercentage;
  final bool isInStock;
  final bool isActive;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.discountPrice,
    required this.stock,
    required this.images,
    required this.status,
    required this.category,
    this.subcategory,
    this.seller,
    required this.createdAt,
    required this.updatedAt,
    required this.hasDiscount,
    required this.finalPrice,
    required this.discountPercentage,
    required this.isInStock,
    required this.isActive,
  });
}

// Category Model
class Category {
  final String id;
  final String name;
  final String? description;
  final String? parent;

  Category({
    required this.id,
    required this.name,
    this.description,
    this.parent,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      parent: json['parent'],
    );
  }
}

// Seller Model
class Seller {
  final String id;
  final String username;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? address;
  final String createdAt;

  Seller({
    required this.id,
    required this.username,
    required this.email,
    this.firstName,
    this.lastName,
    this.phone,
    this.address,
    required this.createdAt,
  });

  factory Seller.fromJson(Map<String, dynamic> json) {
    return Seller(
      id: json['_id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'],
      lastName: json['lastName'],
      phone: json['phone'],
      address: json['address'],
      createdAt: json['createdAt'] ?? '',
    );
  }
}