import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io'; // 'dart:io' sadece dosya sistemi işlemleri için kullanılır, web için değil.
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Bu satırı ekledik! Web'de olup olmadığımızı kontrol etmek için.

import 'app_styles.dart';
import '../config/api_config.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({Key? key}) : super(key: key);

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _discountPriceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();

  String _selectedStatus = 'Aktif';
  bool _isDiscounted = false;
  final List<String> _statusOptions = ['Aktif', 'Tükenen', 'İndirimde', 'Pasif'];
  // List<String> _imageUrls = []; // Bu satıra gerek kalmadı, çünkü resimleri File veya XFile olarak yöneteceğiz.
  
  // Resimleri artık File yerine XFile olarak saklayacağız.
  // XFile, image_picker'dan gelen genel bir tip ve web'de de çalışır.
  List<XFile> _selectedImages = []; 
  final ImagePicker _picker = ImagePicker();

  // Kategori ve Alt Kategori değişkenleri
  String? _selectedCategory;
  String? _selectedSubcategory;

  // Kategori ve Alt Kategori Verileri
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

  List<String> _subcategories = []; // Seçilen kategoriye göre alt kategorileri tutar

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni Ürün Ekle', style: AppStyles.appBarTitleStyle),
        backgroundColor: AppStyles.appBarBackgroundColor,
        iconTheme: AppStyles.appBarIconTheme,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImageUploadSection(),
              const SizedBox(height: 24),
              _buildProductNameField(),
              const SizedBox(height: 16),
              _buildDescriptionField(),
              const SizedBox(height: 16),
              _buildCategoryFields(),
              const SizedBox(height: 16),
              _buildPriceAndDiscountRow(),
              const SizedBox(height: 16),
              _buildStockField(),
              const SizedBox(height: 16),
              _buildStatusDropdown(),
              const SizedBox(height: 16),
              _buildDiscountCheckbox(),
              const SizedBox(height: 24),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  // Resim yükleme bölümünü düzenliyoruz
  Widget _buildImageUploadSection() {
    return Column(
      children: [
        // Ana fotoğraf ekleme butonu
        Center(
          child: Stack(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: AppStyles.imageContainerDecoration,
                child: _selectedImages.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: kIsWeb // Eğer web'de çalışıyorsak
                            ? Image.network( // Image.network kullanıyoruz
                                _selectedImages[0].path, // XFile'ın path'i web'de bir blob URL'dir
                                fit: BoxFit.cover,
                                // Resim yüklenirken veya hata olursa gösterilecek widget
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.error, color: Colors.red),
                              )
                            : Image.file( // Mobil veya masaüstünde isek Image.file kullanıyoruz
                                File(_selectedImages[0].path), // File nesnesine dönüştürüyoruz
                                fit: BoxFit.cover,
                              ),
                      )
                    : const Icon(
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
                    onPressed: _showImagePicker,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Seçilen fotoğrafları göster
        if (_selectedImages.isNotEmpty) _buildSelectedImagesGrid(),
      ],
    );
  }

  // Seçilen resimlerin ızgarasını düzenliyoruz
  Widget _buildSelectedImagesGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Seçilen Fotoğraflar:', style: AppStyles.sectionTitleStyle),
        const SizedBox(height: 8),
        SizedBox(
          height: 80,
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
                      child: kIsWeb // Eğer web'de çalışıyorsak
                          ? Image.network( // Image.network kullanıyoruz
                              _selectedImages[index].path, // XFile'ın path'i web'de bir blob URL'dir
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.error, color: Colors.red),
                            )
                          : Image.file( // Mobil veya masaüstünde isek Image.file kullanıyoruz
                              File(_selectedImages[index].path), // File nesnesine dönüştürüyoruz
                              width: 80,
                              height: 80,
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
                          size: 20,
                        ),
                        onPressed: () => _removeImage(index),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProductNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ürün Adı', style: AppStyles.sectionTitleStyle),
        const SizedBox(height: 8),
        TextFormField(
          controller: _nameController,
          decoration: AppStyles.inputDecoration('Ürün adını girin'),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Ürün adı gereklidir';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ürün Açıklaması', style: AppStyles.sectionTitleStyle),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descriptionController,
          maxLines: 3,
          decoration: AppStyles.inputDecoration('Ürün açıklamasını girin'),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Açıklama gereklidir';
            }
            return null;
          },
        ),
      ],
    );
  }

  // Kategori ve Alt Kategori dropdown'larını oluşturuyoruz
  Widget _buildCategoryFields() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Kategori', style: AppStyles.sectionTitleStyle),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                decoration: AppStyles.inputDecoration('Kategori Seçin'),
                value: _selectedCategory, // Seçili kategori
                items: _categories.keys.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                    _selectedSubcategory = null; // Kategori değişince alt kategoriyi sıfırla
                    if (newValue != null) {
                      _subcategories = _categories[newValue]!; // Yeni kategoriye göre alt kategorileri doldur
                    } else {
                      _subcategories = []; // Kategori yoksa alt kategori listesini boşalt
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
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Alt Kategori', style: AppStyles.sectionTitleStyle),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                decoration: AppStyles.inputDecoration('Alt Kategori Seçin'),
                value: _selectedSubcategory, // Seçili alt kategori
                // Eğer kategori seçilmemişse alt kategori dropdown'ı boş olsun
                items: _selectedCategory == null
                    ? []
                    : _subcategories.map((String subcategory) {
                        return DropdownMenuItem<String>(
                          value: subcategory,
                          child: Text(subcategory),
                        );
                      }).toList(),
                // Eğer kategori seçilmemişse alt kategori dropdown'ı devre dışı olsun (null)
                onChanged: _selectedCategory == null
                    ? null
                    : (String? newValue) {
                        setState(() {
                          _selectedSubcategory = newValue;
                        });
                      },
                validator: (value) {
                  // Eğer kategori seçilmiş ama alt kategori boşsa hata ver
                  if (_selectedCategory != null && (value == null || value.isEmpty)) {
                    return 'Alt kategori gereklidir';
                  }
                  return null;
                },
              ),
            ],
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
          const SizedBox(height: 16),
          _buildDiscountPriceField(),
        ],
      ],
    );
  }

  Widget _buildPriceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Fiyat (₺)', style: AppStyles.sectionTitleStyle),
        const SizedBox(height: 8),
        TextFormField(
          controller: _priceController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: AppStyles.inputDecoration('0.00').copyWith(
            prefixText: '₺ ',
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
    );
  }

  Widget _buildDiscountPriceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('İndirimli Fiyat (₺)', style: AppStyles.sectionTitleStyle),
        const SizedBox(height: 8),
        TextFormField(
          controller: _discountPriceController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: AppStyles.inputDecoration('0.00').copyWith(
            prefixText: '₺ ',
          ),
          validator: (value) {
            if (_isDiscounted && (value == null || value.isEmpty)) {
              return 'İndirimli fiyat gereklidir';
            }
            if (_isDiscounted && double.tryParse(value!) == null) {
              return 'Geçerli bir fiyat girin';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildStockField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Stok Adedi', style: AppStyles.sectionTitleStyle),
        const SizedBox(height: 8),
        TextFormField(
          controller: _stockController,
          keyboardType: TextInputType.number,
          decoration: AppStyles.inputDecoration('0'),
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
    );
  }

  Widget _buildStatusDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Durum', style: AppStyles.sectionTitleStyle),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: AppStyles.dropdownDecoration,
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
      ],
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
          activeColor: Colors.blue,
        ),
        const Text(
          'Bu ürün indirimde',
          style: TextStyle(fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _saveProduct,
        style: AppStyles.primaryButtonStyle,
        child: const Text('Ürünü Kaydet', style: AppStyles.buttonTextStyle),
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

  // Galeriden tek fotoğraf seçme (XFile olarak saklıyoruz)
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _selectedImages.add(image); // XFile'ı doğrudan listeye ekliyoruz
        });
      }
    } catch (e) {
      _showErrorSnackBar('Fotoğraf seçilirken hata oluştu: $e');
    }
  }

  // Galeriden çoklu fotoğraf seçme (XFile olarak saklıyoruz)
  Future<void> _pickMultipleImagesFromGallery() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _selectedImages.addAll(images); // XFile'ları doğrudan listeye ekliyoruz
        });
      }
    } catch (e) {
      _showErrorSnackBar('Fotoğraflar seçilirken hata oluştu: $e');
    }
  }

  // Kamera ile fotoğraf çekme (XFile olarak saklıyoruz)
  Future<void> _pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        setState(() {
          _selectedImages.add(image); // XFile'ı doğrudan listeye ekliyoruz
        });
      }
    } catch (e) {
      _showErrorSnackBar('Fotoğraf çekilirken hata oluştu: $e');
    }
  }

  // Fotoğrafı listeden kaldırma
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

  Future<void> _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      try {
        List<String> uploadedImageUrls = [];

        for (XFile image in _selectedImages) {
          if (kIsWeb) {
           
            uploadedImageUrls.add(image.path);
          } else {
            uploadedImageUrls.add(image.path);
          }
        }

        final productData = {
          'name': _nameController.text,
          'description': _descriptionController.text,
          'category': _selectedCategory, // Seçilen kategori
          'subcategory': _selectedSubcategory, // Seçilen alt kategori
          'price': double.parse(_priceController.text),
          'discountPrice': _isDiscounted ? double.parse(_discountPriceController.text) : null,
          'stock': int.parse(_stockController.text),
          'attributes': {
            'status': _selectedStatus,
          },
          'images': uploadedImageUrls,
        };

        final response = await http.post(
          Uri.parse('${ApiConfig.baseUrl}/createProduct'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(productData),
        );

        if (response.statusCode == 201) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ürün başarıyla eklendi'),
              backgroundColor: Colors.green,
            ),
          );
          // Ürün başarıyla eklendiğinde bir önceki sayfaya dön
          Navigator.pop(context, json.decode(response.body));
        } else {
          throw Exception('Ürün eklenirken hata oluştu: ${response.statusCode}. Yanıt: ${response.body}');
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}