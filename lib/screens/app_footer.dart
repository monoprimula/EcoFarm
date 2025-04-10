import 'package:flutter/material.dart';
import 'home_screen.dart'; // Ana sayfa için import
import 'category_page.dart'; // Kategori sayfası için import
import 'favorites_page.dart'; // Favoriler sayfası için import
import 'cart_page.dart'; // Sepet sayfası için
import 'profile_page.dart'; // Profil sayfası için

class AppFooter extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabChanged;

  const AppFooter({
    super.key,
    required this.currentIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      selectedItemColor: Colors.green,
      unselectedItemColor: Colors.grey,
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        if (index != currentIndex) {
          onTabChanged(index); // Geri bildirim sağlıyor

          switch (index) {
            case 0:
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()));
              break;
            case 1:
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const CategoryPage()));
              break;
            case 2:
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const FavoritesPage()));
              break;
            case 3:
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const CartPage()));
              break;
            case 4:
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()));
              break;
          }
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Ana Sayfa'),
        BottomNavigationBarItem(
            icon: Icon(Icons.category), label: 'Kategoriler'),
        BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favoriler'),
        BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart), label: 'Sepet'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
      ],
    );
  }
}