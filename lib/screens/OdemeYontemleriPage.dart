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

  void _yeniKartEkle() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Yeni Kart Ekle',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Kart Numarası',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Kart Üzerindeki İsim',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Son Kullanım Tarihi (AA/YY)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'CVV',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      // Here you would typically validate and save the card
                      // For this example, we'll add a dummy card
                      setState(() {
                        _kartlar.add({
                          'banka': 'Yeni Banka',
                          'numara': '**** **** **** 1234',
                          'sonKullanim': '12/28',
                          'varsayilan': false,
                        });
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('Kartı Kaydet'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
                onPressed: _yeniKartEkle,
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