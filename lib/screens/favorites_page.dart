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
                  padding: const EdgeInsets.all(16),
                  child: GridView.builder(
                    itemCount: favoriteProducts.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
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
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(productIndex: 0)));
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: Center(
                      child: product['image'] != null
                          ? Image.network(
                              product['image'],
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(Icons.image_not_supported, size: 50, color: Colors.grey);
                              },
                            )
                          : const Icon(Icons.image, size: 50, color: Colors.grey),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: InkWell(
                      onTap: () => removeFromFavorites(product["_id"]),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.favorite, color: Colors.red, size: 22),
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
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${product['price']} TL",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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