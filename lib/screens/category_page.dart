import 'package:flutter/material.dart';
import 'app_footer.dart';
import 'home_screen.dart';
import 'products_page.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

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
          children: const [
            CategoryCard(
              title: "Tohumlar",
              description: "Çeşitli bitki ve sebze tohumları ile tarlanızı zenginleştirin.",
              imagePath: 'assets/image/tohumlar.png',
            ),
            SizedBox(height: 12.0),
            CategoryCard(
              title: "Gübreler",
              description: "Organik ve kimyasal gübrelerle veriminizi arttırın.",
              imagePath: 'assets/image/gubreler.png',
              isReversed: true,
            ),
            SizedBox(height: 12.0),
            CategoryCard(
              title: "Tarım Aletleri",
              description: "Modern tarım aletleri ile işlerinizi kolaylaştırın.",
              imagePath: 'assets/image/tarim_aletleri.png',
            ),
            SizedBox(height: 12.0),
            CategoryCard(
              title: "Sulama Ekipmanları",
              description: "Etkin sulama için gerekli ekipman ve sistemler.",
              imagePath: 'assets/image/sulama_ekipmanlari.png',
              isReversed: true,
            ),
            SizedBox(height: 12.0),
            CategoryCard(
              title: "Bitki Koruma Ürünleri",
              description: "Mahsullerinizi zararlılardan koruyun.",
              imagePath: 'assets/image/bitki_koruma.png',
            ),
            SizedBox(height: 12.0),
            CategoryCard(
              title: "Organik Ürünler",
              description: "Doğal ve organik tarım ürünleri ile tanışın.",
              imagePath: 'assets/image/organik_urunler.png',
              isReversed: true,
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  final String title;
  final String description;
  final String imagePath;
  final bool isReversed;

  const CategoryCard({
    super.key,
    required this.title,
    required this.description,
    required this.imagePath,
    this.isReversed = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductsPage(title: title, footerIndex: 1),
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
            children: isReversed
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
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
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
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Hata mesajını konsola yazdır
                  print('Resim yükleme hatası: $error');
                  print('Dosya yolu: $imagePath');
                  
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
                          imagePath,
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