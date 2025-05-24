// TeslimatAdresleriPage.dart
import 'package:flutter/material.dart';
import 'AdresEkleDuzenlePage.dart'; // Yeni sayfayı import et

class TeslimatAdresleriPage extends StatefulWidget {
  const TeslimatAdresleriPage({super.key});

  @override
  State<TeslimatAdresleriPage> createState() => _TeslimatAdresleriPageState();
}

class _TeslimatAdresleriPageState extends State<TeslimatAdresleriPage> {
  final List<Map<String, dynamic>> _adresler = [
    {
      'baslik': 'Ev',
      'adres': 'Bahçelievler Mah. Çiçek Sok. No:5 D:3 Beşiktaş/İstanbul',
      'varsayilan': true,
    },
    {
      'baslik': 'İş',
      'adres': 'Levent Mah. Büyükdere Cad. No:123 Şişli/İstanbul',
      'varsayilan': false,
    },
  ];

  void _yeniAdresEkle() async {
    final yeniAdres = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const AdresEkleDuzenlePage()),
    );

    if (yeniAdres != null) {
      setState(() {
        _adresler.add(yeniAdres);
        // Eğer eklenen ilk adres ise varsayılan yap (isteğe bağlı)
        if (_adresler.length == 1) {
            _adresler[0]['varsayilan'] = true;
        }
      });
    }
  }

  void _adresDuzenle(int index) async {
    final duzenlenmisAdres = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => AdresEkleDuzenlePage(adres: _adresler[index])),
    );

    if (duzenlenmisAdres != null) {
      setState(() {
        _adresler[index] = duzenlenmisAdres;
      });
    }
  }

  void _varsayilanYap(int index) {
      setState(() {
        for (var a in _adresler) {
            a['varsayilan'] = false;
        }
        _adresler[index]['varsayilan'] = true;
      });
  }

  void _adresSil(int index) {
      setState(() {
          bool wasDefault = _adresler[index]['varsayilan'];
          _adresler.removeAt(index);
          // Eğer silinen adres varsayılan ise ve başka adres varsa, ilk adresi varsayılan yap
          if (wasDefault && _adresler.isNotEmpty) {
              _adresler[0]['varsayilan'] = true;
          }
      });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teslimat Adresleri'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _adresler.length,
              itemBuilder: (context, index) {
                final adres = _adresler[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: adres['varsayilan'] ? Theme.of(context).primaryColor : Colors.grey.shade300,
                      width: adres['varsayilan'] ? 2 : 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              adres['baslik'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            PopupMenuButton(
                              icon: const Icon(Icons.more_vert),
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: const Text('Düzenle'),
                                  onTap: () => _adresDuzenle(index), // Düzenleme fonksiyonunu çağır
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: const Text('Sil'),
                                  onTap: () => _adresSil(index),
                                ),
                                if (!adres['varsayilan'])
                                  PopupMenuItem(
                                    value: 'default',
                                    child: const Text('Varsayılan Yap'),
                                    onTap: () => _varsayilanYap(index),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          adres['adres'],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                          ),
                        ),
                        if (adres['varsayilan'])
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Varsayılan Adres',
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _yeniAdresEkle, // Yeni adres ekleme fonksiyonunu çağır
                icon: const Icon(Icons.add),
                label: const Text('Yeni Adres Ekle'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}