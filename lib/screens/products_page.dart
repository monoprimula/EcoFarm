import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'app_footer.dart';
import 'product_detail_screen.dart';
import 'search_page.dart';
import '../config/api_config.dart';
import '../services/user_service.dart';

class ProductsPage extends StatefulWidget {
  final String title;
  final int footerIndex;
  final String? categoryId;

  const ProductsPage({
    super.key,
    this.title = 'Tüm Ürünler',
    this.footerIndex = 1,
    this.categoryId,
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
  final Set<String> favoriteProductIds = {};
  final Map<String, bool> favoriteLoadingStates = {};
  final Map<String, bool> cartLoadingStates = {};
  bool isGridView = true;
  bool isLoading = false;
  String? errorMessage;
  String? userId;

  @override
  void initState() {
    super.initState();
    _loadUserId();
    _fetchProducts();
  }

  Future<void> _loadUserId() async {
    try {
      userId = await UserService.getUserId();
      if (ApiConfig.debugMode) {
        print('User ID loaded: $userId');
      }
    } catch (e) {
      if (ApiConfig.debugMode) {
        print('User ID yüklenemedi: $e');
      }
    }
  }

  Future<void> _fetchProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      String url;
      if (widget.categoryId != null && widget.categoryId!.isNotEmpty) {
        url = '${ApiConfig.baseUrl}/categories/${widget.categoryId}/products';
      } else {
        url = '${ApiConfig.baseUrl}/products';
      }

      final client = http.Client();
      final response = await client.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        products = data.map<Map<String, dynamic>>((item) {
          return {
            'id': item['_id'],
            'name': item['name'],
            'price': (item['price'] as num).toDouble(),
            'discountPrice': item['discountPrice'] != null ? (item['discountPrice'] as num).toDouble() : null,
            'image': (item['images'] != null && (item['images'] as List).isNotEmpty) 
                ? item['images'][0] 
                : 'https://via.placeholder.com/150',
            'rating': item['rating'] != null ? (item['rating'] as num).toDouble() : 0.0,
            'reviewCount': item['reviewCount'] ?? 0,
            'description': item['description'] ?? '',
            'category': item['category'] ?? '',
            'stock': item['stock'] ?? 0,
            'images': item['images'] ?? [],
          };
        }).toList();

        sortedProducts = List.from(products);
        _applySorting();
        
        // Ürünler yüklendikten sonra favori durumlarını kontrol et
        if (userId != null) {
          await _checkAllFavoriteStatuses();
        }
      } else {
        errorMessage = 'Ürünler alınırken hata oluştu: ${response.statusCode}. Yanıt: ${response.body}';
      }
    } catch (e) {
      errorMessage = 'Ürünler alınırken hata oluştu: $e';
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> _checkAllFavoriteStatuses() async {
    if (userId == null || products.isEmpty) return;

    try {
      // Tüm ürünlerin favori durumlarını toplu olarak kontrol et
      for (var product in products) {
        final productId = product['id'];
        final response = await http.get(
          Uri.parse('${ApiConfig.baseUrl}/favorites/$userId/check/$productId')
        ).timeout(
          Duration(milliseconds: ApiConfig.apiTimeout),
        );
        
        if (response.statusCode == 200) {
          final bool isFavorite = json.decode(response.body);
          if (isFavorite) {
            favoriteProductIds.add(productId);
          }
        }
      }
      
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      if (ApiConfig.debugMode) {
        print('Favori durumları kontrol edilemedi: $e');
      }
    }
  }

  Future<void> _toggleFavorite(String productId, String productName) async {
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Favorilere eklemek için giriş yapmalısınız'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Loading durumunu başlat
    setState(() {
      favoriteLoadingStates[productId] = true;
    });

    final bool isFavorite = favoriteProductIds.contains(productId);

    try {
      http.Response response;
      
      if (isFavorite) {
        // Favorilerden çıkar
        response = await http.delete(
          Uri.parse('${ApiConfig.baseUrl}/favorites/$userId/$productId')
        ).timeout(
          Duration(milliseconds: ApiConfig.apiTimeout),
        );
      } else {
        // Favorilere ekle
        response = await http.post(
          Uri.parse('${ApiConfig.baseUrl}/favorites/$userId/$productId')
        ).timeout(
          Duration(milliseconds: ApiConfig.apiTimeout),
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          if (isFavorite) {
            favoriteProductIds.remove(productId);
          } else {
            favoriteProductIds.add(productId);
          }
        });

        // Başarılı mesajı göster
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isFavorite 
                  ? '$productName favorilerden çıkarıldı' 
                  : '$productName favorilere eklendi'
              ),
              duration: const Duration(seconds: 2),
              backgroundColor: isFavorite ? Colors.orange : Colors.green,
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
      // Loading durumunu bitir
      setState(() {
        favoriteLoadingStates[productId] = false;
      });
    }
  }

  Future<void> _addToCart(String productId, String productName) async {
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sepete eklemek için giriş yapmalısınız'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Loading durumunu başlat
    setState(() {
      cartLoadingStates[productId] = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.cartEndpoint}/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'productId': productId,
          'quantity': 1,
        }),
      ).timeout(
        Duration(milliseconds: ApiConfig.apiTimeout),
      );

      print('Sepete ekleme Status: ${response.statusCode}');
      print('Sepete ekleme Body: ${response.body}');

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
                  // Sepet sayfasına yönlendirme
                  Navigator.pushNamed(context, '/cart');
                },
              ),
            ),
          );
        }
      } else {
        String errorMsg = 'Ürün sepete eklenemedi';
        
        try {
          final errorResponse = json.decode(response.body);
          if (errorResponse['message'] != null) {
            errorMsg = errorResponse['message'];
          }
        } catch (e) {
          // JSON parse hatası - varsayılan mesajı kullan
        }

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }

        if (ApiConfig.debugMode) {
          print('Sepete ekleme başarısız: ${response.statusCode} - ${response.body}');
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bağlantı hatası oluştu'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }

      if (ApiConfig.debugMode) {
        print('Sepete ekleme hata: $e');
      }
    } finally {
      // Loading durumunu bitir
      setState(() {
        cartLoadingStates[productId] = false;
      });
    }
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
          return b['reviewCount'].compareTo(a['reviewCount']);
        case 'En Yeniler':
        default:
          return b['id'].compareTo(a['id']);
      }
    });
  }

  void _showFilterDialog() {
    // Gelecekte filtre seçenekleri burada gösterilecek
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Filtrele'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Filtre seçenekleri yakında eklenecek...'),
              SizedBox(height: 16),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tamam'),
            ),
          ],
        );
      },
    );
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
                widget.title,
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Filtre Butonu
                InkWell(
                  onTap: _showFilterDialog,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.filter_list, color: Colors.grey.shade700, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          'Filtrele',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Sıralama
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
          if (index != widget.footerIndex) {
            Navigator.pop(context);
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
    final bool isFavorite = favoriteProductIds.contains(product['id']);
    final bool isLoadingFavorite = favoriteLoadingStates[product['id']] ?? false;
    final bool isLoadingCart = cartLoadingStates[product['id']] ?? false;
    final double rating = product['rating'] ?? 0.0;
    final String imageUrl = product['image'] ?? 'https://via.placeholder.com/150';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(
              productIndex: sortedProducts.indexOf(product),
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
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12)),
                      image: DecorationImage(
                        image: NetworkImage(imageUrl),
                        fit: BoxFit.cover,
                        onError: (exception, stackTrace) {
                          // Hata yönetimi
                        },
                      ),
                    ),
                  ),
                  if (product['discountPrice'] != null)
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
                        icon: isLoadingFavorite 
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                              )
                            )
                          : Icon(
                              isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: Colors.redAccent,
                              size: 22,
                            ),
                        onPressed: isLoadingFavorite 
                          ? null 
                          : () => _toggleFavorite(product['id'], product['name']),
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
                        "${product['price']?.toStringAsFixed(2) ?? '0.00'} TL",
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
                        "${(product['discountPrice'] ?? product['price'])?.toStringAsFixed(2) ?? '0.00'} TL",
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        icon: isLoadingCart
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                              ),
                            )
                          : const Icon(Icons.shopping_cart_outlined),
                        onPressed: isLoadingCart 
                          ? null 
                          : () => _addToCart(product['id'], product['name']),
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
    final bool isLoadingFavorite = favoriteLoadingStates[product['id']] ?? false;
    final bool isLoadingCart = cartLoadingStates[product['id']] ?? false;
    final double rating = product['rating'] ?? 0.0;
    final String imageUrl = product['image'] ?? 'https://via.placeholder.com/150';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailScreen(
                productIndex: sortedProducts.indexOf(product),
              ),
            ),
          );
        },
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            imageUrl,
            width: 80,
            height: 80,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 80,
                height: 80,
                color: Colors.grey.shade200,
                child: const Icon(Icons.image_not_supported),
              );
            },
          ),
        ),
        title: Text(
          product['name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                "${product['price']?.toStringAsFixed(2) ?? '0.00'} TL",
                style: TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            Text(
              "${(product['discountPrice'] ?? product['price'])?.toStringAsFixed(2) ?? '0.00'} TL",
              style: TextStyle(
                color: Colors.red.shade700,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                // Sepete Ekle Butonu
                ElevatedButton.icon(
                  onPressed: isLoadingCart 
                    ? null 
                    : () => _addToCart(product['id'], product['name']),
                  icon: isLoadingCart
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.shopping_cart_outlined, size: 18),
                  label: Text(isLoadingCart ? 'Ekleniyor...' : 'Sepete Ekle'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA5D6A7),
                    foregroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: const Size(0, 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Favori Butonu
                IconButton(
                  icon: isLoadingFavorite 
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
                        color: isFavorite ? Colors.redAccent : Colors.black54,
                      ),
                  onPressed: isLoadingFavorite 
                    ? null 
                    : () => _toggleFavorite(product['id'], product['name']),
                ),
              ],
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }
}