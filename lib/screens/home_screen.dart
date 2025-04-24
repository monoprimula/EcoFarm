import 'package:flutter/material.dart';
import 'category_page.dart';
import 'search_page.dart'; // SearchPage sınıfını buraya ekliyoruz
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
                            builder: (_) => SearchPage(query: value), // SearchPage'e yönlendiriyoruz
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
          const ProductSliverGrid(),
          const SectionTitle(title: "Sana Özel Ürünler"),
          const ProductSliverGrid(offset: 5),
          const SectionTitle(title: "Ziyaretlerinden Esinlendik"),
          const ProductSliverGrid(offset: 10),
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

class ProductSliverGrid extends StatelessWidget {
  final int offset;
  const ProductSliverGrid({super.key, this.offset = 0});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, idx) => ModernProductItem(index: idx + offset),
          childCount: 4,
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
  final int index;
  const ModernProductItem({required this.index, super.key});

  @override
  _ModernProductItemState createState() => _ModernProductItemState();
}

class _ModernProductItemState extends State<ModernProductItem> {
  bool isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final List<String> productNames = [
      "Organik Domates", "Premium Patates", "Taze Soğan", "Yeşil Elma",
      "Yerli Çilek", "Organik Havuç", "Kıvırcık Marul", "Beyaz Lahana",
      "Yeşil Biber", "Sarı Limon", "Yerli Muz", "Taze Ispanak",
      "Kırmızı Elma", "Yerli Portakal", "Siyah Üzüm"
    ];
    final List<double> prices = [
      14.99, 12.99, 9.99, 11.99,
      29.99, 8.99, 7.99, 10.99,
      15.99, 19.99, 24.99, 13.99,
      16.99, 11.99, 22.99
    ];
    final List<double> ratings = [
      4.0, 4.0, 4.5, 3.5,
      5.0, 3.5, 4.0, 3.0,
      4.5, 4.0, 4.5, 3.0,
      4.0, 3.5, 4.5
    ];
    final List<int> reviewCounts = [
      483, 142, 256, 178,
      89, 203, 122, 74,
      168, 221, 95, 135,
      287, 175, 93
    ];
    final int index = widget.index;
    final productName = index < productNames.length ? productNames[index] : "Ürün Adı";
    final price = index < prices.length ? prices[index] : 59.90;
    final rating = index < ratings.length ? ratings[index] : 4.0;
    final reviewCount = index < reviewCounts.length ? reviewCounts[index] : 0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ProductDetailScreen(productIndex: index)),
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
                        top: Radius.circular(12)
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          isFavorite = !isFavorite;
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isFavorite
                                ? "Favorilere eklendi"
                                : "Favorilerden çıkarıldı"),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.black54,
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
                          return const Icon(Icons.star, color: Colors.amber, size: 16);
                        } else if (i < rating.ceil() && rating % 1 != 0) {
                          return const Icon(Icons.star_half, color: Colors.amber, size: 16);
                        } else {
                          return const Icon(Icons.star_border, color: Colors.amber, size: 16);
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${price.toStringAsFixed(2)} TL",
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