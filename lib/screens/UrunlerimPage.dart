import 'package:flutter/material.dart';

// Ürün ekleme sayfası
class AddProductPage extends StatefulWidget {
  const AddProductPage({Key? key}) : super(key: key);

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  String _selectedStatus = 'Aktif';
  bool _isDiscounted = false;
  final List<String> _statusOptions = ['Aktif', 'Tükenen', 'İndirimde', 'Pasif'];

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Yeni Ürün Ekle',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        backgroundColor: Color(0xFFA5D6A7),
        iconTheme: const IconThemeData(color: Colors.blue),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ürün resmi ekleme alanı
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 50,
                        color: Colors.grey,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        backgroundColor: Colors.blue,
                        radius: 18,
                        child: IconButton(
                          icon: const Icon(Icons.add, color: Colors.white, size: 20),
                          onPressed: () {
                            // Resim ekleme işlevi
                            _showImagePicker();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Ürün adı
              const Text(
                'Ürün Adı',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'Ürün adını girin',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ürün adı gereklidir';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Fiyat ve stok yan yana
              Row(
                children: [
                  // Fiyat
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fiyat (₺)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            hintText: '0.00',
                            prefixText: '₺ ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Fiyat gereklidir';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Geçerli bir fiyat girin';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Stok
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Stok Adedi',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _stockController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '0',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Stok adedi gereklidir';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Geçerli bir sayı girin';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Durum seçimi
              const Text(
                'Durum',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStatus,
                    isExpanded: true,
                    items: _statusOptions.map((String status) {
                      return DropdownMenuItem<String>(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedStatus = newValue;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // İndirim seçeneği
              Row(
                children: [
                  Checkbox(
                    value: _isDiscounted,
                    onChanged: (bool? value) {
                      if (value != null) {
                        setState(() {
                          _isDiscounted = value;
                        });
                      }
                    },
                    activeColor: Colors.blue,
                  ),
                  const Text(
                    'Bu ürün indirimde',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Kaydet butonu
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Ürünü Kaydet',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Galeriden Seç'),
                onTap: () {
                  Navigator.pop(context);
                  // Galeri seçim işlevi buraya eklenecek
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Kamera ile Çek'),
                onTap: () {
                  Navigator.pop(context);
                  // Kamera çekim işlevi buraya eklenecek
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _saveProduct() {
    if (_formKey.currentState!.validate()) {
      // Form alanlarından verileri al
      final productData = {
        'name': _nameController.text,
        'price': _priceController.text,
        'stock': int.parse(_stockController.text),
        'status': _selectedStatus,
        'discounted': _isDiscounted,
        'image': 'assets/product1.png', // Varsayılan resim
      };
      
      // Başarı mesajı göster ve önceki sayfaya dön
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ürün başarıyla eklendi'),
          backgroundColor: Colors.green,
        ),
      );
      
      // Yeni ürünü ana sayfaya gönder ve geri dön
      Navigator.pop(context, productData);
    }
  }
}

// Edit Product Dialog içeriği için StatefulWidget
class EditProductDialog extends StatefulWidget {
  final Map<String, dynamic> product;

  const EditProductDialog({
    Key? key,
    required this.product,
  }) : super(key: key);

  @override
  State<EditProductDialog> createState() => _EditProductDialogState();
}

class _EditProductDialogState extends State<EditProductDialog> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late String _selectedStatus;
  late bool _isDiscounted;
  final List<String> _statusOptions = ['Aktif', 'Tükenen', 'İndirimde', 'Pasif'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product['name']);
    _priceController = TextEditingController(text: widget.product['price']);
    _stockController = TextEditingController(text: widget.product['stock'].toString());
    _selectedStatus = widget.product['status'];
    _isDiscounted = widget.product['discounted'];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ürünü Düzenle'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ürün resmi
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                      image: DecorationImage(
                        image: AssetImage(widget.product['image']),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      backgroundColor: Colors.blue,
                      radius: 15,
                      child: IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white, size: 15),
                        onPressed: () {
                          // Resim değiştirme işlevi
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Ürün adı
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Ürün Adı',
              ),
            ),
            const SizedBox(height: 12),
            
            // Fiyat
            TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Fiyat (₺)',
              ),
            ),
            const SizedBox(height: 12),
            
            // Stok
            TextField(
              controller: _stockController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Stok Adedi',
              ),
            ),
            const SizedBox(height: 16),
            
            // Durum seçimi
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Durum',
              ),
              items: _statusOptions.map((String status) {
                return DropdownMenuItem<String>(
                  value: status,
                  child: Text(status),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedStatus = newValue;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            
            // İndirim seçeneği
            Row(
              children: [
                Checkbox(
                  value: _isDiscounted,
                  onChanged: (bool? value) {
                    if (value != null) {
                      setState(() {
                        _isDiscounted = value;
                      });
                    }
                  },
                ),
                const Text('Bu ürün indirimde'),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        TextButton(
          onPressed: () {
            // Düzenlenen ürün verisi
            final updatedProduct = {
              ...widget.product,
              'name': _nameController.text,
              'price': _priceController.text,
              'stock': int.tryParse(_stockController.text) ?? 0,
              'status': _selectedStatus,
              'discounted': _isDiscounted,
            };
            
            Navigator.pop(context, updatedProduct);
          },
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}

// UrunlerimPage için eksik olan implementasyon
class UrunlerimPage extends StatefulWidget {
  const UrunlerimPage({Key? key}) : super(key: key);

  @override
  State<UrunlerimPage> createState() => _UrunlerimPageState();
}

class _UrunlerimPageState extends State<UrunlerimPage> {
  // Aktif olarak seçili kategori
  String _selectedCategory = 'Tümü';
  // Kategori listesi
  final List<String> _categories = ['Tümü', 'Aktif', 'Tükenen', 'İndirimde', 'Pasif'];
  
  // Örnek ürün verileri
  List<Map<String, dynamic>> products = [
    {
      'name': 'Organik Domates',
      'price': '12.99',
      'stock': 45,
      'image': 'assets/product1.png',
      'status': 'Aktif',
      'discounted': true,
    },
    {
      'name': 'Taze Salatalık',
      'price': '8.50',
      'stock': 30,
      'image': 'assets/product2.png',
      'status': 'Aktif',
      'discounted': false,
    },
    {
      'name': 'Kırmızı Elma',
      'price': '15.75',
      'stock': 12,
      'image': 'assets/product3.png',
      'status': 'Tükenen',
      'discounted': false,
    },
    {
      'name': 'Çarliston Biber',
      'price': '18.99',
      'stock': 60,
      'image': 'assets/product4.png',
      'status': 'İndirimde',
      'discounted': true,
    },
    {
      'name': 'Portakal',
      'price': '14.50',
      'stock': 0,
      'image': 'assets/product5.png',
      'status': 'Pasif',
      'discounted': false,
    },
  ];

  // Filtrelenmiş ürünleri döndüren getter
  List<Map<String, dynamic>> get _filteredProducts {
    if (_selectedCategory == 'Tümü') {
      return products;
    } else {
      return products.where((product) => product['status'] == _selectedCategory).toList();
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ürünlerim',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        backgroundColor: const Color(0xFFA5D6A7),
        iconTheme: const IconThemeData(color: Colors.blue),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              _navigateToAddProduct();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Kategori filtreleme bölümü
          Container(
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
          ),
          
          // Ürün listesi
          Expanded(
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
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 2,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: AssetImage(product['image']),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          title: Text(
                            product['name'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('₺${product['price']}'),
                              Text('Stok: ${product['stock']}'),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(product['status']),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  product['status'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () {
                                  _editProduct(product);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  _deleteProduct(product);
                                },
                              ),
                            ],
                          ),
                          onTap: () {
                            // Ürün detaylarını göster
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _navigateToAddProduct();
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }
  
  // Durum renklerini döndüren yardımcı metot
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Aktif':
        return Colors.green;
      case 'Tükenen':
        return Colors.orange;
      case 'İndirimde':
        return Colors.purple;
      case 'Pasif':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  // Ürün ekleme sayfasına gitme
  void _navigateToAddProduct() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddProductPage()),
    ).then((newProductData) {
      if (newProductData != null) {
        setState(() {
          products.add(newProductData);
        });
      }
    });
  }

  // Ürün düzenleme diyaloğunu açma
  void _editProduct(Map<String, dynamic> product) {
    showDialog(
      context: context,
      builder: (context) => EditProductDialog(product: product),
    ).then((updatedProduct) {
      if (updatedProduct != null) {
        setState(() {
          final index = products.indexWhere((p) => p['name'] == product['name']);
          if (index != -1) {
            products[index] = updatedProduct;
          }
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${updatedProduct['name']} güncellendi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    });
  }
  
  // Ürün silme onayı
  void _deleteProduct(Map<String, dynamic> product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ürünü Sil'),
        content: Text('${product['name']} ürününü silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                products.removeWhere((p) => p['name'] == product['name']);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${product['name']} silindi'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}