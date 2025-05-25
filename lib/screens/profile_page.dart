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
import 'SiparislerimPage.dart';
import 'UrunlerimPage.dart';
import '/services/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? username;
  String? email;
  String? userId;
  String? role;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userInfo = await UserService.getUserInfo();

    setState(() {
      userId = userInfo["userId"];
      username = userInfo["username"] ?? "Kullanıcı";
      email = userInfo["email"] ?? "email@example.com";
      role = userInfo["role"]; // 'seller' ya da 'customer' bekleniyor
    });
  }

  bool get isSeller => role == "seller";
  bool get isCustomer => role == "musteri";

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
            color: Colors.blue,
          ),
        ),
        backgroundColor: const Color(0xFFA5D6A7),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProfileHeader(
              username: username ?? '',
              email: email ?? '',
              isSeller: isSeller,
            ),
            const SizedBox(height: 24),

            if (isSeller) ...[
              const _SectionTitle(title: 'Satıcı Paneli'),
              _ProfileMenuItem(
                icon: Icons.store,
                title: 'Satıcı Panelim',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Satıcı Paneli yakında eklenecek')),
                  );
                },
              ),
              _ProfileMenuItem(
                icon: Icons.inventory,
                title: 'Ürünlerim',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const UrunlerimPage()),
                  );
                },
              ),
              _ProfileMenuItem(
                icon: Icons.shopping_bag_outlined,
                title: 'Siparişlerim',
                onTap: () {
                  if (userId != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SiparislerimPage(sellerId: userId!),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Kullanıcı bilgileri alınamadı.')),
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
            ],

            if (isCustomer) ...[
              const _SectionTitle(title: 'Müşteri Paneli'),
              _ProfileMenuItem(
                icon: Icons.shopping_cart,
                title: 'Sipariş Ver',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sipariş verme özelliği yakında eklenecek')),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],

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
                  const SnackBar(content: Text('Bu özellik yakında eklenecek')),
                );
              },
            ),
            _ProfileMenuItem(
              icon: Icons.logout,
              title: 'Çıkış Yap',
              textColor: Colors.red,
              onTap: () async {
                await UserService.logout();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: AppFooter(
        currentIndex: 4,
        onTabChanged: (index) {},
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String username;
  final String email;
  final bool isSeller;

  const _ProfileHeader({
    required this.username,
    required this.email,
    this.isSeller = false,
  });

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
        Center(
          child: Text(
            username,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        Center(
          child: Text(
            email,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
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
          color: Colors.blue,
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
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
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
