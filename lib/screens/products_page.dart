import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'app_footer.dart';
import 'product_detail_screen.dart';
import 'search_page.dart';
import '../config/api_config.dart'; // ApiConfig'i import edin

class ProductsPage extends StatefulWidget {
  final String title;
  final int footerIndex;
  final String? categoryName; // Yeni: Kategori adını alacak parametre

  const ProductsPage({
    super.key,
    this.title = 'Tüm Ürünler',
    this.footerIndex = 1,
    this.categoryName, // Yeni: Kategori adını constructor'a ekleyin
  });

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final List<String> sortOptions = [
    'En Yeniler',
    'Fiyat (Artan)',
    'Fiyat (Azalan)',
    'Alfabetik (A-Z)',
    'Alfabetik (Z-A)',
    'En Çok Satanlar',
  ];

  String selectedSort = 'En Yeniler';
  bool isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> products = [];
  late List<Map<String, dynamic>> sortedProducts;
  final Set<int> favoriteProductIds = {}; // Backend'den gelen ID'lere göre tutulmalı
  bool isGridView = true;
  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      String url;
      if (widget.categoryName != null && widget.categoryName!.isNotEmpty) {
        // Eğer kategori adı varsa, kategoriye özel rotayı kullan
        url = '${ApiConfig.baseUrl}/products/category/${widget.categoryName}';
      } else {
        // Kategori adı yoksa tüm ürünleri çek
        url = '${ApiConfig.baseUrl}/products';
      }

      // Güvenli olmayan HTTPS bağlantısı için çözüm (Sadece test ve geliştirme ortamında kullanın!)
      // Gerçek bir uygulamada geçerli bir SSL sertifikası kullanmalısınız.
      final client = http.Client();
      final response = await client.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        products = data.map<Map<String, dynamic>>((item) {
          // Backend'den gelen veriye göre uyarlayın.
          // Ürün ID'sinin `_id` olarak gelmesi beklenir (MongoDB ObjectId).
          // Favori ID'lerini `int` yerine `String` olarak tutmak daha güvenli olabilir.
          return {
            'id': item['_id'], // Backend'den gelen MongoDB ID'sini kullan
            'name': item['name'],
            'price': (item['price'] as num).toDouble(),
            'discountPrice': item['discountPrice'] != null ? (item['discountPrice'] as num).toDouble() : null,
            // Backend'den gelen resimler genellikle bir liste olduğu için
            // burada listenin ilk elemanını alıyoruz veya bir varsayılan resim gösteriyoruz.
            'image': (item['images'] != null && (item['images'] as List).isNotEmpty) ? item['images'][0] : 'https://via.placeholder.com/150', // Varsayılan resim URL'si
            'rating': item['rating'] != null ? (item['rating'] as num).toDouble() : 0.0, // Backend'de rating alanı yoksa 0.0 olabilir
            'reviewCount': item['reviewCount'] ?? 0, // Backend'de reviewCount alanı yoksa 0 olabilir
          };
        }).toList();

        sortedProducts = List.from(products);
        _applySorting();
      } else {
        errorMessage = 'Ürünler alınırken hata oluştu: ${response.statusCode}. Yanıt: ${response.body}';
      }
    } catch (e) {
      errorMessage = 'Ürünler alınırken hata oluştu: $e';
    } finally {
       // client.close(); // HttpClient'ı kapatın (sadece eğer kendiniz yönetiyorsanız)
    }

    setState(() {
      isLoading = false;
    });
  }

  void _applySorting() {
    sortedProducts.sort((a, b) {
      switch (selectedSort) {
        case 'Fiyat (Artan)':
          return a['price'].compareTo(b['price']);
        case 'Fiyat (Azalan)':
          return b['price'].compareTo(a['price']);
        case 'Alfabetik (A-Z)':
          return a['name'].compareTo(b['name']);
        case 'Alfabetik (Z-A)':
          return b['name'].compareTo(a['name']);
        case 'En Çok Satanlar':
          // 'reviewCount' alanı backend'den gelmiyorsa bu sıralama çalışmayabilir.
          // Varsayılan olarak 0 geldiği için, her zaman 0.compareTo(0) olacaktır.
          return b['reviewCount'].compareTo(a['reviewCount']);
        case 'En Yeniler':
        default:
          // 'id' yerine MongoDB'deki _id alanı varsa (String)
          // veya ürünlerin oluşturulma zamanına göre sıralanabilir.
          // Eğer _id bir ObjectID ise String olarak karşılaştırılabilir.
          // En yeniler için 'createdAt' gibi bir zaman damgası alanı idealdir.
          // Varsayılan olarak şimdilik 'id' (MongoDB _id'si) kullanılabilir.
          return b['id'].compareTo(a['id']);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Ara...',
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search, color: Colors.black),
                    onPressed: () {
                      if (_searchController.text.isNotEmpty) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SearchPage(query: _searchController.text),
                          ),
                        );
                      }
                    },
                  ),
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SearchPage(query: value),
                      ),
                    );
                  }
                },
              )
            : Text(
                widget.title, // Burası artık constructor'dan gelen title'ı kullanır
                style: const TextStyle(color: Colors.black),
              ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (isSearching) {
              setState(() {
                isSearching = false;
                _searchController.clear();
              });
            } else {
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          IconButton(
            icon: Icon(
              isGridView ? Icons.list : Icons.grid_view,
              color: Colors.black,
            ),
            onPressed: () {
              setState(() {
                isGridView = !isGridView;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {
              setState(() {
                isSearching = true;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Sıralama seçenekleri
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                PopupMenuButton<String>(
                  initialValue: selectedSort,
                  onSelected: (String newValue) {
                    setState(() {
                      selectedSort = newValue;
                      _applySorting();
                    });
                  },
                  itemBuilder: (BuildContext context) {
                    return sortOptions
                        .map<PopupMenuItem<String>>((String value) {
                      return PopupMenuItem<String>(
                        value: value,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(value),
                            if (selectedSort == value)
                              const Icon(Icons.check, color: Colors.green),
                          ],
                        ),
                      );
                    }).toList();
                  },
                  child: Row(
                    children: [
                      const Text(
                        'Sırala: ',
                        style: TextStyle(color: Colors.black),
                      ),
                      Text(
                        selectedSort,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: Colors.black),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(errorMessage!, textAlign: TextAlign.center),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: _fetchProducts,
                              child: const Text('Tekrar Dene'),
                            ),
                          ],
                        ),
                      )
                    : sortedProducts.isEmpty
                        ? const Center(child: Text('Ürün bulunamadı.'))
                        : isGridView
                            ? buildGridView()
                            : buildListView(),
          ),
        ],
      ),
      bottomNavigationBar: AppFooter(
        currentIndex: widget.footerIndex,
        onTabChanged: (index) {
          // Bu kısım, alt menüye basıldığında ne yapılacağını belirler.
          // Mevcut sayfadan farklı bir index ise geri gidilmesini sağlar.
          // Eğer ana navigasyonunuz buysa ve farklı sayfalara yönlenecekseniz,
          // burayı push replacement ile değiştirebilirsiniz.
          if (index != widget.footerIndex) {
            Navigator.pop(context); // Basitçe geri dönmek için
          }
        },
      ),
    );
  }

  Widget buildGridView() {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: sortedProducts.length,
      itemBuilder: (context, index) {
        final product = sortedProducts[index];
        return buildProductCard(product);
      },
    );
  }

  Widget buildListView() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: sortedProducts.length,
      itemBuilder: (context, index) {
        final product = sortedProducts[index];
        return buildProductListTile(product);
      },
    );
  }

  Widget buildProductCard(Map<String, dynamic> product) {
    // MongoDB _id'si string olduğu için favoriteProductIds Set'ini de String yapmalıyız
    final bool isFavorite = favoriteProductIds.contains(product['id']);
    final double rating = product['rating'] ?? 0.0;
    final String imageUrl = product['image'] ?? 'https://via.placeholder.com/150'; // Null güvenliği

    return GestureDetector(
      onTap: () {
        // ProductDetailScreen, productIndex yerine doğrudan product nesnesini alabilir.
        // Bu daha iyi bir pratik olacaktır.
        // Navigator.push(context, MaterialPageRoute(
        //     builder: (context) => ProductDetailScreen(productIndex: product['id'] - 1)));
        // Veya product['id'] MongoDB _id'si ise, backend'den detay çekmek için onu kullanabilirsiniz.
        print('Ürün detayına git: ${product['name']}');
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
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          if (isFavorite) {
                            favoriteProductIds.remove(product['id']);
                          } else {
                            favoriteProductIds.add(product['id']);
                          }
                        });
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
                  if (product['discountPrice'] != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        "${product['discountPrice']?.toStringAsFixed(2) ?? '0.00'} TL", // Null güvenliği ve formatlama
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
                        "${product['price']?.toStringAsFixed(2) ?? '0.00'} TL", // Null güvenliği ve formatlama
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_outlined),
                        onPressed: () {
                          // Sepete ekleme işlemi buraya
                        },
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

  Widget buildProductListTile(Map<String, dynamic> product) {
    final bool isFavorite = favoriteProductIds.contains(product['id']);
    final double rating = product['rating'] ?? 0.0;
    final String imageUrl = product['image'] ?? 'https://via.placeholder.com/150'; // Null güvenliği

    return ListTile(
      onTap: () {
        print('Ürün detayına git: ${product['name']}');
      },
      leading: Image.network(
        imageUrl,
        width: 80,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Image.asset('assets/placeholder.png', width: 80, fit: BoxFit.cover); // assets klasörünüze eklemelisiniz
        },
      ),
      title: Text(
        product['name'],
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                "(${product['reviewCount']})",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (product['discountPrice'] != null)
            Text(
              "${product['discountPrice']?.toStringAsFixed(2) ?? '0.00'} TL",
              style: TextStyle(
                decoration: TextDecoration.lineThrough,
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          Text(
            "${product['price']?.toStringAsFixed(2) ?? '0.00'} TL",
            style: TextStyle(
              color: Colors.red.shade700,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
      trailing: IconButton(
        icon: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: isFavorite ? Colors.red : Colors.black54,
        ),
        onPressed: () {
          setState(() {
            if (isFavorite) {
              favoriteProductIds.remove(product['id']);
            } else {
              favoriteProductIds.add(product['id']);
            }
          });
        },
      ),
    );
  }
}