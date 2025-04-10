import 'package:flutter/material.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productIndex;
  const ProductDetailScreen({super.key, required this.productIndex});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool isFavorite = false;
  int quantity = 1;
  int selectedWeightOption = 0;
  int selectedPackagingOption = 0;
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();

  // Ağırlık/Miktar seçenekleri
  final List<String> weightOptions = ['1 Kg', '5 Kg', '10 Kg', '25 Kg'];

  // Paketleme türü seçenekleri
  final List<String> packagingOptions = ['Çuval', 'Kasa', 'Kutu', 'Dökme'];

  // Örnek ürün özellikleri
  final Map<String, String> productFeatures = {
    'Menşei': 'Türkiye',
    'Hasat Tarihi': '15.05.2023',
    'Sertifika': 'Organik Tarım',
    'Üretim': 'Yerli',
    'Kalite': 'Premium',
  };

  // Örnek yorum verileri
  final List<Map<String, dynamic>> comments = [
    {
      'name': 'Ahmet Çiftçi',
      'rating': 5,
      'comment': 'Ürünün kalitesi çok iyi, verim yüksek. Tavsiye ederim.',
      'date': '1 hafta önce',
    },
    {
      'name': 'Mehmet Yılmaz',
      'rating': 4,
      'comment': 'Geçen yıla göre daha kaliteli, güvenle alabilirsiniz.',
      'date': '2 hafta önce',
    },
    {
      'name': 'Ayşe Demir',
      'rating': 5,
      'comment': 'Ürünler taze ve sağlıklı, zamanında teslim edildi.',
      'date': '3 hafta önce',
    },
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
    'Taze Çilek',
    'Yerli Muz',
    'Organik Havuç',
    'Sertifikalı Buğday Tohumu',
    'Biyolojik Gübre',
  ];

  // Üretici isimleri
  final List<String> producers = [
    'Anadolu Tarım',
    'Bereket Çiftliği',
    'Yeşil Vadi',
    'Ege Bahçeleri',
    'Doğa Tarım',
  ];

  // Ürün açıklamaları
  final List<String> descriptions = [
    'Bu organik domates, hiçbir kimyasal madde kullanılmadan yetiştirilmiştir. Taze ve lezzetli domateslerin tadını çıkarın. Salatalarda, yemeklerde ve soslarda kullanım için idealdir.',
    'Taze salatalıklarımız yerli üreticilerden toplanmıştır. Sulu ve taze yapısıyla salatalarınıza tazelik katacak. Vitamin deposu bu salatalıklar sağlıklı beslenme için idealdir.',
    'Premium patateslerimiz, yüksek nişasta içeriği ile pürüzsüz bir kıvam sağlar. Kızartma, haşlama veya fırınlama için ideal olan bu patatesler, lezzetli yemekler hazırlamanıza yardımcı olur.',
    'Taze soğanlarımız, keskin ve aromatik tadıyla yemeklerinize lezzet katacak. Salatalarda, yemeklerde ve garnitür olarak kullanılabilir.',
    'Organik elma, sağlıklı atıştırmalık arayanlar için mükemmel bir seçimdir. Hiçbir kimyasal işlem görmeden doğal olarak yetiştirilmiştir.',
  ];

  @override
  Widget build(BuildContext context) {
    // Ürün ismi, satıcısı ve açıklaması
    final String productName = productTypes[widget.productIndex % productTypes.length];
    final String productDescription = descriptions[widget.productIndex % descriptions.length];

    // Deneme için örnek satıcı
    final String producerName = producers[widget.productIndex % producers.length];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: CircleAvatar(
            backgroundColor: Colors.white.withOpacity(0.7),
            child: const Icon(Icons.arrow_back, color: Colors.black),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.7),
              child: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : Colors.black,
              ),
            ),
            onPressed: () {
              setState(() {
                isFavorite = !isFavorite;
              });
            },
          ),
          IconButton(
            icon: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.7),
              child: const Icon(Icons.share, color: Colors.black),
            ),
            onPressed: () {
              // Paylaşım fonksiyonu
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // PageView yerine CarouselSlider
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.4,
            child: Stack(
              children: [
                // PageView widget'ı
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
                      width: double.infinity,
                    );
                  },
                ),
                
                // Sayfa göstergesi (dots)
                Positioned(
                  bottom: 20,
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
                          color: _currentImageIndex == index ? Colors.white : Colors.white.withOpacity(0.4),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Ürün Detayları
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // İndirim ve Üretici Bilgisi
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if ((widget.productIndex + 1) % 3 == 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green.shade700,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '20% İndirim',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      Text(
                        'Üretici: $producerName',
                        style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Ürün Adı
                  Text(
                    productName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                  
                  // Değerlendirme
                  Row(
                    children: [
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < 4 ? Icons.star : Icons.star_half,
                            color: Colors.amber,
                            size: 20,
                          );
                        }),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '4.5 (${20 + widget.productIndex} değerlendirme)',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Fiyat
                  Row(
                    children: [
                      Text(
                        "₺${(widget.productIndex + 1) * 15},90",
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 28,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "/ Kg",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 12),
                      if ((widget.productIndex + 1) % 3 == 0)
                        Text(
                          "₺${(widget.productIndex + 1) * 20},00",
                          style: const TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: Colors.grey,
                            fontSize: 18,
                          ),
                        ),
                    ],
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // Ağırlık/Miktar Seçimi
                  const Text(
                    'Ağırlık/Miktar',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(
                        weightOptions.length,
                        (index) => GestureDetector(
                          onTap: () => setState(() => selectedWeightOption = index),
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: selectedWeightOption == index
                                  ? Colors.green.shade700
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selectedWeightOption == index
                                    ? Colors.green.shade700
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              weightOptions[index],
                              style: TextStyle(
                                color: selectedWeightOption == index ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // Paketleme Türü Seçimi
                  const Text(
                    'Paketleme Türü',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(
                        packagingOptions.length,
                        (index) => GestureDetector(
                          onTap: () => setState(() => selectedPackagingOption = index),
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: selectedPackagingOption == index
                                  ? Colors.green.shade700
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selectedPackagingOption == index
                                    ? Colors.green.shade700
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              packagingOptions[index],
                              style: TextStyle(
                                color: selectedPackagingOption == index ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // Ürün Açıklaması
                  const Text(
                    'Ürün Açıklaması',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    productDescription,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // Ürün Özellikleri
                  const Text(
                    'Ürün Özellikleri',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  ...productFeatures.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.green.shade700,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${entry.key}:',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            entry.value,
                            style: const TextStyle(color: Colors.black87),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  
                  const SizedBox(height: 25),
                  
                  // Yorumlar Bölümü
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Değerlendirmeler',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      TextButton(
                        onPressed: () {
                          // Tüm değerlendirmeleri gösteren sayfaya git
                        },
                        child: const Text('Tümünü Gör'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Yorumlar Listesi
                  ...comments.map((comment) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                comment['name'] as String,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                comment['date'] as String,
                                style: TextStyle(color: Colors.grey[600], fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: List.generate(5, (index) {
                              return Icon(
                                index < (comment['rating'] as int) ? Icons.star : Icons.star_border,
                                color: Colors.amber,
                                size: 16,
                              );
                            }),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            comment['comment'] as String,
                            style: const TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  
                  const SizedBox(height: 15),
                  
                  // Daha Fazla Yorum Butonu
                  Center(
                    child: TextButton(
                      onPressed: () {
                        // Tüm yorumları göster
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        backgroundColor: Colors.grey.shade100,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text('Daha Fazla Değerlendirme'),
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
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
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: () {
                      if (quantity > 1) {
                        setState(() {
                          quantity--;
                        });
                      }
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$quantity',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      setState(() {
                        quantity++;
                      });
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Sepete Ekle Butonu
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  final String packageInfo = packagingOptions[selectedPackagingOption];
                  final String weightInfo = weightOptions[selectedWeightOption];
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "$quantity adet $weightInfo $packageInfo ürün sepete eklendi.",
                        textAlign: TextAlign.center,
                      ),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      duration: const Duration(seconds: 2),
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Sepete Ekle',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}