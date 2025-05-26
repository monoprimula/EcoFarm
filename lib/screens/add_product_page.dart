import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http_parser/http_parser.dart';

import 'app_styles.dart';
import '../config/api_config.dart';
import '../services/user_service.dart'; // Import UserService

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
  final List<String> _statusOptions = ['Aktif', 'Pasif', 'İndirimde'];

  List<XFile> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();

  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _subcategories = [];
  String? _selectedCategoryId;
  String? _selectedSubcategoryId;

  bool _isLoadingCategories = true;
  bool _isLoadingSubcategories = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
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

  Future<void> _fetchCategories() async {
    try {
      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/categories'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _categories = data
              .where((cat) => cat['parent'] == null)
              .map((cat) => {
            '_id': cat['_id'],
            'name': cat['name'],
          })
              .toList();
          _isLoadingCategories = false;
        });
      } else {
        throw Exception('Kategoriler yüklenemedi: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar('Kategoriler yüklenirken hata oluştu: $e');
      setState(() {
        _isLoadingCategories = false;
      });
    }
  }

  Future<void> _fetchSubcategories(String parentId) async {
    setState(() {
      _isLoadingSubcategories = true;
      _subcategories = [];
      _selectedSubcategoryId = null;
    });
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/categories/$parentId/subcategories'),
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _subcategories = data
              .map((subcat) => {
            '_id': subcat['_id'],
            'name': subcat['name'],
          })
              .toList();
          _isLoadingSubcategories = false;
        });
      } else {
        throw Exception('Alt kategoriler yüklenemedi: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar('Alt kategoriler yüklenirken hata oluştu: $e');
      setState(() {
        _isLoadingSubcategories = false;
      });
    }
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

  Widget _buildImageUploadSection() {
    return Column(
      children: [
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
                  child: kIsWeb
                      ? Image.network(
                    _selectedImages[0].path,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.error, color: Colors.red),
                  )
                      : Image.file(
                    File(_selectedImages[0].path),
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
        if (_selectedImages.isNotEmpty) _buildSelectedImagesGrid(),
      ],
    );
  }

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
                      child: kIsWeb
                          ? Image.network(
                        _selectedImages[index].path,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.error, color: Colors.red),
                      )
                          : Image.file(
                        File(_selectedImages[index].path),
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
Widget _buildCategoryFields() {
  return Column(
    children: [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Kategori', style: AppStyles.sectionTitleStyle),
                const SizedBox(height: 8),
                _isLoadingCategories
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButtonFormField<String>(
                        decoration: AppStyles.inputDecoration('Kategori Seçin'),
                        value: _selectedCategoryId,
                        items: _categories.map((category) {
                          return DropdownMenuItem<String>(
                            value: category['_id'],
                            child: Text(category['name']),
                          );
                        }).toList(),
                        onChanged: (String? newValue) async {
                          setState(() {
                            _selectedCategoryId = newValue;
                            _selectedSubcategoryId = null;
                            _subcategories = [];
                          });
                          if (newValue != null) {
                            await _fetchSubcategories(newValue);
                          }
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
                _isLoadingSubcategories
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButtonFormField<String>(
                        decoration: AppStyles.inputDecoration('Alt Kategori Seçin'),
                        value: _selectedSubcategoryId,
                        menuMaxHeight: 300, // Dropdown'un maksimum yüksekliği
                        items: _subcategories.map((subcategory) {
                          return DropdownMenuItem<String>(
                            value: subcategory['_id'],
                            child: Text(subcategory['name']),
                          );
                        }).toList(),
                        onChanged: _selectedCategoryId == null
                            ? null
                            : (String? newValue) {
                          setState(() {
                            _selectedSubcategoryId = newValue;
                          });
                        },
                        validator: (value) {
                          if (_selectedCategoryId != null &&
                              (value == null || value.isEmpty)) {
                            return 'Alt kategori gereklidir';
                          }
                          return null;
                        },
                      ),
              ],
            ),
          ),
        ],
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
            if (_isDiscounted &&
                double.parse(value!) >= double.parse(_priceController.text)) {
              return 'İndirimli fiyat, normal fiyattan küçük olmalıdır';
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
          onChanged: (value) {
            setState(() {
              if (value.isNotEmpty &&
                  int.parse(value) == 0 &&
                  _selectedStatus != 'İndirimde') {
                _selectedStatus = 'Pasif';
              } else if (_selectedStatus == 'Pasif' &&
                  value.isNotEmpty &&
                  int.parse(value) > 0) {
                _selectedStatus = 'Aktif';
              }
            });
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
                    if (newValue == 'İndirimde') {
                      _isDiscounted = true;
                    } else {
                      _isDiscounted = false;
                      _discountPriceController.clear();
                    }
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
                if (value) {
                  _selectedStatus = 'İndirimde';
                } else {
                  _selectedStatus = _stockController.text.isNotEmpty &&
                      int.parse(_stockController.text) == 0
                      ? 'Pasif'
                      : 'Aktif';
                  _discountPriceController.clear();
                }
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
        onPressed: _isSubmitting ? null : _saveProduct,
        style: AppStyles.primaryButtonStyle,
        child: _isSubmitting
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text('Ürünü Kaydet', style: AppStyles.buttonTextStyle),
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

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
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

  Future<void> _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });
      try {
        // Get seller ID
        final String? sellerId = await UserService.getUserId();
        if (sellerId == null || sellerId.isEmpty) {
          throw Exception('Giriş yapmış bir kullanıcı bulunamadı');
        }

        // Map status to backend enum
        String backendStatus;
        switch (_selectedStatus) {
          case 'Aktif':
            backendStatus = 'active';
            break;
          case 'Pasif':
            backendStatus = 'inactive';
            break;
          case 'İndirimde':
            backendStatus = 'onDiscount';
            break;
          default:
            backendStatus = 'active';
        }

        // Set inactive if stock is 0 and not onDiscount
        if (_stockController.text.isNotEmpty &&
            int.parse(_stockController.text) == 0 &&
            _selectedStatus != 'İndirimde') {
          backendStatus = 'inactive';
        }

        print('Sending status: $backendStatus');
        print('Sending sellerId: $sellerId');

        var request = http.MultipartRequest(
          'POST',
          Uri.parse('${ApiConfig.baseUrl}/products'),
        );

        // Add fields
        request.fields['name'] = _nameController.text;
        request.fields['description'] = _descriptionController.text;
        request.fields['category'] = json.encode([_selectedCategoryId]);
        request.fields['subcategory'] = _selectedSubcategoryId!;
        request.fields['price'] = _priceController.text;
        if (_isDiscounted && _discountPriceController.text.isNotEmpty) {
          request.fields['discountPrice'] = _discountPriceController.text;
        }
        request.fields['stock'] = _stockController.text;
        request.fields['status'] = backendStatus;
        request.fields['seller'] = sellerId;

        print('Request fields: ${request.fields}');

        // Add images
        for (var image in _selectedImages) {
          if (kIsWeb) {
            final bytes = await image.readAsBytes();
            request.files.add(http.MultipartFile.fromBytes(
              'images',
              bytes,
              filename: image.name,
              contentType: MediaType('image', image.name.split('.').last),
            ));
          } else {
            request.files.add(await http.MultipartFile.fromPath(
              'images',
              image.path,
              contentType: MediaType('image', image.path.split('.').last),
            ));
          }
        }

        final response = await request.send();
        final responseBody = await response.stream.bytesToString();

        print('Response status: ${response.statusCode}');
        print('Response body: $responseBody');

        if (response.statusCode == 201) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ürün başarıyla eklendi'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, json.decode(responseBody));
        } else {
          throw Exception(
              'Ürün eklenirken hata oluştu: ${response.statusCode}. Yanıt: $responseBody');
        }
      } catch (e) {
        if (!mounted) return;
        _showErrorSnackBar('Hata: $e');
      } finally {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
        }
      }
    }
  }
}