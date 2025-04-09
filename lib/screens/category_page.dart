import 'package:flutter/material.dart';
import 'app_footer.dart';
import 'home_screen.dart';
import 'products_page.dart'; // ProductsPage için import

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kategoriler"), // "Tüm Kategoriler" yerine sadece "Kategoriler"
        backgroundColor: Colors.green[700],
        automaticallyImplyLeading: false, // Geri tuşunu kaldırır
      ),
      bottomNavigationBar: AppFooter(
        currentIndex: 1,
        onTabChanged: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context, 
              MaterialPageRoute(builder: (_) => const HomeScreen())
            );
          }
        },
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(
            left: 16.0,
            right: 16.0,
            top: 16.0,
            bottom: 8.0,
          ),
          children: const [
            CategoryCard(
              title: "Drone Hizmetleri",
              description: "Kendi arazinizin ilaçlama, gübreleme ve tohumlama hizmetleri için ilan oluşturabilirsiniz.",
              color: Colors.lightBlue,
            ),
            SizedBox(height: 12.0),
            
            CategoryCard(
              title: "RTK Uydu Hizmeti",
              description: "Drone, traktör ve hassas konum verisine ihtiyaç duyan tüm araçlarınız için uydu hizmeti.",
              color: Colors.orange,
              isReversed: true,
            ),
            SizedBox(height: 12.0),
            
            CategoryCard(
              title: "Akıllı Tarım",
              description: "Tarlanızdaki mahsullerin ne durumda olduğunu görüntüleyebilir ve daha verimli sonuçlar elde edebilirsiniz.",
              color: Colors.green,
            ),
            SizedBox(height: 12.0),
            
            CategoryCard(
              title: "Tarım Aletleri",
              description: "Modern tarım için gerekli olan ekipman ve malzemelere buradan ulaşabilirsiniz.",
              color: Colors.amber,
              isReversed: true,
            ),
            SizedBox(height: 12.0),
            
            CategoryCard(
              title: "Tohum ve Fide",
              description: "Kaliteli tohum ve fideler için sertifikalı üreticilerden alışveriş yapın.",
              color: Colors.lightGreen,
            ),
            SizedBox(height: 12.0),
            
            CategoryCard(
              title: "Gübre ve Besleme",
              description: "Organik ve kimyasal gübreler, bitki besleme ürünleri.",
              color: Colors.brown,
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
  final Color color;
  final bool isReversed;
  
  const CategoryCard({
    super.key,
    required this.title,
    required this.description,
    required this.color,
    this.isReversed = false,
  });
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Kategori kartına tıklanınca ProductsPage'e git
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
              color: Colors.grey.withOpacity(0.3),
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
                ? _buildContent().reversed.toList()
                : _buildContent(),
          ),
        ),
      ),
    );
  }
  
  List<Widget> _buildContent() {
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
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              const Text(
                "DAHA FAZLA",
                style: TextStyle(
                  fontSize: 12,
                  decoration: TextDecoration.underline,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
      Expanded(
        flex: 5,
        child: Container(
          color: color.withOpacity(0.7),
          child: Center(
            child: Icon(
              _getIconForCategory(title),
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
      ),
    ];
  }
  
  IconData _getIconForCategory(String category) {
    switch (category) {
      case "Drone Hizmetleri":
        return Icons.airplanemode_active;
      case "RTK Uydu Hizmeti":
        return Icons.satellite_alt;
      case "Akıllı Tarım":
        return Icons.data_usage;
      case "Tarım Aletleri":
        return Icons.agriculture;
      case "Tohum ve Fide":
        return Icons.spa;
      case "Gübre ve Besleme":
        return Icons.compost;
      default:
        return Icons.category;
    }
  }
}