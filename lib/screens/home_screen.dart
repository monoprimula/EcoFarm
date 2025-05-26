import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import 'category_page.dart';
import 'search_page.dart';
import 'product_detail_screen.dart';
import 'app_footer.dart';
import 'products_page.dart';
import 'cart_page.dart';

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
            expandedHeight: 135, // 180'den 135'e düşürüldü (%25 azalma)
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
                  _buildCategoryItem(context, "Tohumlar", Icons.spa, "6833ab003b6c1099bf414986"),
                  _buildCategoryItem(context, "Gübreler", Icons.eco, "6833ab673b6c1099bf41499d"),
                  _buildCategoryItem(context, "Tarım\nAletleri", Icons.agriculture, "6833abc63b6c1099bf4149af"),
                  _buildCategoryItem(context, "Sulama\nEkipmanları", Icons.water, "6833ac1b3b6c1099bf4149c1"),
                  _buildCategoryItem(context, "Organik\nÜrünler", Icons.local_florist, "6833ac6c3b6c1099bf414a00"),
                ],
              ),
            ),
          ),
          // Yeni eklenen resim galerisi
          const ImageGallerySection(),
          const SectionTitle(title: "Popüler Ürünler"),
          ProductSliverGrid(apiUrl: ApiConfig.getProductsUrl(sort: 'popularity'), maxProducts: 4),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(BuildContext context, String name, IconData iconData, String categoryId) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductsPage(
              title: name, 
              categoryId: categoryId,
              footerIndex: 1
            ),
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

// Yeni eklenen resim galerisi widget'ı
class ImageGallerySection extends StatelessWidget {
  const ImageGallerySection({super.key});

  @override
  Widget build(BuildContext context) {
    // Örnek resim URL'leri - gerçek uygulamada API'den alınabilir
    final List<String> imageUrls = [
      'https://images.unsplash.com/photo-1464226184884-fa280b87c399?w=400&h=200&fit=crop',
      'https://images.unsplash.com/photo-1500937386664-56d1dfef3854?w=400&h=200&fit=crop',
      'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=400&h=200&fit=crop',
    ];

    return SliverPadding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Öne Çıkan Görseller",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 160,
              child: PageView.builder(
                controller: PageController(viewportFraction: 0.85),
                itemCount: imageUrls.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        children: [
                          Image.network(
                            imageUrls[index],
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade300,
                                child: const Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                    size: 50,
                                  ),
                                ),
                              );
                            },
                          ),
                          // Gradient overlay
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.3),
                                ],
                              ),
                            ),
                          ),
                          // Resim numarası göstergesi
                          Positioned(
                            bottom: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${index + 1}/${imageUrls.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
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
  final int? maxProducts;
  const ProductSliverGrid({super.key, required this.apiUrl, this.maxProducts});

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
        List fetchedProducts = json.decode(response.body);
        setState(() {
          // Eğer maxProducts belirtilmişse, listeyi sınırla
          products = widget.maxProducts != null 
              ? fetchedProducts.take(widget.maxProducts!).toList()
              : fetchedProducts;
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
  bool isLoading = false;
  bool isAddingToCart = false;
  String? userId;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getString('userId');
      if (userId != null) {
        await checkFavoriteStatus();
      }
    } catch (e) {
      if (ApiConfig.debugMode) {
        print('User ID yüklenemedi: $e');
      }
    }
  }

  Future<void> checkFavoriteStatus() async {
    if (userId == null) return;

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/favorites/$userId/check/${widget.product['_id']}'),
      ).timeout(Duration(milliseconds: ApiConfig.apiTimeout));

      if (response.statusCode == 200) {
        setState(() {
          isFavorite = json.decode(response.body);
        });
      }
    } catch (e) {
      if (ApiConfig.debugMode) {
        print('Favori durumu kontrol edilemedi: $e');
      }
    }
  }

  Future<void> toggleFavorite() async {
    if (isLoading || userId == null) return;

    setState(() {
      isLoading = true;
    });

    final String productId = widget.product['_id'];

    try {
      http.Response response;

      if (isFavorite) {
        response = await http.delete(
          Uri.parse('${ApiConfig.baseUrl}/favorites/$userId/$productId'),
        ).timeout(Duration(milliseconds: ApiConfig.apiTimeout));
      } else {
        response = await http.post(
          Uri.parse('${ApiConfig.baseUrl}/favorites/$userId/$productId'),
        ).timeout(Duration(milliseconds: ApiConfig.apiTimeout));
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          isFavorite = !isFavorite;
        });

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isFavorite ? 'Favorilere eklendi' : 'Favorilerden çıkarıldı'),
              duration: const Duration(seconds: 2),
              backgroundColor: isFavorite ? Colors.green : Colors.orange,
            ),
          );
        }
      } else {
        if (ApiConfig.debugMode) {
          print('Favori işlemi başarısız: ${response.statusCode}');
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('İşlem başarısız oldu'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (ApiConfig.debugMode) {
        print('Favori işlemi hata: $e');
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bağlantı hatası oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> addToCart() async {
    if (isAddingToCart || userId == null) {
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Giriş yapmanız gerekiyor'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    setState(() {
      isAddingToCart = true;
    });

    final String productId = widget.product['_id'];
    final String productName = widget.product['name'] ?? 'Ürün';

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/cart/$userId'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'productId': productId,
          'quantity': 1,
        }),
      ).timeout(Duration(milliseconds: ApiConfig.apiTimeout));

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
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartPage()),
                  );
                },
              ),
            ),
          );
        }
      } else {
        if (ApiConfig.debugMode) {
          print('Sepete ekleme başarısız: ${response.statusCode}');
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sepete eklenirken hata oluştu'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (ApiConfig.debugMode) {
        print('Sepete ekleme hata: $e');
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bağlantı hatası oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        isAddingToCart = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final productName = product['name'] ?? "Ürün Adı";
    final price = product['price'] != null ? (product['price'] as num).toDouble() : 0.0;
    final discountPrice = product['discountPrice'] != null
        ? (product['discountPrice'] as num).toDouble()
        : null;
    final images = product['images'] as List<dynamic>? ?? [];
    final imageUrl = images.isNotEmpty ? images[0] : 'https://via.placeholder.com/150';

    final rating = product['rating'] != null ? (product['rating'] as num).toDouble() : 4.0;
    final reviewCount = product['reviewCount'] ?? 0;
    final bool hasDiscount = discountPrice != null && discountPrice < price;

    return GestureDetector(
      onTap: () {
        if (product['_id'] == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ürün ID bulunamadı.'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
        debugPrint('Navigating to ProductDetailScreen with productId: ${product['_id']}');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(
              productId: product['_id'].toString(),
            ),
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
                      image: DecorationImage(
                        image: NetworkImage(imageUrl),
                        fit: BoxFit.cover,
                        onError: (exception, stackTrace) {
                          // Hata yönetimi için placeholder gösterebilir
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
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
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
                        icon: isLoading
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                          ),
                        )
                            : Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: Colors.redAccent,
                          size: 20,
                        ),
                        onPressed: isLoading ? null : toggleFavorite,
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
                    productName,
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
                          return const Icon(Icons.star, color: Colors.amber, size: 14);
                        } else if (i < rating.ceil() && rating % 1 != 0) {
                          return const Icon(Icons.star_half, color: Colors.amber, size: 14);
                        } else {
                          return const Icon(Icons.star_border, color: Colors.amber, size: 14);
                        }
                      }),
                      const SizedBox(width: 4),
                      Text(
                        "($reviewCount)",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (hasDiscount)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        "${price.toStringAsFixed(2)} ₺",
                        style: TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey.shade600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${(discountPrice ?? price).toStringAsFixed(2)} ₺",
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      GestureDetector(
                        onTap: isAddingToCart ? null : addToCart,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: isAddingToCart ? Colors.grey.shade300 : Colors.green.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: isAddingToCart
                              ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                            ),
                          )
                              : Icon(
                            Icons.shopping_cart_outlined,
                            color: Colors.green.shade700,
                            size: 18,
                          ),
                        ),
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