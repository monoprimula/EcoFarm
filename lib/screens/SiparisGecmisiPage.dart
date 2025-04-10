
// SiparisGecmisiPage.dart
import 'package:flutter/material.dart';

class SiparisGecmisiPage extends StatelessWidget {
  const SiparisGecmisiPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> siparisler = [
      {
        'id': 'SP12345',
        'tarih': '10 Nisan 2025',
        'durum': 'Teslim Edildi',
        'toplam': '₺245,00',
        'urunler': [
          'Organik Domates (2 kg)',
          'Taze Fasulye (1 kg)',
          'Çiftlik Yumurtası (15 adet)'
        ],
      },
      {
        'id': 'SP12344',
        'tarih': '8 Nisan 2025',
        'durum': 'Hazırlanıyor',
        'toplam': '₺157,50',
        'urunler': [
          'Yeşil Elma (3 kg)',
          'Organik Bal (850 gr)',
        ],
      },
      {
        'id': 'SP12343',
        'tarih': '3 Nisan 2025',
        'durum': 'Teslim Edildi',
        'toplam': '₺320,00',
        'urunler': [
          'Organik Zeytinyağı (1 lt)',
          'Kırmızı Mercimek (2 kg)',
          'Kaşar Peyniri (500 gr)',
          'Karışık Kuru Meyve (750 gr)'
        ],
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sipariş Geçmişi'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: siparisler.length,
        itemBuilder: (context, index) {
          final siparis = siparisler[index];
          final durum = siparis['durum'];
          final durumRenk = durum == 'Teslim Edildi' 
              ? Colors.green 
              : durum == 'Hazırlanıyor' 
                  ? Colors.orange 
                  : Colors.blue;
          
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              title: Text(
                'Sipariş #${siparis['id']}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text('Tarih: ${siparis['tarih']}'),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: durumRenk.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          durum,
                          style: TextStyle(color: durumRenk, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: Text(
                siparis['toplam'],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              children: [
                const Divider(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sipariş Detayı:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(siparis['urunler'].length, (i) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_outline, size: 16, color: Colors.green),
                            const SizedBox(width: 8),
                            Text(siparis['urunler'][i]),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            // Sipariş detayları sayfasına git
                          },
                          child: const Text('Detaylar'),
                        ),
                        if (durum != 'Teslim Edildi')
                          ElevatedButton(
                            onPressed: () {
                              // Siparişi takip et
                            },
                            child: const Text('Siparişi Takip Et'),
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

