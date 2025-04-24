import 'package:flutter/material.dart';
import 'app_footer.dart';
import 'product_detail_screen.dart';

class SearchPage extends StatefulWidget {
  final String query;
  final int footerIndex;

  const SearchPage({
    Key? key, 
    required this.query,
    this.footerIndex = 0,
  }) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late TextEditingController _searchController;
  String currentQuery = '';
  bool _isSearchFieldVisible = false;
  
  // Sıralama seçenekleri
  final List<String> sortOptions = [
    'En Yeniler',
    'Fiyat (Artan)',
    'Fiyat (Azalan)',
    'Alfabetik (A-Z)',
    'Alfabetik (Z-A)',
    'En Çok Satanlar',
  ];
  
  String selectedSort = 'En Yeniler';
  
  // Örnek ürün verileri - gerçek uygulamada bu veri API'dan çekilebilir
  final List<Map<String, dynamic>> allProducts = [
    {
      'id': 1,
      'name': 'Organik Domates',
      'price': 14.99,
      'discountPrice': null,
      'rating': 4.0,
      'reviewCount': 483,
      'image': 'https://via.placeholder.com/300x400?text=Domates',
    },
    {
      'id': 2,
      'name': 'Premium Patates',
      'price': 12.99,
      'discountPrice': null,
      'rating': 4.0,
      'reviewCount': 142,
      'image': 'https://via.placeholder.com/300x400?text=Patates',
    },
    {
      'id': 3,
      'name': 'Taze Soğan',
      'price': 9.99,
      'discountPrice': 15.99,
      'rating': 4.5,
      'reviewCount': 256,
      'image': 'https://via.placeholder.com/300x400?text=Sogan',
    },
    {
      'id': 4,
      'name': 'Yerli Muz',
      'price': 24.99,
      'discountPrice': null,
      'rating': 4.5,
      'reviewCount': 372,
      'image': 'https://via.placeholder.com/300x400?text=Muz',
    },
    {
      'id': 5,
      'name': 'Organik Salatalık',
      'price': 11.99,
      'discountPrice': 17.99,
      'rating': 3.5,
      'reviewCount': 127,
      'image': 'https://via.placeholder.com/300x400?text=Salatalik',
    },
    {
      'id': 6,
      'name': 'Premium Biber',
      'price': 19.99,
      'discountPrice': null,
      'rating': 4.0,
      'reviewCount': 215,
      'image': 'https://via.placeholder.com/300x400?text=Biber',
    },
    {
      'id': 7,
      'name': 'Organik Elma',
      'price': 16.99,
      'discountPrice': 21.99,
      'rating': 4.7,
      'reviewCount': 329,
      'image': 'https://via.placeholder.com/300x400?text=Elma',
    },
    {
      'id': 8,
      'name': 'Taze Portakal',
      'price': 18.99,
      'discountPrice': null,
      'rating': 4.2,
      'reviewCount': 187,
      'image': 'https://via.placeholder.com/300x400?text=Portakal',
    },
  ];
  
  List<Map<String, dynamic>> searchResults = [];
  final Set<int> favoriteProductIds = {};
  bool isGridView = true;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.query);
    currentQuery = widget.query;
    _isSearchFieldVisible = widget.query.isNotEmpty;
    _performSearch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    setState(() {
      isLoading = true;
    });
    
    // Gerçek bir uygulamada burada API çağrısı yapılabilir
    // API çağrısını simüle etmek için gecikmeli işlem
    Future.delayed(const Duration(milliseconds: 500), () {
      if (currentQuery.isEmpty) {
        setState(() {
          searchResults = [];
          isLoading = false;
        });
        return;
      }
      
      // Ürünleri filtrele
      final filtered = allProducts.where((product) {
        return product['name'].toString().toLowerCase().contains(currentQuery.toLowerCase());
      }).toList();
      
      // Sıralama işlemi
      _sortResults(filtered);
      
      setState(() {
        searchResults = filtered;
        isLoading = false;
      });
    });
  }

  // Sıralama işlemini gerçekleştiren metot
  void _sortResults(List<Map<String, dynamic>> results) {
    switch (selectedSort) {
      case 'Fiyat (Artan)':
        results.sort((a, b) => (a['price'] as double).compareTo(b['price'] as double));
        break;
      case 'Fiyat (Azalan)':
        results.sort((a, b) => (b['price'] as double).compareTo(a['price'] as double));
        break;
      case 'Alfabetik (A-Z)':
        results.sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
        break;
      case 'Alfabetik (Z-A)':
        results.sort((a, b) => (b['name'] as String).compareTo(a['name'] as String));
        break;
      case 'En Çok Satanlar':
        results.sort((a, b) => (b['reviewCount'] as int).compareTo(a['reviewCount'] as int));
        break;
      case 'En Yeniler':
      default:
        // Varsayılan sıralama (şu an için ürün ID'sine göre)
        results.sort((a, b) => (b['id'] as int).compareTo(a['id'] as int));
        break;
    }
  }

  void _toggleSearchField() {
    setState(() {
      _isSearchFieldVisible = !_isSearchFieldVisible;
      if (!_isSearchFieldVisible) {
        // Arama alanı kapatıldığında, arama metnini temizle
        _searchController.clear();
        currentQuery = '';
        _performSearch();
      } else {
        // Arama alanı açıldığında, odaklanmak için bekle
        Future.delayed(const Duration(milliseconds: 100), () {
          FocusScope.of(context).requestFocus(FocusNode());
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: _isSearchFieldVisible 
          ? _buildSearchField() 
          : const Text('Ürün Ara', style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Arama ikonu
          IconButton(
            icon: Icon(
              _isSearchFieldVisible ? Icons.close : Icons.search,
              color: Colors.black,
            ),
            onPressed: _toggleSearchField,
          ),
          // Grid/Liste görünümü ikonu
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
        ],
      ),
      body: Column(
        children: [
          // Sadece sıralama seçeneği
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
                      // Arama sonuçlarını yeniden sırala
                      _sortResults(searchResults);
                      // UI'ı güncelle
                      setState(() {});
                    });
                  },
                  itemBuilder: (BuildContext context) {
                    return sortOptions.map<PopupMenuItem<String>>((String value) {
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
          
          // Arama Sonuç Bilgisi
          if (currentQuery.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '"$currentQuery" için sonuçlar',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${searchResults.length} ürün',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          
          // Arama Sonuçları
          isLoading
              ? const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              : currentQuery.isEmpty
                  ? const Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.search, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'Arama yapmak için arama ikonuna tıklayın',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : searchResults.isEmpty
                      ? const Expanded(
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.search_off, size: 64, color: Colors.grey),
                                SizedBox(height: 16),
                                Text(
                                  'Aramanıza uygun ürün bulunamadı',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Farklı arama terimleri deneyebilirsiniz',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Expanded(
                          child: isGridView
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

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      autofocus: true,
      decoration: InputDecoration(
        hintText: 'Ürün ara...',
        hintStyle: TextStyle(color: Colors.grey.shade400),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.grey.shade100,
        contentPadding: const EdgeInsets.symmetric(vertical: 0),
        prefixIcon: const Icon(Icons.search, color: Colors.grey),
        suffixIcon: currentQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, color: Colors.grey),
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    currentQuery = '';
                  });
                  _performSearch();
                },
              )
            : null,
      ),
      onChanged: (value) {
        setState(() {
          currentQuery = value;
        });
      },
      onSubmitted: (value) {
        setState(() {
          currentQuery = value;
        });
        _performSearch();
      },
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
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final product = searchResults[index];
        return buildProductCard(product);
      },
    );
  }

  Widget buildListView() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final product = searchResults[index];
        return buildProductListTile(product);
      },
    );
  }

  Widget buildProductCard(Map<String, dynamic> product) {
    final bool isFavorite = favoriteProductIds.contains(product['id']);
    final double rating = product['rating'] as double;
    
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(
          builder: (context) => ProductDetailScreen(productIndex: product['id'] - 1)
        ));
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ürün resmi ve favori butonu
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12)
                      ),
                      image: DecorationImage(
                        image: NetworkImage(product['image']),
                        fit: BoxFit.cover,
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
            
            // Ürün bilgileri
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
                  
                  // Yıldız derecelendirmesi
                  Row(
                    children: [
                      // Generate stars based on rating
                      ...List.generate(5, (i) {
                        if (i < rating.floor()) {
                          // Full star
                          return const Icon(Icons.star, color: Colors.amber, size: 16);
                        } else if (i < rating.ceil() && rating % 1 != 0) {
                          // Half star
                          return const Icon(Icons.star_half, color: Colors.amber, size: 16);
                        } else {
                          // Empty star
                          return const Icon(Icons.star_border, color: Colors.amber, size: 16);
                        }
                      }),
                      const SizedBox(width: 4),
                      // Number of reviews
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
                  
                  // İndirimli fiyat (varsa)
                  if (product['discountPrice'] != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        "${product['discountPrice']} TL",
                        style: TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  
                  // Fiyat ve sepete ekle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${product['price']} TL",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      InkWell(
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.shopping_cart_outlined,
                            size: 20,
                            color: Colors.green.shade700,
                          ),
                        ),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Ürün sepete eklendi")),
                          );
                        },
                      ),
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
    final double rating = product['rating'] as double;
    
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(
          builder: (context) => ProductDetailScreen(productIndex: product['id'] - 1)
        ));
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ürün resmi
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 100,
                      height: 120,
                      child: Image.network(
                        product['image'],
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 5,
                    right: 5,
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
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              
              // Ürün detayları
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    
                    // Yıldız derecelendirmesi
                    Row(
                      children: [
                        // Generate stars based on rating
                        ...List.generate(5, (i) {
                          if (i < rating.floor()) {
                            // Full star
                            return const Icon(Icons.star, color: Colors.amber, size: 16);
                          } else if (i < rating.ceil() && rating % 1 != 0) {
                            // Half star
                            return const Icon(Icons.star_half, color: Colors.amber, size: 16);
                          } else {
                            // Empty star
                            return const Icon(Icons.star_border, color: Colors.amber, size: 16);
                          }
                        }),
                        const SizedBox(width: 4),
                        // Number of reviews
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
                    
                    // İndirimli fiyat (varsa)
                    if (product['discountPrice'] != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          "${product['discountPrice']} TL",
                          style: TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    
                    // Fiyat ve sepete ekle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${product['price']} TL",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        InkWell(
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.shopping_cart_outlined,
                              size: 20,
                              color: Colors.green.shade700,
                            ),
                          ),
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Ürün sepete eklendi")),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}