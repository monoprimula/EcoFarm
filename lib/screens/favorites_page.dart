import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'app_footer.dart';
import 'home_screen.dart';
import 'category_page.dart';
import 'cart_page.dart';
import 'profile_page.dart';
import 'product_detail_screen.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<dynamic> favoriteProducts = [];
  bool isLoading = true;
  final String baseUrl = "https://e-ticaret-backend.onrender.com"; // Updated base URL

  @override
  void initState() {
    super.initState();
    fetchFavorites();
  }

  Future<void> fetchFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("userId"); // Kayıt olurken/token alırken saklanmalı

    if (userId == null) {
      debugPrint("Kullanıcı ID'si bulunamadı");
      setState(() => isLoading = false);
      return;
    }

    try {
      final res = await http.get(
        Uri.parse("$baseUrl/api/favorites/$userId"),
        headers: {
          'Content-Type': 'application/json',
          // Eğer token gerekiyorsa ekleyin:
          // 'Authorization': 'Bearer $token',
        },
      );
      
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          favoriteProducts = data is List ? data : [];
          isLoading = false;
        });
        debugPrint("Favoriler başarıyla yüklendi: ${favoriteProducts.length} adet");
      } else {
        debugPrint("Favoriler alınamadı: ${res.statusCode} - ${res.body}");
        setState(() {
          favoriteProducts = [];
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Hata: $e");
      setState(() {
        favoriteProducts = [];
        isLoading = false;
      });
    }
  }

  Future<void> removeFromFavorites(String productId) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("userId");

    if (userId == null) {
      debugPrint("Kullanıcı ID'si bulunamadı");
      return;
    }

    try {
      final res = await http.delete(
        Uri.parse("$baseUrl/api/favorites/$userId/$productId"),
        headers: {
          'Content-Type': 'application/json',
          // Eğer token gerekiyorsa ekleyin:
          // 'Authorization': 'Bearer $token',
        },
      );

      if (res.statusCode == 200) {
        setState(() {
          favoriteProducts.removeWhere((item) => item["product"]["_id"] == productId);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Ürün favorilerden çıkarıldı")),
        );
        debugPrint("Ürün favorilerden çıkarıldı: $productId");
      } else {
        debugPrint("Favori silinemedi: ${res.statusCode} - ${res.body}");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Favori çıkarılırken hata oluştu")),
        );
      }
    } catch (e) {
      debugPrint("Favori silme hatası: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bağlantı hatası")),
      );
    }
  }

  Future<void> addToCart(String productId, String productName) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("userId");

    if (userId == null) {
      debugPrint("Kullanıcı ID'si bulunamadı");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Giriş yapmanız gerekiyor")),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/cart/$userId"),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'productId': productId,
          'quantity': 1,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$productName sepete eklendi!'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
              action: SnackBarAction(
                label: 'Sepete Git',
                textColor: Colors.white,
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const CartPage()),
                  );
                },
              ),
            ),
          );
        }
        debugPrint("Ürün sepete eklendi: $productId");
      } else {
        debugPrint("Sepete ekleme hatası: ${response.statusCode} - ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sepete eklenirken hata oluştu")),
        );
      }
    } catch (e) {
      debugPrint("Sepete ekleme hatası: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bağlantı hatası")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Favorilerim",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.blue),
        ),
        backgroundColor: const Color(0xFFA5D6A7),
        automaticallyImplyLeading: false,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : favoriteProducts.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text("Henüz favori ürün yok", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
                      SizedBox(height: 8),
                      Text(
                        "Beğendiğiniz ürünleri favorilere ekleyerek\ndaha sonra kolayca ulaşabilirsiniz",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(8),
                  child: GridView.builder(
                    itemCount: favoriteProducts.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.65,
                    ),
                    itemBuilder: (context, index) {
                      final product = favoriteProducts[index]["product"];
                      return _buildFavoriteItem(context, product);
                    },
                  ),
                ),
      bottomNavigationBar: AppFooter(
        currentIndex: 2,
        onTabChanged: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
              break;
            case 1:
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CategoryPage()));
              break;
            case 3:
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CartPage()));
              break;
            case 4:
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
              break;
          }
        },
      ),
    );
  }

  Widget _buildFavoriteItem(BuildContext context, dynamic product) {
    final double rating = product['rating']?.toDouble() ?? 0.0;
    final int reviewCount = product['reviewCount'] ?? 0;
    
    // Fotoğraf verisi alma - HomeScreen'deki gibi
    final images = product['images'] as List<dynamic>? ?? [];
    final String imageUrl = images.isNotEmpty 
        ? images[0] 
        : (product['image'] ?? 'https://via.placeholder.com/150');
    
    final double price = product['price']?.toDouble() ?? 0.0;
    final double? discountPrice = product['discountPrice']?.toDouble();
    final bool hasDiscount = discountPrice != null && discountPrice < price;

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(productIndex: 0)));
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12)),
                      image: DecorationImage(
                        image: NetworkImage(imageUrl),
                        fit: BoxFit.cover,
                        onError: (exception, stackTrace) {
                          // Hata yönetimi için placeholder gösterebilir
                          debugPrint('Resim yükleme hatası: $exception');
                        },
                      ),
                    ),
                  ),
                  if (hasDiscount)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.shade400,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          "İndirim",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.favorite,
                          color: Colors.redAccent,
                          size: 22,
                        ),
                        onPressed: () => removeFromFavorites(product["_id"]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'] ?? "Ürün",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      ...List.generate(5, (i) {
                        if (i < rating.floor()) {
                          return const Icon(Icons.star,
                              color: Colors.amber, size: 16);
                        } else if (i < rating.ceil() && rating % 1 != 0) {
                          return const Icon(Icons.star_half,
                              color: Colors.amber, size: 16);
                        } else {
                          return const Icon(Icons.star_border,
                              color: Colors.amber, size: 16);
                        }
                      }),
                      const SizedBox(width: 4),
                      Text(
                        "($reviewCount)",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (hasDiscount)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        "${price.toStringAsFixed(2)} TL",
                        style: TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${(discountPrice ?? price).toStringAsFixed(2)} TL",
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_outlined),
                        onPressed: () => addToCart(product["_id"], product['name'] ?? "Ürün"),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}