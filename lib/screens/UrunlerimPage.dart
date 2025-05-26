import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'add_product_page.dart';
import 'app_styles.dart';
import '../config/api_config.dart';

class UrunlerimPage extends StatefulWidget {
  const UrunlerimPage({Key? key}) : super(key: key);

  @override
  State<UrunlerimPage> createState() => _UrunlerimPageState();
}

class _UrunlerimPageState extends State<UrunlerimPage> {
  String _selectedCategory = 'Tümü';
  final List<String> _categories = ['Tümü', 'Aktif', 'Tükenen', 'İndirimde', 'Pasif'];

  List<Map<String, dynamic>> products = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    String url;
    if (_selectedCategory == 'Tümü') {
      url = '${ApiConfig.baseUrl}/products';
    } else {
      url = '${ApiConfig.baseUrl}/products/category/${_selectedCategory}';
    }

    try {
      final response = await http.get(Uri.parse(url));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> productsJson = json.decode(response.body);
        setState(() {
          products = productsJson.cast<Map<String, dynamic>>();
          _isLoading = false;
        });
      } else {
        String errorDetail = 'Bilinmeyen Hata';
        try {
          final errorBody = json.decode(response.body);
          if (errorBody is Map && errorBody.containsKey('message')) {
            errorDetail = errorBody['message'];
          }
        } catch (_) {}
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
                              onPressed: _fetchProducts,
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
                    _fetchProducts();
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
      child: _filteredProducts.isEmpty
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
                                      image: AssetImage('assets/placeholder.png'),
                                      fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                        title: Text(
                          product['name'] ?? 'Bilinmeyen Ürün',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('₺${(product['price'] ?? 0.0).toStringAsFixed(2)}'),
                            Text('Stok: ${product['stock'] ?? 0}'),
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
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteProduct(product),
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
        _fetchProducts();
      }
    });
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