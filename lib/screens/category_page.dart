import 'package:flutter/material.dart';
import 'app_footer.dart';
import 'home_screen.dart';
import 'products_page.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  // Kategori verilerini tanımlayalım
  static final List<CategoryData> categories = [
    CategoryData(
      id: '6831d41cb45b38c5e210ebf8',
      title: 'Tohumlar',
      description: 'Çeşitli bitki ve sebze tohumları ile tarlanızı zenginleştirin.',
      imagePath: 'assets/image/tohumlar.png',
    ),
    CategoryData(
      id: '6831d435b45b38c5e210ebfb',
      title: 'Gübreler',
      description: 'Organik ve kimyasal gübrelerle veriminizi arttırın.',
      imagePath: 'assets/image/gubreler.png',
      isReversed: true,
    ),
    CategoryData(
      id: '6831d451b45b38c5e210ebfe',
      title: 'Tarım Aletleri',
      description: 'Modern tarım aletleri ile işlerinizi kolaylaştırın.',
      imagePath: 'assets/image/tarim_aletleri.png',
    ),
    CategoryData(
      id: '6831d46db45b38c5e210ec01',
      title: 'Sulama Ekipmanları',
      description: 'Etkin sulama için gerekli ekipman ve sistemler.',
      imagePath: 'assets/image/sulama_ekipmanlari.png',
      isReversed: true,
    ),
    CategoryData(
      id: '6831d5a7b45b38c5e210ec0d',
      title: 'Bitki Koruma Ürünleri',
      description: 'Mahsullerinizi zararlılardan koruyun.',
      imagePath: 'assets/image/bitki_koruma.png',
    ),
    CategoryData(
      id: '6831d47fb45b38c5e210ec04',
      title: 'Organik Ürünler',
      description: 'Doğal ve organik tarım ürünleri ile tanışın.',
      imagePath: 'assets/image/organik_urunler.png',
      isReversed: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Kategoriler",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.blue,
          ),
        ),
        backgroundColor: Color(0xFFA5D6A7),
        automaticallyImplyLeading: false,
      ),
      bottomNavigationBar: AppFooter(
        currentIndex: 1,
        onTabChanged: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          }
        },
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            ...categories.map((category) => Column(
              children: [
                CategoryCard(categoryData: category),
                const SizedBox(height: 12.0),
              ],
            )).toList(),
          ],
        ),
      ),
    );
  }
}

// Kategori verilerini tutmak için bir model sınıfı
class CategoryData {
  final String id;
  final String title;
  final String description;
  final String imagePath;
  final bool isReversed;

  const CategoryData({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    this.isReversed = false,
  });
}

class CategoryCard extends StatelessWidget {
  final CategoryData categoryData;

  const CategoryCard({
    super.key,
    required this.categoryData,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Artık kategori ID'sini de gönderiyoruz
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductsPage(
              title: categoryData.title,
              categoryId: categoryData.id, // Kategori ID'sini ekledik
              footerIndex: 1,
            ),
          ),
        );
      },
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Row(
            children: categoryData.isReversed
                ? _buildContent(context).reversed.toList()
                : _buildContent(context),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context) {
    return [
      Expanded(
        flex: 5,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                categoryData.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                categoryData.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: const [
                  Text(
                    "Daha Fazla",
                    style: TextStyle(
                      fontSize: 14,
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: Colors.green,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      Expanded(
        flex: 5,
        child: Stack(
          children: [
            // Arka planda her zaman bir renk göster
            Container(color: Colors.grey.shade100),
            
            // Resim yüklemesi
            Positioned.fill(
              child: Image.asset(
                categoryData.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Hata mesajını konsola yazdır
                  print('Resim yükleme hatası: $error');
                  print('Dosya yolu: ${categoryData.imagePath}');
                  
                  // Hata durumunda gri arka plan ve hata mesajı göster
                  return Container(
                    color: Colors.grey.shade200,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_not_supported, color: Colors.grey[500], size: 36),
                        const SizedBox(height: 8),
                        Text(
                          'Resim Yüklenemedi',
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          categoryData.imagePath,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            
            // Gradient overlay
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black.withOpacity(0.3)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(12),
                  left: Radius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }
}