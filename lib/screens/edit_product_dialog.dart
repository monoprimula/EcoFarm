import 'package:flutter/material.dart';
import 'app_styles.dart'; // AppStyles sınıfınızın olduğu dosya
import 'package:flutter/foundation.dart' show kIsWeb; // Web kontrolü için
import 'package:image_picker/image_picker.dart'; // Resim seçimi için
import 'dart:io'; // File işlemleri için (web dışı)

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
  final _formKey = GlobalKey<FormState>(); // Form validasyonu için
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _discountPriceController;
  late TextEditingController _stockController;

  late String _selectedStatus;
  late bool _isDiscounted;

  // Kategori ve Alt Kategori değişkenleri
  String? _selectedCategory;
  String? _selectedSubcategory;

  // Resim seçimi için
  List<XFile> _selectedImages = []; // Düzenlenecek resimler
  final ImagePicker _picker = ImagePicker();

  final List<String> _statusOptions = ['Aktif', 'Tükenen', 'İndirimde', 'Pasif'];

  // Kategori ve Alt Kategori Verileri (AddProductPage ile aynı olmalı)
  final Map<String, List<String>> _categories = {
    "Tohumlar": [
      "Sebze Tohumları",
      "Çiçek Tohumları",
      "Hububat Tohumları",
      "Baklagil Tohumları"
    ],
    "Gübreler": [
      "Organik Gübreler",
      "Kimyasal Gübreler",
      "Sıvı Gübreler",
      "Katı Gübreler"
    ],
    "Tarım Aletleri": [
      "El Aletleri",
      "Motorlu Aletler",
      "Toprak İşleme Aletleri",
      "Hasat Aletleri"
    ],
    "Sulama Ekipmanları": [
      "Damlama Sulama Sistemleri",
      "Yağmurlama Sulama Sistemleri",
      "Hortumlar",
      "Pompalar"
    ],
    "Bitki Koruma Ürünleri": [
      "İlaçlar",
      "Böcek Kovucular",
      "Mantar İlaçları",
      "Yabani Ot İlaçları"
    ],
    "Organik Ürünler": [
      "Organik Tohumlar",
      "Organik Gübreler",
      "Organik Toprak Düzenleyiciler"
    ],
  };

  List<String> _subcategories = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product['name']);
    _descriptionController = TextEditingController(text: widget.product['description'] ?? '');
    // Price'ı double'dan string'e çeviriyoruz
    _priceController = TextEditingController(text: widget.product['price']?.toStringAsFixed(2) ?? '0.00');
    // DiscountPrice'ı kontrol ediyoruz, null olabilir
    _discountPriceController = TextEditingController(text: widget.product['discountPrice']?.toStringAsFixed(2) ?? '0.00');
    _stockController = TextEditingController(text: widget.product['stock']?.toString() ?? '0');

    // Durum ve indirimli olma bilgisi 'attributes' altından okunuyor
    _selectedStatus = widget.product['attributes']?['status'] ?? 'Aktif';
    _isDiscounted = widget.product['discountPrice'] != null; // discountPrice varsa indirimli kabul et

    // Kategori ve alt kategoriyi başlat
    _selectedCategory = widget.product['category'];
    if (_selectedCategory != null) {
      _subcategories = _categories[_selectedCategory] ?? [];
      _selectedSubcategory = widget.product['subcategory'];
    }

    // Mevcut resim URL'lerini XFile'a dönüştürüp _selectedImages'a ekle
    // Not: Bu kısım sadece görsel amaçlıdır. Gerçek resim verisi burada yüklenmez.
    // Eğer düzenleme sırasında yeni resim yükleme veya mevcut resimleri silme işlevi istenirse,
    // bu kısım daha karmaşık hale gelecektir (backend'e resim yükleme/silme API çağrıları).
    if (widget.product['images'] != null) {
      for (var imageUrl in widget.product['images']) {
        // Network resimleri için XFile oluşturmanın basit bir yolu yoktur,
        // bu yüzden sadece path'i tutuyoruz ve Image.network ile gösteriyoruz.
        // Eğer düzenleme sırasında resim değiştirilirse, yeni seçilen resimler XFile olarak eklenecek.
        // Şimdilik, mevcut resimleri görüntülemek için sadece URL'lerini kullanıyoruz.
        // Yeni resim ekleme/silme mantığı daha sonra eklenebilir.
        // Bu örnekte, sadece yeni seçilen resimler _selectedImages'a eklenir.
        // Mevcut resimlerin yönetimi için daha gelişmiş bir yapı gerekebilir.
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _discountPriceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ürünü Düzenle'),
      content: SingleChildScrollView(
        child: Form( // Form validasyonu için Form widget'ını ekledik
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProductImageSection(), // Resim bölümünü güncelledik
              const SizedBox(height: 16),
              _buildNameField(),
              const SizedBox(height: 12),
              _buildDescriptionField(),
              const SizedBox(height: 12),
              _buildCategoryFields(), // Kategori ve alt kategori alanları
              const SizedBox(height: 12),
              _buildPriceAndDiscountRow(), // Fiyat ve indirimli fiyat
              const SizedBox(height: 12),
              _buildStockField(),
              const SizedBox(height: 16),
              _buildStatusDropdown(),
              const SizedBox(height: 12),
              _buildDiscountCheckbox(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        TextButton(
          onPressed: _saveChanges,
          child: const Text('Kaydet'),
        ),
      ],
    );
  }

  Widget _buildProductImageSection() {
    return Column(
      children: [
        Center(
          child: Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: _selectedImages.isNotEmpty // Yeni seçilen resimler varsa
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: kIsWeb
                            ? Image.network(_selectedImages[0].path, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.error))
                            : Image.file(File(_selectedImages[0].path), fit: BoxFit.cover),
                      )
                    : (widget.product['images'] != null && widget.product['images'].isNotEmpty) // Mevcut resimler varsa
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              widget.product['images'][0], // Mevcut resmin URL'si
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
                            ),
                          )
                        : const Icon(Icons.image, size: 50, color: Colors.grey), // Hiç resim yoksa
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: CircleAvatar(
                  backgroundColor: Colors.blue,
                  radius: 15,
                  child: IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white, size: 15),
                    onPressed: _showImagePicker, // Resim seçme modalını aç
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Seçilen yeni resimleri göster
        if (_selectedImages.isNotEmpty) _buildSelectedImagesGrid(),
      ],
    );
  }

  Widget _buildSelectedImagesGrid() {
    return SizedBox(
      height: 60, // Küçük resimler için daha az yükseklik
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _selectedImages.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: kIsWeb
                      ? Image.network(
                          _selectedImages[index].path,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
                        )
                      : Image.file(
                          File(_selectedImages[index].path),
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                ),
                Positioned(
                  top: -8,
                  right: -8,
                  child: IconButton(
                    icon: const Icon(
                      Icons.cancel,
                      color: Colors.red,
                      size: 18,
                    ),
                    onPressed: () => _removeImage(index),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(labelText: 'Ürün Adı'),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Ürün adı gereklidir';
        }
        return null;
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      maxLines: 3,
      decoration: const InputDecoration(labelText: 'Ürün Açıklaması'),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Açıklama gereklidir';
        }
        return null;
      },
    );
  }

  Widget _buildCategoryFields() {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Kategori'),
            value: _selectedCategory,
            items: _categories.keys.map((String category) {
              return DropdownMenuItem<String>(
                value: category,
                child: Text(category),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedCategory = newValue;
                _selectedSubcategory = null;
                if (newValue != null) {
                  _subcategories = _categories[newValue] ?? [];
                } else {
                  _subcategories = [];
                }
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Kategori gereklidir';
              }
              return null;
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Alt Kategori'),
            value: _selectedSubcategory,
            items: _selectedCategory == null
                ? []
                : _subcategories.map((String subcategory) {
                    return DropdownMenuItem<String>(
                      value: subcategory,
                      child: Text(subcategory),
                    );
                  }).toList(),
            onChanged: _selectedCategory == null
                ? null
                : (String? newValue) {
                    setState(() {
                      _selectedSubcategory = newValue;
                    });
                  },
            validator: (value) {
              if (_selectedCategory != null && (value == null || value.isEmpty)) {
                return 'Alt kategori gereklidir';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPriceAndDiscountRow() {
    return Column(
      children: [
        _buildPriceField(),
        if (_isDiscounted) ...[
          const SizedBox(height: 12),
          _buildDiscountPriceField(),
        ],
      ],
    );
  }

  Widget _buildPriceField() {
    return TextFormField(
      controller: _priceController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(labelText: 'Fiyat (₺)', prefixText: '₺ '),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Fiyat gereklidir';
        }
        if (double.tryParse(value) == null) {
          return 'Geçerli bir fiyat girin';
        }
        return null;
      },
    );
  }

  Widget _buildDiscountPriceField() {
    return TextFormField(
      controller: _discountPriceController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(labelText: 'İndirimli Fiyat (₺)', prefixText: '₺ '),
      validator: (value) {
        if (_isDiscounted && (value == null || value.isEmpty)) {
          return 'İndirimli fiyat gereklidir';
        }
        if (_isDiscounted && double.tryParse(value!) == null) {
          return 'Geçerli bir fiyat girin';
        }
        return null;
      },
    );
  }

  Widget _buildStockField() {
    return TextFormField(
      controller: _stockController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Stok Adedi'),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Stok adedi gereklidir';
        }
        if (int.tryParse(value) == null) {
          return 'Geçerli bir sayı girin';
        }
        return null;
      },
    );
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedStatus,
      decoration: const InputDecoration(labelText: 'Durum'),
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
    );
  }

  Widget _buildDiscountCheckbox() {
    return Row(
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
                title: const Text('Galeriden Tek Fotoğraf Seç'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromGallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Galeriden Çoklu Fotoğraf Seç'),
                onTap: () {
                  Navigator.pop(context);
                  _pickMultipleImagesFromGallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Kamera ile Çek'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromCamera();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _selectedImages.clear(); // Sadece tek resim seçimi için mevcutları temizle
          _selectedImages.add(image);
        });
      }
    } catch (e) {
      _showErrorSnackBar('Fotoğraf seçilirken hata oluştu: $e');
    }
  }

  Future<void> _pickMultipleImagesFromGallery() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _selectedImages.clear(); // Çoklu seçimde de mevcutları temizle
          _selectedImages.addAll(images);
        });
      }
    } catch (e) {
      _showErrorSnackBar('Fotoğraflar seçilirken hata oluştu: $e');
    }
  }

  Future<void> _pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        setState(() {
          _selectedImages.clear(); // Tek resim seçimi için mevcutları temizle
          _selectedImages.add(image);
        });
      }
    } catch (e) {
      _showErrorSnackBar('Fotoğraf çekilirken hata oluştu: $e');
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      // Mevcut resim URL'lerini ve yeni seçilen resimlerin URL'lerini birleştir
      List<String> updatedImageUrls = [];
      if (widget.product['images'] != null) {
        updatedImageUrls.addAll(widget.product['images'].cast<String>());
      }

      // Yeni seçilen resimlerin yollarını (web için blob URL, mobil için dosya yolu) ekle
      for (var image in _selectedImages) {
        updatedImageUrls.add(image.path);
      }

      final updatedProduct = {
        '_id': widget.product['_id'], // Ürünün ID'sini koruyun!
        'name': _nameController.text,
        'description': _descriptionController.text,
        'category': _selectedCategory,
        'subcategory': _selectedSubcategory,
        'price': double.tryParse(_priceController.text) ?? 0.0,
        'discountPrice': _isDiscounted ? (double.tryParse(_discountPriceController.text) ?? 0.0) : null,
        'stock': int.tryParse(_stockController.text) ?? 0,
        'attributes': {
          'status': _selectedStatus,
        },
        'images': updatedImageUrls, // Güncellenmiş resim URL'leri listesi
      };

      Navigator.pop(context, updatedProduct); // Güncellenmiş veriyi geri döndür
    }
  }
}