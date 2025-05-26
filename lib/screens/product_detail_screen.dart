// lib/screens/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart'; // ApiConfig'in yolu
import 'cart_page.dart';

// Product Model (API yanıtınıza göre güncellendi)
class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String sellerName; // API'den seller username bilgisi alınacak
  final bool hasFastDelivery; // API'de doğrudan yok, sabit değer olarak kullanılıyor

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.sellerName,
    this.hasFastDelivery = true, // Sabit olarak true kabul edildi
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? 'Açıklama bulunamadı.',
      price: (json['price'] as num).toDouble(),
      imageUrl: json['images'] != null && (json['images'] as List).isNotEmpty
          ? (json['images'] as List<dynamic>)[0] as String
          : 'https://via.placeholder.com/500x500?text=Resim_Bulunamadi',
      sellerName: json['seller'] != null && json['seller']['username'] != null
          ? json['seller']['username'] as String
          : 'Bilinmeyen Satıcı', // Fallback değer
      hasFastDelivery: true, // İstediğiniz gibi sabit hızlı gönderi bilgisi
    );
  }
}

class ProductDetailScreen extends StatefulWidget {
  final String productId; // Ürün ID'si string olarak alınır
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool isFavorite = false;
  int quantity = 1;
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();

  final Color primaryColor = const Color(0xFFA5D6A7);
  final Color primaryDarkColor = const Color(0xFF81C784);

  Future<Product>? _productFuture;
  Product? _loadedProduct; // Yüklenen ürünü saklamak için yeni değişken
  
  // Yeni eklenen değişkenler
  bool isFavoriteLoading = false;
  bool isCartLoading = false;
  String? userId;

  @override
  void initState() {
    super.initState();
    _productFuture = _fetchProductDetails();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getString('userId');
      if (userId != null && _loadedProduct != null) {
        await _checkFavoriteStatus();
      }
    } catch (e) {
      if (ApiConfig.debugMode) {
        debugPrint('User ID yüklenemedi: $e');
      }
    }
  }

  Future<void> _checkFavoriteStatus() async {
    if (userId == null || _loadedProduct == null) return;

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/favorites/$userId/check/${_loadedProduct!.id}'),
      ).timeout(Duration(milliseconds: ApiConfig.apiTimeout));

      if (response.statusCode == 200) {
        setState(() {
          isFavorite = json.decode(response.body);
        });
      }
    } catch (e) {
      if (ApiConfig.debugMode) {
        debugPrint('Favori durumu kontrol edilemedi: $e');
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (isFavoriteLoading || userId == null || _loadedProduct == null) {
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
      isFavoriteLoading = true;
    });

    final String productId = _loadedProduct!.id;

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
          debugPrint('Favori işlemi başarısız: ${response.statusCode}');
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
        debugPrint('Favori işlemi hata: $e');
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
        isFavoriteLoading = false;
      });
    }
  }

  Future<void> _addToCart() async {
    if (isCartLoading || userId == null || _loadedProduct == null) {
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
      isCartLoading = true;
    });

    final String productId = _loadedProduct!.id;
    final String productName = _loadedProduct!.name;

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/cart/$userId'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'productId': productId,
          'quantity': quantity,
        }),
      ).timeout(Duration(milliseconds: ApiConfig.apiTimeout));

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$quantity adet $productName sepete eklendi!'),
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
          debugPrint('Sepete ekleme başarısız: ${response.statusCode}');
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
        debugPrint('Sepete ekleme hata: $e');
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
        isCartLoading = false;
      });
    }
  }

  Future<Product> _fetchProductDetails() async {
    try {
      final url = ApiConfig.getProductUrl(widget.productId);
      debugPrint('Fetching product details from: $url');
      final response = await http.get(Uri.parse(url));

      debugPrint('API Response Status Code: ${response.statusCode}');
      debugPrint('API Response Body: ${response.body}');
      debugPrint('Fetching product details from: $url');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final product = Product.fromJson(data);
        // Ürün başarıyla yüklendiğinde _loadedProduct değişkenine ata
        setState(() {
          _loadedProduct = product;
        });
        // Ürün yüklendikten sonra favori durumunu kontrol et
        if (userId != null) {
          await _checkFavoriteStatus();
        }
        return product;
      } else {
        throw Exception('Failed to load product details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching product details: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Ürün Detayı',
          style: TextStyle(color: Colors.black87, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: isFavoriteLoading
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
                    color: isFavorite ? Colors.red : Colors.black87,
                  ),
            onPressed: isFavoriteLoading ? null : _toggleFavorite,
          ),
          IconButton(
            icon: const Icon(Icons.share, color: Colors.black87),
            onPressed: () {
              // Paylaşım fonksiyonu burada olabilir
            },
          ),
        ],
      ),
      body: FutureBuilder<Product>(
        future: _productFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Hata: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final product = snapshot.data!;
            // _loadedProduct zaten _fetchProductDetails içinde set edildiği için burada tekrar set etmeye gerek yok.
            // Sadece UI'ı product nesnesiyle oluşturabiliriz.
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        itemCount: 1, // API'den tek bir image URL'si geldiği için 1
                        onPageChanged: (index) {
                          setState(() {
                            _currentImageIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          return Image.network(
                            product.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.network(
                                'https://via.placeholder.com/500x500?text=Resim_Bulunamadi', // Resim yüklenemezse yedek
                                fit: BoxFit.cover,
                              );
                            },
                          );
                        },
                      ),
                      Positioned(
                        bottom: 16,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            1, // Resim sayısı kadar nokta
                            (index) => Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _currentImageIndex == index
                                    ? primaryDarkColor
                                    : Colors.grey.withOpacity(0.4),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "₺${product.price.toStringAsFixed(2)}",
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Colors.grey.shade200),
                            bottom: BorderSide(color: Colors.grey.shade200),
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: primaryColor.withOpacity(0.3),
                              radius: 16,
                              child: Text(
                                product.sellerName.isNotEmpty ? product.sellerName[0].toUpperCase() : 'S',
                                style: TextStyle(
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Satıcı: ${product.sellerName}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                if (product.hasFastDelivery)
                                  Row(
                                    children: [
                                      Icon(Icons.check_circle,
                                          size: 14, color: Colors.green.shade700),
                                      const SizedBox(width: 4),
                                      const Text('Hızlı Gönderi',
                                          style: TextStyle(
                                              fontSize: 12, color: Colors.grey)),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildDetailCard(
                        'Ürün Açıklaması',
                        Text(
                          product.description,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            );
          } else {
            return const Center(child: Text('Ürün verisi bulunamadı.'));
          }
        },
      ),
      bottomNavigationBar: Container(
        height: 80,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 100,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    onTap: () {
                      if (quantity > 1) {
                        setState(() {
                          quantity--;
                        });
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Icon(Icons.remove, size: 16, color: Colors.grey.shade700),
                    ),
                  ),
                  Text(
                    '$quantity',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        quantity++;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Icon(Icons.add, size: 16, color: Colors.grey.shade700),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: isCartLoading ? null : _addToCart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCartLoading ? Colors.grey.shade400 : primaryDarkColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: isCartLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Sepete Ekle',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(String title, Widget content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }
}