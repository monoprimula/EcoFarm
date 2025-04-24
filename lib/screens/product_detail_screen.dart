import 'package:flutter/material.dart';
import 'StorePage.dart'; // Projenizin yapısına göre path'i ayarlayın

class ProductDetailScreen extends StatefulWidget {
  final int productIndex;
  const ProductDetailScreen({super.key, required this.productIndex});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool isFavorite = false;
  int quantity = 1;
  int selectedVariantIndex = 0;
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();
  
  // Primary theme color
  final Color primaryColor = const Color(0xFFA5D6A7);
  final Color primaryDarkColor = const Color(0xFF81C784); // Slightly darker shade for borders

  // Ürün varyantları (ağırlık/miktar/paket tipi birleşik)
  final List<Map<String, dynamic>> variants = [
    {'name': '1 Kg Paket', 'price': 129.90, 'discountPrice': 99.90, 'inStock': true},
    {'name': '5 Kg Çuval', 'price': 599.90, 'discountPrice': 499.90, 'inStock': true},
    {'name': '10 Kg Kasa', 'price': 1199.90, 'discountPrice': 999.90, 'inStock': false},
  ];

  // Örnek ürün özellikleri - Daha kısa ve öz
  final List<Map<String, String>> productFeatures = [
    {'key': 'Menşei', 'value': 'Türkiye'},
    {'key': 'Hasat', 'value': '2023'},
    {'key': 'Sertifika', 'value': 'Organik'},
    {'key': 'Kalite', 'value': 'Premium'},
  ];

  // Ürün görselleri için liste
  final List<String> productImages = [
    'https://via.placeholder.com/500x500?text=Urun_Gorseli_1',
    'https://via.placeholder.com/500x500?text=Urun_Tarlada',
    'https://via.placeholder.com/500x500?text=Urun_Detay',
  ];

  // Ürün isimleri
  final List<String> productTypes = [
    'Organik Domates',
    'Taze Salatalık',
    'Premium Patates',
    'Taze Soğan',
    'Organik Elma',
  ];

  // Üretici/Satıcı isimleri
  final List<String> sellers = [
    'AnadoluÇiftlik',
    'BereketTarım',
    'YeşilVadi',
    'EgeBahçeleri',
    'DoğaTohum',
  ];

  @override
  Widget build(BuildContext context) {
    // Ürün ismi ve satıcısı
    final String productName = productTypes[widget.productIndex % productTypes.length];
    final String sellerName = sellers[widget.productIndex % sellers.length];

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
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.black87,
            ),
            onPressed: () {
              setState(() {
                isFavorite = !isFavorite;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.share, color: Colors.black87),
            onPressed: () {
              // Paylaşım fonksiyonu
            },
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Ürün görselleri (carousel slider yerine)
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: productImages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentImageIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return Image.network(
                      productImages[index],
                      fit: BoxFit.cover,
                    );
                  },
                ),
                
                // İndirim etiketi
                if ((widget.productIndex + 1) % 3 == 0)
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        '%20',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                
                // Sayfa göstergesi (dots)
                Positioned(
                  bottom: 16,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      productImages.length,
                      (index) => Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentImageIndex == index ? primaryDarkColor : Colors.grey.withOpacity(0.4),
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
                // Ürün Adı
                Text(
                  productName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 4),
                
                // Değerlendirme
                Row(
                  children: [
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < 4 ? Icons.star : Icons.star_half,
                          color: primaryDarkColor,
                          size: 18,
                        );
                      }),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '4.5 (${20 + widget.productIndex} değerlendirme)',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Fiyat
                Row(
                  children: [
                    Text(
                      "₺${variants[selectedVariantIndex]['discountPrice']}",
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (variants[selectedVariantIndex]['discountPrice'] != variants[selectedVariantIndex]['price'])
                      Text(
                        "₺${variants[selectedVariantIndex]['price']}",
                        style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                              // Satıcı bilgisi
                GestureDetector(
                  onTap: () {
                    // StorePage.dart sayfasına yönlendirme
                      Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SellerProfileScreen(
          sellerId: widget.productIndex.toString(), // veya gerçek bir sellerId
          sellerName: sellerName,
        ),
      ),
    );
  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.grey.shade200),
                        bottom: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: primaryColor.withOpacity(0.3),
                              radius: 16,
                              child: Text(
                                sellerName[0],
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
                                  'Satıcı: $sellerName',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(Icons.check_circle, size: 14, color: Colors.green.shade700),
                                    const SizedBox(width: 4),
                                    const Text('Hızlı Gönderi', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        Icon(Icons.chevron_right, color: Colors.grey.shade400),
                      ],
                    ),
                  ),
                ),
                                
                const SizedBox(height: 16),
                
                // Varyant Seçimi (Ağırlık/miktar/paket)
                const Text(
                  'Seçenek',
                  style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: variants.length,
                    itemBuilder: (context, index) => GestureDetector(
                      onTap: () {
                        if (variants[index]['inStock']) {
                          setState(() => selectedVariantIndex = index);
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: !variants[index]['inStock'] 
                              ? Colors.grey.shade100
                              : selectedVariantIndex == index
                                ? primaryColor.withOpacity(0.3)
                                : Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: selectedVariantIndex == index && variants[index]['inStock']
                                ? primaryDarkColor
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            variants[index]['name'],
                            style: TextStyle(
                              color: !variants[index]['inStock'] 
                                  ? Colors.grey
                                  : selectedVariantIndex == index
                                    ? Colors.green.shade800
                                    : Colors.black87,
                              fontWeight: selectedVariantIndex == index ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                
                if (!variants[selectedVariantIndex]['inStock'])
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      'Bu seçenek stokta yok',
                      style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                    ),
                  ),
                
                const SizedBox(height: 16),
                
                // Bilgi Kartları
                Row(
                  children: [
                    _buildInfoCard(
                      Icons.local_shipping_outlined,
                      'Ücretsiz Kargo',
                      '100₺ üzeri',
                    ),
                    const SizedBox(width: 16),
                    _buildInfoCard(
                      Icons.access_time,
                      'Hızlı Teslimat',
                      '24 saatte',
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Ürün detay kartları
                _buildDetailCard(
                  'Ürün Bilgileri',
                  Column(
                    children: productFeatures.map((feature) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          children: [
                            Text(
                              '${feature['key']}: ',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              feature['value']!,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                _buildDetailCard(
                  'Ürün Açıklaması',
                  const Text(
                    'Bu ürün, hiçbir kimyasal madde kullanılmadan yetiştirilmiştir. Taze ve sağlıklı ürünümüz, yüksek besin değerine sahiptir ve doğal lezzeti ile öne çıkar.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Değerlendirmeler Özeti
                _buildDetailCard(
                  'Değerlendirmeler (${20 + widget.productIndex})',
                  Column(
                    children: [
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: List.generate(5, (index) {
                                  return Icon(
                                    index < 4 ? Icons.star : Icons.star_half,
                                    color: primaryDarkColor,
                                    size: 18,
                                  );
                                }),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                '4.5 ortalama puan',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              // Tüm değerlendirmeleri göster
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: primaryColor.withOpacity(0.3),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            ),
                            child: Text(
                              'Tümünü Gör',
                              style: TextStyle(
                                color: Colors.green.shade800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildReviewItem(
                        'Ahmet Y.',
                        5,
                        'Ürünler taze ve lezzetli. Paketleme çok iyi.',
                        '2 gün önce',
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Benzer Ürünler
                const Text(
                  'Benzer Ürünler',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      return _buildSimilarProductItem(index);
                    },
                  ),
                ),
                
                const SizedBox(height: 100), // Bottom padding for scrolling behind the bottom bar
              ],
            ),
          ),
        ],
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
            // Miktar Seçici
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
            
            // Sepete Ekle Butonu
            Expanded(
              child: ElevatedButton(
                onPressed: variants[selectedVariantIndex]['inStock'] 
                    ? () {
                        final String variantName = variants[selectedVariantIndex]['name'];
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("$quantity adet $variantName sepete eklendi"),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryDarkColor,
                  disabledBackgroundColor: Colors.grey.shade300,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  variants[selectedVariantIndex]['inStock'] ? 'Sepete Ekle' : 'Stokta Yok',
                  style: TextStyle(
                    fontSize: 16, 
                    fontWeight: FontWeight.bold,
                    color: variants[selectedVariantIndex]['inStock'] ? Colors.white : Colors.grey.shade700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String subtitle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: primaryDarkColor),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
            ],
          ),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  Widget _buildReviewItem(String name, int rating, String comment, String date) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                date,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: List.generate(5, (index) {
              return Icon(
                index < rating ? Icons.star : Icons.star_border,
                color: primaryDarkColor,
                size: 14,
              );
            }),
          ),
          const SizedBox(height: 8),
          Text(
            comment,
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildSimilarProductItem(int index) {
    final String productName = productTypes[(widget.productIndex + index + 1) % productTypes.length];
    final double price = 59.9 + (index * 10);
    
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ürün Görseli
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
            child: Image.network(
              'https://via.placeholder.com/140x140?text=Urun_${index + 1}',
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productName,
                  style: const TextStyle(fontSize: 12),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '₺$price',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}