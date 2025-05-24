import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/user_service.dart';
import '../config/api_config.dart';
import 'app_footer.dart';
import 'home_screen.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<dynamic> _items = [];
  String? userId;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    loadUserIdAndFetchCart();
  }

  Future<void> loadUserIdAndFetchCart() async {
    if (!mounted) return;

    setState(() => _loading = true);

    try {
      userId = await UserService.getUserId();
      print("Kullanıcı ID (loadUserIdAndFetchCart): $userId");

      if (userId != null && mounted) {
        await fetchCartItems();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kullanıcı ID bulunamadı. Lütfen giriş yapın.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kullanıcı ID yüklenirken hata oluştu: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> fetchCartItems() async {
    if (userId == null) {
      print("Kullanıcı ID null, sepet verisi çekilemiyor.");
      if (mounted) setState(() => _loading = false);
      return;
    }

    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.cartEndpoint}/$userId'),
        headers: {'Content-Type': 'application/json'},
      );
      
      print("Sepet GET Status: ${res.statusCode}");
      print("Sepet GET Body: ${res.body}");

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        print("Decode Edilmiş Sepet Verisi: $data");
        
        if (mounted) {
          setState(() {
            // Backend'den gelen data'nın List olduğundan emin olun
            _items = data is List ? data : [];
            _loading = false;
          });
        }
      } else if (res.statusCode == 404) {
        // Sepet bulunamadı durumu - normal durum
        if (mounted) {
          setState(() {
            _items = [];
            _loading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() => _loading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Sepet verisi alınamadı: ${res.statusCode}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print("fetchCartItems Error: $e");
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ağ bağlantısı hatası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> updateQuantity(String productId, int newQuantity) async {
    if (userId == null) {
      _showErrorMessage('Kullanıcı bulunamadı.');
      return;
    }

    // Miktar 0 ise ürünü sil
    if (newQuantity <= 0) {
      await removeItem(productId);
      return;
    }

    // Optimistic update - UI'yi hemen güncelle
    setState(() {
      final itemIndex = _items.indexWhere((item) => 
        item['productId']?['_id'] == productId);
      if (itemIndex != -1) {
        _items[itemIndex]['quantity'] = newQuantity;
      }
    });

    try {
      final res = await http.put(
        Uri.parse('${ApiConfig.cartEndpoint}/$userId/$productId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'quantity': newQuantity}),
      );
      
      print("Miktar Güncelleme Status ($productId): ${res.statusCode}");

      if (res.statusCode == 200) {
        // Başarılı - optimistic update zaten yapıldı
        print("Miktar başarıyla güncellendi");
      } else {
        // Hata durumunda eski veriyi geri yükle
        await fetchCartItems();
        _showErrorMessage('Miktar güncellenemedi: ${res.statusCode}');
      }
    } catch (e) {
      // Hata durumunda eski veriyi geri yükle
      await fetchCartItems();
      _showErrorMessage('Ağ hatası: $e');
    }
  }

  Future<void> removeItem(String productId) async {
    if (userId == null) {
      _showErrorMessage('Kullanıcı bulunamadı.');
      return;
    }

    // Onay dialogu göster
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Ürünü Sil'),
          content: const Text('Bu ürünü sepetinizden çıkarmak istediğinizden emin misiniz?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('İptal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Sil'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    // Optimistic update - UI'den hemen kaldır
    final removedItem = _items.firstWhere(
      (item) => item['productId']?['_id'] == productId,
      orElse: () => null,
    );
    
    if (removedItem != null) {
      setState(() {
        _items.removeWhere((item) => item['productId']?['_id'] == productId);
      });
    }

    try {
      final res = await http.delete(
        Uri.parse('${ApiConfig.cartEndpoint}/$userId/$productId'),
        headers: {'Content-Type': 'application/json'},
      );
      
      print("Ürün Silme Status ($productId): ${res.statusCode}");

      if (res.statusCode == 200) {
        _showSuccessMessage('Ürün sepetten çıkarıldı');
      } else {
        // Hata durumunda ürünü geri ekle
        if (removedItem != null && mounted) {
          setState(() {
            _items.add(removedItem);
          });
        }
        _showErrorMessage('Ürün silinemedi: ${res.statusCode}');
      }
    } catch (e) {
      // Hata durumunda ürünü geri ekle
      if (removedItem != null && mounted) {
        setState(() {
          _items.add(removedItem);
        });
      }
      _showErrorMessage('Ağ hatası: $e');
    }
  }

  Future<void> placeOrderAndClearCart() async {
    if (userId == null) {
      _showErrorMessage('Sipariş oluşturmak için lütfen giriş yapın.');
      return;
    }

    if (_items.isEmpty) {
      _showErrorMessage('Sepetiniz boş, sipariş oluşturulamaz.');
      return;
    }

    // Sipariş onayı dialogu
    final bool? shouldOrder = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Siparişi Onayla'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Siparişinizi onaylamak istediğinizden emin misiniz?'),
              const SizedBox(height: 12),
              Text(
                'Toplam: ${totalPrice.toStringAsFixed(2)} TL',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFA5D6A7),
              ),
              child: const Text('Onayla', style: TextStyle(color: Colors.black87)),
            ),
          ],
        );
      },
    );

    if (shouldOrder != true) return;

    setState(() => _loading = true);

    try {
      final itemsToOrder = List.from(_items);
      bool allItemsRemovedSuccessfully = true;

      // Sipariş detaylarını loglayalım (gerçek uygulamada sipariş API'sine gönderilir)
      print("Sipariş Detayları:");
      for (var item in itemsToOrder) {
        final product = item['productId'];
        print("- ${product['name']}: ${item['quantity']} adet, ${product['price']} TL");
      }
      print("Toplam: ${totalPrice.toStringAsFixed(2)} TL");

      // Sepetteki tüm ürünleri sil
      for (var item in itemsToOrder) {
        final productId = item['productId']?['_id'];
        if (productId != null) {
          try {
            final res = await http.delete(
              Uri.parse('${ApiConfig.cartEndpoint}/$userId/$productId'),
              headers: {'Content-Type': 'application/json'},
            );
            if (res.statusCode != 200) {
              allItemsRemovedSuccessfully = false;
              print('Ürün silinirken hata oluştu: $productId, Status: ${res.statusCode}');
            }
          } catch (e) {
            allItemsRemovedSuccessfully = false;
            print('Ürün silinirken ağ hatası oluştu: $productId, Hata: $e');
          }
        }
      }

      if (mounted) {
        if (allItemsRemovedSuccessfully) {
          _showSuccessMessage('Siparişiniz başarıyla alındı! Sepetiniz temizlendi.');
          setState(() {
            _items = [];
            _loading = false;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Siparişiniz alındı ancak bazı ürünler sepetten kaldırılamadı.'),
              backgroundColor: Colors.orange,
            ),
          );
          await fetchCartItems();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sipariş oluşturulurken genel bir hata oluştu: $e')),
        );
        setState(() => _loading = false);
      }
    }
  }

  double get totalPrice {
    return _items.fold<double>(
      0,
      (sum, item) {
        final product = item['productId'];
        if (product != null) {
          final price = (product['price'] ?? 0.0).toDouble();
          final quantity = (item['quantity'] ?? 1).toInt();
          return sum + (price * quantity);
        }
        return sum;
      },
    );
  }

  // Yardımcı metodlar
  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showSuccessMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildEmptyCartView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 120, color: Colors.grey[400]),
          const SizedBox(height: 20),
          const Text(
            'Sepetinizde ürün bulunmamaktadır.',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          const Text(
            'Ürünleri keşfetmek için alışverişe başlayın.',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              print("Alışverişe başla butonu tıklandı");
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFA5D6A7),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text(
              'Alışverişe Başla',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Sepetim'),
          backgroundColor: const Color(0xFFA5D6A7),
          automaticallyImplyLeading: false,
        ),
        body: const Center(child: CircularProgressIndicator()),
        bottomNavigationBar: AppFooter(currentIndex: 3, onTabChanged: (_) {}),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sepetim'),
        backgroundColor: const Color(0xFFA5D6A7),
        automaticallyImplyLeading: false,
      ),
      body: _items.isEmpty ? _buildEmptyCartView() : _buildCartList(),
      bottomNavigationBar: AppFooter(currentIndex: 3, onTabChanged: (index) {}),
    );
  }

  Widget _buildCartList() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              final product = item['productId'] ?? {};
              final quantity = (item['quantity'] ?? 1).toInt();
              final productName = product['name'] ?? 'Ürün Adı Bilinmiyor';
              final productPrice = (product['price'] ?? 0.0).toDouble();
              final productImage = product['image'];
              final productId = product['_id'];

              if (productId == null) {
                return const SizedBox.shrink();
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: productImage != null && productImage.isNotEmpty
                            ? Image.network(
                                productImage,
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 80,
                                    height: 80,
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
                                  );
                                },
                              )
                            : Container(
                                width: 80,
                                height: 80,
                                color: Colors.grey[200],
                                child: const Icon(Icons.image, size: 40, color: Colors.grey),
                              ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              productName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${productPrice.toStringAsFixed(2)} TL',
                              style: TextStyle(
                                color: Colors.green[700],
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    border:
                                        Border.all(color: Colors.grey[300]!),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      InkWell(
                                        onTap: quantity > 1
                                            ? () => updateQuantity(productId, quantity - 1)
                                            : null,
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          child: Icon(
                                            Icons.remove,
                                            size: 18,
                                            color: quantity > 1
                                                ? Colors.grey[700]
                                                : Colors.grey[400],
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12),
                                        child: Text(
                                          '$quantity',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => updateQuantity(productId, quantity + 1),
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          child: Icon(Icons.add,
                                              size: 18,
                                              color: Colors.grey[700]),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => removeItem(productId),
                        icon:
                            const Icon(Icons.delete_outline, color: Colors.red, size: 24),
                        tooltip: 'Sepetten Çıkar',
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Toplam',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('${totalPrice.toStringAsFixed(2)} TL',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700])),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: placeOrderAndClearCart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA5D6A7),
                  foregroundColor: Colors.blue[900],
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Siparişi Tamamla',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}