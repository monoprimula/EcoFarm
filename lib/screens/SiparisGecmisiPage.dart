import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SiparisGecmisiPage extends StatefulWidget {
  const SiparisGecmisiPage({super.key});

  @override
  State<SiparisGecmisiPage> createState() => _SiparisGecmisiPageState();
}

class _SiparisGecmisiPageState extends State<SiparisGecmisiPage> {
  List<dynamic> siparisler = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchSiparisler();
  }

  Future<void> fetchSiparisler() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString("userId");

      if (userId == null) {
        debugPrint("Kullanıcı ID bulunamadı.");
        setState(() {
          isLoading = false;
        });
        return;
      }

      final response = await http.get(
        Uri.parse('http:// 192.168.245.144:5000/api/orders/user/$userId'),
      );

      if (response.statusCode == 200) {
        setState(() {
          siparisler = json.decode(response.body);
          isLoading = false;
        });
      } else {
        throw Exception('Siparişler alınamadı');
      }
    } catch (e) {
      debugPrint('Hata: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sipariş Geçmişi'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : siparisler.isEmpty
              ? const Center(child: Text("Henüz siparişiniz yok."))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: siparisler.length,
                  itemBuilder: (context, index) {
                    final siparis = siparisler[index];
                    final durum = siparis['status'] ?? 'Bilinmiyor';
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
                          'Sipariş #${siparis['_id'].toString().substring(0, 6).toUpperCase()}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              'Tarih: ${DateTime.tryParse(siparis['createdAt'] ?? '')?.toLocal().toString().split(" ")[0] ?? "?"}',
                            ),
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
                          '₺${siparis['totalAmount'].toStringAsFixed(2)}',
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
                              ...List.generate(siparis['products'].length, (i) {
                                final urun = siparis['products'][i];
                                final urunAdi = urun['product']['name'] ?? 'Ürün adı yok';
                                final miktar = urun['quantity'] ?? 1;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle_outline, size: 16, color: Colors.green),
                                      const SizedBox(width: 8),
                                      Text('$urunAdi ($miktar adet)'),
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
                                      // Sipariş detaylarına git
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
