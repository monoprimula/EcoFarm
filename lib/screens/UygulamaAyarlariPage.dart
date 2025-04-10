import 'package:flutter/material.dart';

class UygulamaAyarlariPage extends StatefulWidget {
  const UygulamaAyarlariPage({super.key});

  @override
  State<UygulamaAyarlariPage> createState() => _UygulamaAyarlariPageState();
}

class _UygulamaAyarlariPageState extends State<UygulamaAyarlariPage> {
  bool _bildirimAktif = true;
  bool _konumAktif = true;
  bool _karanlikTema = false;
  bool _parmakIziKullan = false;
  
  final List<String> _dilSecenekleri = ['Türkçe', 'English', 'العربية', 'Русский'];
  String _seciliDil = 'Türkçe';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Uygulama Ayarları'),
        elevation: 0,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          
          // Bildirimler
          const _AyarBaslik(baslik: 'Bildirimler'),
          SwitchListTile(
            title: const Text('Bildirimleri Aç/Kapat'),
            subtitle: const Text('Uygulamanın bildirim göndermesine izin ver'),
            value: _bildirimAktif,
            onChanged: (value) {
              setState(() {
                _bildirimAktif = value;
              });
            },
          ),
          if (_bildirimAktif) ...[
            _AyarAciklamasi(
              baslik: 'Bildirim Türleri',
              onTap: () {
                // Bildirim türleri sayfasına yönlendirme
              },
            ),
            Divider(color: Colors.grey[200]),
          ],
          
          // Konum ve Erişim
          const _AyarBaslik(baslik: 'Konum ve Erişim'),
          SwitchListTile(
            title: const Text('Konumu Aç/Kapat'),
            subtitle: const Text('Yakınındaki ürünleri görüntülemek için konum erişimi ver'),
            value: _konumAktif,
            onChanged: (value) {
              setState(() {
                _konumAktif = value;
              });
            },
          ),
          Divider(color: Colors.grey[200]),
          
          // Görünüm
          const _AyarBaslik(baslik: 'Görünüm'),
          SwitchListTile(
            title: const Text('Karanlık Tema'),
            subtitle: const Text('Uygulamayı karanlık temada görüntüle'),
            value: _karanlikTema,
            onChanged: (value) {
              setState(() {
                _karanlikTema = value;
              });
            },
          ),
          ListTile(
            title: const Text('Dil'),
            subtitle: Text(_seciliDil),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _dilSecimi();
            },
          ),
          Divider(color: Colors.grey[200]),
          
          // Güvenlik
          const _AyarBaslik(baslik: 'Güvenlik'),
          SwitchListTile(
            title: const Text('Parmak İzi ile Giriş'),
            subtitle: const Text('Parmak izinizi kullanarak hızlıca giriş yapın'),
            value: _parmakIziKullan,
            onChanged: (value) {
              setState(() {
                _parmakIziKullan = value;
              });
            },
          ),
          _AyarAciklamasi(
            baslik: 'Şifreyi Değiştir',
            onTap: () {
              // Şifre değiştirme sayfasına yönlendirme
            },
          ),
          Divider(color: Colors.grey[200]),
          
          // Hesap
          const _AyarBaslik(baslik: 'Hesap'),
          _AyarAciklamasi(
            baslik: 'Veri ve Gizlilik',
            onTap: () {
              // Veri ve gizlilik sayfasına yönlendirme
            },
          ),
          _AyarAciklamasi(
            baslik: 'Hesabı Dondur',
            onTap: () {
              _hesapDondurDialog();
            },
            renk: Colors.orange,
          ),
          _AyarAciklamasi(
            baslik: 'Hesabı Sil',
            onTap: () {
              _hesapSilDialog();
            },
            renk: Colors.red,
          ),
          Divider(color: Colors.grey[200]),
          
          // Uygulama Hakkında
          const _AyarBaslik(baslik: 'Uygulama Hakkında'),
          _AyarAciklamasi(
            baslik: 'Sürüm',
            aciklama: '1.0.0',
            onTap: null,
          ),
          _AyarAciklamasi(
            baslik: 'Kullanım Koşulları',
            onTap: () {
              // Kullanım koşulları sayfasına yönlendirme
            },
          ),
          _AyarAciklamasi(
            baslik: 'Gizlilik Politikası',
            onTap: () {
              // Gizlilik politikası sayfasına yönlendirme
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
  
  void _dilSecimi() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Dil Seçimi'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _dilSecenekleri.length,
              itemBuilder: (context, index) {
                return RadioListTile<String>(
                  title: Text(_dilSecenekleri[index]),
                  value: _dilSecenekleri[index],
                  groupValue: _seciliDil,
                  onChanged: (value) {
                    setState(() {
                      _seciliDil = value!;
                      Navigator.of(context).pop();
                    });
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('İptal'),
            ),
          ],
        );
      },
    );
  }
  
  void _hesapDondurDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hesabı Dondur'),
          content: const Text(
            'Hesabınızı dondurmak istediğinize emin misiniz? Bu işlem geri alınabilir, ancak hesabınız tekrar aktifleştirilene kadar erişilemez olacaktır.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hesabı Dondur'),
            ),
          ],
        );
      },
    );
  }
  
  void _hesapSilDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hesabı Sil'),
          content: const Text(
            'Hesabınızı silmek istediğinize emin misiniz? Bu işlem geri alınamaz ve tüm verileriniz kalıcı olarak silinecektir.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hesabı Sil'),
            ),
          ],
        );
      },
    );
  }
}

class _AyarBaslik extends StatelessWidget {
  final String baslik;
  
  const _AyarBaslik({required this.baslik});
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 16, bottom: 8),
      child: Text(
        baslik,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }
}

class _AyarAciklamasi extends StatelessWidget {
  final String baslik;
  final String? aciklama;
  final VoidCallback? onTap;
  final Color? renk;
  
  const _AyarAciklamasi({
    required this.baslik,
    this.aciklama,
    this.onTap,
    this.renk,
  });
  
  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        baslik,
        style: TextStyle(
          color: renk,
        ),
      ),
      subtitle: aciklama != null ? Text(aciklama!) : null,
      trailing: onTap != null ? const Icon(Icons.arrow_forward_ios, size: 16) : null,
      onTap: onTap,
    );
  }
}