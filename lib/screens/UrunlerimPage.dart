import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // HTTP istekleri için
import 'dart:convert'; // JSON işlemleri için

import 'add_product_page.dart';
import 'edit_product_dialog.dart'; // Bu dialogun da backend ile çalışacak şekilde güncellenmesi gerekebilir.
import 'app_styles.dart';
import '../config/api_config.dart'; // API URL'lerini içeren dosyanız

class UrunlerimPage extends StatefulWidget {
  const UrunlerimPage({Key? key}) : super(key: key);

  @override
  State<UrunlerimPage> createState() => _UrunlerimPageState();
}

class _UrunlerimPageState extends State<UrunlerimPage> {
  String _selectedCategory = 'Tümü'; // Kategori filtreleme için
  final List<String> _categories = ['Tümü', 'Aktif', 'Tükenen', 'İndirimde', 'Pasif'];

  List<Map<String, dynamic>> products = [];
  bool _isLoading = true; // Yükleme durumunu izlemek için
  String? _errorMessage; // Hata mesajlarını saklamak için

  @override
  void initState() {
    super.initState();
    _fetchProducts(); // Sayfa yüklendiğinde ürünleri çek
  }

  // Ürünleri backend'den çeken fonksiyon
  Future<void> _fetchProducts() async {
    if (!mounted) return; // Widget hala ağaçta mı diye kontrol et

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    String url;
    if (_selectedCategory == 'Tümü') {
      // Tüm ürünleri çek
      url = '${ApiConfig.baseUrl}/products'; // Eğer baseUrl zaten /api içeriyorsa bu doğru
    } else {
      // Kategoriye göre ürünleri çek
      // Node.js route'unuz: router.get('/category/:categoryName', getProductsByCategory);
      url = '${ApiConfig.baseUrl}/products/category/${_selectedCategory}';
    }

    try {
      final response = await http.get(Uri.parse(url));

      if (!mounted) return; // Yanıt gelene kadar widget kaldırılmış olabilir

      if (response.statusCode == 200) {
        final List<dynamic> productsJson = json.decode(response.body);
        setState(() {
          products = productsJson.cast<Map<String, dynamic>>();
          _isLoading = false;
        });
      } else {
        // Hata durumunda, backend'den gelen mesajı göstermeye çalışın
        String errorDetail = 'Bilinmeyen Hata';
        try {
          final errorBody = json.decode(response.body);
          if (errorBody is Map && errorBody.containsKey('message')) {
            errorDetail = errorBody['message'];
          }
        } catch (_) {
          // JSON parse edilemezse varsayılan mesaj kalır
        }
        throw Exception('Ürünler getirilirken hata oluştu: ${response.statusCode} - $errorDetail');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Ürünler yüklenirken bir hata oluştu: $e';
        _isLoading = false;
      });
      _showErrorSnackBar(_errorMessage!);
    }
  }

  // Kategoriye göre filtrelenmiş ürün listesi artık doğrudan API'den çekildiği için gerek kalmadı.
  // Ancak, UI'da halen _filteredProducts kullanılıyorsa, bu getter'ı basitçe tüm ürünleri döndürecek şekilde tutabiliriz.
  // Veya direkt products listesini kullanırız. Ben şimdilik products'ı döndürdüm,
  // çünkü _fetchProducts zaten filtrelenmiş veriyi çekecek.
  List<Map<String, dynamic>> get _filteredProducts {
     return products;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ürünlerim', style: AppStyles.appBarTitleStyle),
        backgroundColor: AppStyles.appBarBackgroundColor,
        iconTheme: AppStyles.appBarIconTheme,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToAddProduct,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          _isLoading
              ? const Expanded(child: Center(child: CircularProgressIndicator()))
              : _errorMessage != null
                  ? Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_errorMessage!, textAlign: TextAlign.center),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: _fetchProducts, // Tekrar denemek için çağır
                              child: const Text('Tekrar Dene'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _buildProductList(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddProduct,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedCategory = category;
                    // Kategori değiştiğinde ürünleri yeniden çek
                    _fetchProducts(); // <-- Burası eklendi/değiştirildi
                  });
                }
              },
              backgroundColor: Colors.grey.shade200,
              selectedColor: Colors.blue,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductList() {
    return Expanded(
      child: _filteredProducts.isEmpty // products listesi zaten filtrelenmiş olacak
              ? const Center(
                  child: Text(
                    'Bu kategoride ürün bulunmamaktadır.',
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: _filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = _filteredProducts[index];

                    return Card(
                      margin: AppStyles.cardMargin,
                      elevation: AppStyles.cardElevation,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: product['images'] != null && product['images'].isNotEmpty
                                ? DecorationImage(
                                      image: NetworkImage(product['images'][0]),
                                      fit: BoxFit.cover,
                                  )
                                : const DecorationImage(
                                      image: AssetImage('assets/placeholder.png'), // Varsa bir placeholder resim
                                      fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                        title: Text(
                          product['name'] ?? 'Bilinmeyen Ürün', // Null check ekledik
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('₺${(product['price'] ?? 0.0).toStringAsFixed(2)}'), // Null check ve format
                            Text('Stok: ${product['stock'] ?? 0}'), // Null check
                            if (product['attributes'] != null && product['attributes']['status'] != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppStyles.getStatusColor(product['attributes']['status']),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  product['attributes']['status'],
                                  style: AppStyles.productStatusTextStyle,
                                ),
                              ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _editProduct(product),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteProduct(product),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  void _navigateToAddProduct() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddProductPage()),
    ).then((newProductData) {
      if (newProductData != null) {
        _fetchProducts(); // Yeni ürün eklendiyse listeyi yeniden çek
      }
    });
  }

  Future<void> _editProduct(Map<String, dynamic> product) async {
    final updatedProduct = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => EditProductDialog(product: product),
    );

    if (updatedProduct != null) {
      try {
        final response = await http.put(
          Uri.parse('${ApiConfig.baseUrl}/products/${product['_id']}'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(updatedProduct),
        );

        if (!mounted) return;

        if (response.statusCode == 200) {
          _fetchProducts();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${updatedProduct['name'] ?? 'Ürün'} başarıyla güncellendi'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          String errorDetail = 'Bilinmeyen Hata';
          try {
            final errorBody = json.decode(response.body);
            if (errorBody is Map && errorBody.containsKey('message')) {
              errorDetail = errorBody['message'];
            }
          } catch (_) {}
          throw Exception('Ürün güncellenirken hata oluştu: ${response.statusCode}. Yanıt: $errorDetail');
        }
      } catch (e) {
        if (!mounted) return;
        _showErrorSnackBar('Ürün güncellenirken hata oluştu: $e');
      }
    }
  }

  Future<void> _deleteProduct(Map<String, dynamic> product) async {
    final confirmDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ürünü Sil'),
        content: Text('${product['name'] ?? 'Bu ürün'} ürününü silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmDelete == true) {
      try {
        final response = await http.delete(
          Uri.parse('${ApiConfig.baseUrl}/products/${product['_id']}'),
        );

        if (!mounted) return;

        if (response.statusCode == 200) {
          _fetchProducts();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${product['name'] ?? 'Ürün'} başarıyla silindi'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          String errorDetail = 'Bilinmeyen Hata';
          try {
            final errorBody = json.decode(response.body);
            if (errorBody is Map && errorBody.containsKey('message')) {
              errorDetail = errorBody['message'];
            }
          } catch (_) {}
          throw Exception('Ürün silinirken hata oluştu: ${response.statusCode}. Yanıt: $errorDetail');
        }
      } catch (e) {
        if (!mounted) return;
        _showErrorSnackBar('Ürün silinirken hata oluştu: $e');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}