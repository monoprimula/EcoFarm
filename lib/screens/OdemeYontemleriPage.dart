
// OdemeYontemleriPage.dart
import 'package:flutter/material.dart';

class OdemeYontemleriPage extends StatefulWidget {
  const OdemeYontemleriPage({super.key});

  @override
  State<OdemeYontemleriPage> createState() => _OdemeYontemleriPageState();
}

class _OdemeYontemleriPageState extends State<OdemeYontemleriPage> {
  final List<Map<String, dynamic>> _kartlar = [
    {
      'banka': 'Ziraat Bankası',
      'numara': '**** **** **** 4532',
      'sonKullanim': '12/26',
      'varsayilan': true,
    },
    {
      'banka': 'İş Bankası',
      'numara': '**** **** **** 8971',
      'sonKullanim': '05/25',
      'varsayilan': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ödeme Yöntemleri'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _kartlar.length,
              itemBuilder: (context, index) {
                final kart = _kartlar[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: kart['varsayilan'] ? Theme.of(context).primaryColor : Colors.grey.shade300,
                      width: kart['varsayilan'] ? 2 : 1,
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
                              kart['banka'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            PopupMenuButton(
                              icon: const Icon(Icons.more_vert),
                              itemBuilder: (context) => [
                                if (!kart['varsayilan'])
                                  const PopupMenuItem(
                                    value: 'default',
                                    child: Text('Varsayılan Yap'),
                                  ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Sil'),
                                ),
                              ],
                              onSelected: (value) {
                                if (value == 'default') {
                                  setState(() {
                                    for (var k in _kartlar) {
                                      k['varsayilan'] = false;
                                    }
                                    _kartlar[index]['varsayilan'] = true;
                                  });
                                } else if (value == 'delete') {
                                  setState(() {
                                    _kartlar.removeAt(index);
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          kart['numara'],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Son Kullanım: ${kart['sonKullanim']}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (kart['varsayilan'])
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Varsayılan Kart',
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
                onPressed: () {
                  // Yeni kart ekleme sayfasına yönlendir
                },
                icon: const Icon(Icons.add),
                label: const Text('Yeni Kart Ekle'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
