import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'category_page.dart';
import 'search_page.dart';
import 'product_detail_screen.dart';
import 'app_footer.dart';
import 'products_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: AppFooter(
        currentIndex: 0,
        onTabChanged: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CategoryPage()),
            );
          }
        },
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 180,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(color: Colors.green.shade200),
              title: const Row(
                children: [
                  Icon(Icons.eco, color: Colors.white),
                  SizedBox(width: 5),
                  Text('EcoFarm'),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(blurRadius: 6, color: Colors.grey.shade200)
                ],
              ),
              child: TextField(
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SearchPage(query: value),
                      ),
                    );
                  }
                },
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search, color: Colors.green),
                  hintText: 'Ürünleri arayın',
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Kategoriler",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  GestureDetector(
                    child: const Text("Tümünü Gör",
                        style: TextStyle(color: Colors.deepPurple)),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CategoryPage()),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 110,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  _buildCategoryItem(context, "Tohumlar", Icons.spa),
                  _buildCategoryItem(context, "Gübreler", Icons.eco),
                  _buildCategoryItem(context, "Tarım\nAletleri", Icons.agriculture),
                  _buildCategoryItem(context, "Sulama\nEkipmanları", Icons.water),
                  _buildCategoryItem(context, "Organik\nÜrünler", Icons.local_florist),
                ],
              ),
            ),
          ),
          const SectionTitle(title: "Popüler Ürünler"),
          ProductSliverGrid(apiUrl: ApiConfig.getProductsUrl(sort: 'popularity')),
          const SectionTitle(title: "Sana Özel Ürünler"),
          ProductSliverGrid(apiUrl: ApiConfig.getProductsUrl(filter: 'special')),
          const SectionTitle(title: "Ziyaretlerinden Esinlendik"),
          ProductSliverGrid(apiUrl: ApiConfig.getProductsUrl(filter: 'inspired')),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(BuildContext context, String name, IconData iconData) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductsPage(title: name, footerIndex: 1),
          ),
        );
      },
      child: SizedBox(
        width: 80,
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(6),
              child: CircleAvatar(
                radius: 30,
                backgroundColor: Colors.green.shade100,
                child: Icon(iconData, color: Colors.green.shade700),
              ),
            ),
            Text(
              name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({required this.title, super.key});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      sliver: SliverToBoxAdapter(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(
              child: const Text("Tümünü Gör"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductsPage(title: title, footerIndex: 0),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ProductSliverGrid extends StatefulWidget {
  final String apiUrl;
  const ProductSliverGrid({super.key, required this.apiUrl});

  @override
  _ProductSliverGridState createState() => _ProductSliverGridState();
}

class _ProductSliverGridState extends State<ProductSliverGrid> {
  List products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse(widget.apiUrl)).timeout(
        Duration(milliseconds: ApiConfig.apiTimeout),
        onTimeout: () {
          if (ApiConfig.debugMode) {
            print('API çağrısı zaman aşımına uğradı: ${widget.apiUrl}');
          }
          throw Exception('Timeout');
        },
      );
      if (response.statusCode == 200) {
        setState(() {
          products = json.decode(response.body);
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        if (ApiConfig.debugMode) {
          print('API çağrısı hata verdi: ${response.statusCode}');
        }
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (ApiConfig.debugMode) {
        print('API çağrısı sırasında hata oluştu: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SliverToBoxAdapter(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (products.isEmpty) {
      return const SliverToBoxAdapter(
        child: Center(child: Text("Ürün bulunamadı")),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, idx) {
            final product = products[idx];
            return ModernProductItem(product: product, index: idx);
          },
          childCount: products.length,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.65,
        ),
      ),
    );
  }
}

class ModernProductItem extends StatefulWidget {
  final Map product;
  final int index;
  const ModernProductItem({required this.product, required this.index, super.key});

  @override
  _ModernProductItemState createState() => _ModernProductItemState();
}

class _ModernProductItemState extends State<ModernProductItem> {
  bool isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final productName = product['name'] ?? "Ürün Adı";
    final price = product['price'] != null ? (product['price'] as num).toDouble() : 0.0;
    final discountPrice = product['discountPrice'] != null
        ? (product['discountPrice'] as num).toDouble()
        : null;
    final images = product['images'] as List<dynamic>? ?? [];
    final imageUrl = images.isNotEmpty ? images[0] : null;

    final rating = product['rating'] != null ? (product['rating'] as num).toDouble() : 4.0;
    final reviewCount = product['reviewCount'] ?? 0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(productIndex: widget.index),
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
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      image: imageUrl != null
                          ? DecorationImage(
                              image: NetworkImage(imageUrl),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                  ),
                  if (discountPrice != null)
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
                    child: IconButton(
                      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: Colors.redAccent),
                      onPressed: () {
                        setState(() {
                          isFavorite = !isFavorite;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(6.0),
              child: Text(
                productName,
                style: const TextStyle(fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  Text(
                    '${price.toStringAsFixed(2)} ₺',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: discountPrice != null ? Colors.grey : Colors.black,
                      decoration: discountPrice != null
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  if (discountPrice != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Text(
                        '${discountPrice.toStringAsFixed(2)} ₺',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.star, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text(rating.toStringAsFixed(1)),
                  const SizedBox(width: 8),
                  Text('($reviewCount)'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
