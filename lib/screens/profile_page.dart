import 'package:flutter/material.dart';
import 'app_footer.dart';
import 'login_screen.dart';
import 'KisiselBilgilerPage.dart';
import 'TeslimatAdresleriPage.dart';
import 'OdemeYontemleriPage.dart';
import 'SiparisGecmisiPage.dart';
import 'DegerlendirmelerimPage.dart';
import 'TakipEttigimSaticilarPage.dart';
import 'UygulamaAyarlariPage.dart';
// Yeni sayfaları import ediyoruz
import 'SaticiPaneliPage.dart';
import 'SiparislerimPage.dart';
import 'UrunlerimPage.dart';
import '/services/user_service.dart';

class ProfilePage extends StatelessWidget {
  final bool isSeller; // Kullanıcının satıcı olup olmadığını belirleyen değişken

  const ProfilePage({super.key, this.isSeller = true}); // Gösterim için varsayılan olarak true

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          "Profilim",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.blue, // Mavi renk
          ),
        ),
        backgroundColor: Color(0xFFA5D6A7),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kullanıcı Bilgileri
            _ProfileHeader(isSeller: isSeller),
            const SizedBox(height: 24),

            // Satıcı Paneli (sadece satıcı ise görünecek)
            if (isSeller) ...[
              const _SectionTitle(title: 'Satıcı Paneli'),
              _ProfileMenuItem(
                icon: Icons.store,
                title: 'Satıcı Panelim',
                onTap: () {
                  // Yakında eklenecek mesajı göster
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Satıcı Paneli yakında eklenecek'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              _ProfileMenuItem(
                icon: Icons.inventory,
                title: 'Ürünlerim',
                onTap: () {
                  // UrunlerimPage'e yönlendirme yapıyoruz
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const UrunlerimPage()),
                  );
                },
              ),
              _ProfileMenuItem(
                icon: Icons.shopping_bag_outlined,
                title: 'Siparişlerim',
                onTap: () async {
                  // UserService'den sellerId'yi alıyoruz
                  final sellerId = await UserService.getUserId();
                  if (sellerId != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SiparislerimPage(sellerId: sellerId),
                      ),
                    );
                  } else {
                    // Kullanıcı giriş yapmamışsa veya userId alınamazsa
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Kullanıcı bilgileri alınamadı. Lütfen giriş yapın.'),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
            ],

            // Temel Profil Özellikleri
            const _SectionTitle(title: 'Hesap Bilgileri'),
            _ProfileMenuItem(
              icon: Icons.person,
              title: 'Kişisel Bilgiler',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const KisiselBilgilerPage()),
                );
              },
            ),
            _ProfileMenuItem(
              icon: Icons.location_on,
              title: 'Teslimat Adresleri',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TeslimatAdresleriPage()),
                );
              },
            ),
            _ProfileMenuItem(
              icon: Icons.payment,
              title: 'Ödeme Yöntemleri',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const OdemeYontemleriPage()),
                );
              },
            ),
            
            const SizedBox(height: 16),
            
            // Alışveriş Geçmişi ve Takip
            const _SectionTitle(title: 'Siparişlerim ve Listelerim'),
            _ProfileMenuItem(
              icon: Icons.shopping_bag,
              title: 'Sipariş Geçmişi',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SiparisGecmisiPage()),
                );
              },
            ),
            _ProfileMenuItem(
              icon: Icons.people,
              title: 'Takip Ettiğim Satıcılar',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TakipEttigimSaticilarPage()),
                );
              },
            ),
            _ProfileMenuItem(
              icon: Icons.rate_review,
              title: 'Değerlendirmelerim',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DegerlendirmelerimPage()),
                );
              },
            ),
            
            const SizedBox(height: 16),
            
            // Ek Özellikler
            const _SectionTitle(title: 'Diğer'),
            _ProfileMenuItem(
              icon: Icons.settings,
              title: 'Uygulama Ayarları',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const UygulamaAyarlariPage()),
                );
              },
            ),
            _ProfileMenuItem(
              icon: Icons.help,
              title: 'Yardım ve Destek',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Bu özellik yakında eklenecek'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
            _ProfileMenuItem(
              icon: Icons.logout,
              title: 'Çıkış Yap',
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
              textColor: Colors.red,
            ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: AppFooter(
        currentIndex: 4,
        onTabChanged: (index) {
          // Tab değiştiğinde yapılacak işlemler
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final bool isSeller;
  
  const _ProfileHeader({this.isSeller = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Center(
          child: Stack(
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundImage: AssetImage('assets/profile_default.png'),
              ),
              if (isSeller)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Satıcı',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Ahmet Çiftçi',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Center(
          child: Text(
            'ahmet@email.com',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue, // Mavi renk
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? textColor;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.blue, // Mavi renk
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: textColor ?? Colors.black,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}