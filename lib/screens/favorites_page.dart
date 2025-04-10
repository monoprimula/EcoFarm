import 'package:flutter/material.dart';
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
  final List<Map<String, dynamic>> favoriteProducts = [
    {
      "name": "Organik Domates",
      "price": 14.99,
      "rating": 4.0,
      "reviewCount": 483,
      "isFavorite": true
    },
    {
      "name": "Premium Patates",
      "price": 12.99,
      "rating": 4.0,
      "reviewCount": 142,
      "isFavorite": true
    },
    {
      "name": "Taze Soğan",
      "price": 9.99,
      "rating": 4.5,
      "reviewCount": 256,
      "isFavorite": true
    },
    {
      "name": "Yeşil Elma",
      "price": 11.99,
      "rating": 3.5,
      "reviewCount": 178,
      "isFavorite": true
    },
    {
      "name": "Yerli Çilek",
      "price": 29.99,
      "rating": 5.0,
      "reviewCount": 89,
      "isFavorite": true
    },
    {
      "name": "Organik Havuç",
      "price": 8.99,
      "rating": 3.5,
      "reviewCount": 203,
      "isFavorite": true
    },
  ];

  void _removeFromFavorites(int index) {
    setState(() {
      favoriteProducts.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Ürün favorilerden çıkarıldı"),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Favorilerim",  // Düzeltildi
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.blue, // Mavi renk
          ),
        ),
        backgroundColor: Color(0xFFA5D6A7), // AppBar arka plan rengi
        automaticallyImplyLeading: false,
      ),
      body: CustomScrollView(
        slivers: [
          if (favoriteProducts.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 80,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Henüz favori ürün eklemediniz",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Beğendiğiniz ürünleri favorilere ekleyerek\ndaha sonra kolayca ulaşabilirsiniz",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (favoriteProducts.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.65,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final product = favoriteProducts[index];
                    return _buildFavoriteItem(context, product, index);
                  },
                  childCount: favoriteProducts.length,
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: AppFooter(
        currentIndex: 2,
        onTabChanged: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => const HomeScreen()));
              break;
            case 1:
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => const CategoryPage()));
              break;
            case 3:
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => const CartPage()));
              break;
            case 4:
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => const ProfilePage()));
              break;
          }
        },
      ),
    );
  }

  Widget _buildFavoriteItem(
      BuildContext context, Map<String, dynamic> product, int index) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(productIndex: index),
          ),
        );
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
                        top: Radius.circular(12),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: InkWell(
                      onTap: () => _removeFromFavorites(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite,
                          color: Colors.red,
                          size: 22,
                        ),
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
                    product['name'],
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
                        double rating = product['rating'];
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
                        "(${product['reviewCount']})",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${product['price'].toStringAsFixed(2)} TL",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      InkWell(
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.shopping_cart_outlined,
                            size: 20,
                            color: Colors.green.shade700,
                          ),
                        ),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Ürün sepete eklendi"),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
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