import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../config/api_config.dart';

class SiparisGecmisiPage extends StatefulWidget {
  const SiparisGecmisiPage({super.key});

  @override
  State<SiparisGecmisiPage> createState() => _SiparisGecmisiPageState();
}

class _SiparisGecmisiPageState extends State<SiparisGecmisiPage> {
  List<dynamic> siparisler = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchSiparisler();
  }

  Future<void> fetchSiparisler() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString("userId");
      print("Stored userId: $userId"); 

      if (userId == null || userId.isEmpty) {
        setState(() {
          errorMessage = "Kullanıcı ID bulunamadı. Lütfen tekrar giriş yapın.";
          isLoading = false;
        });
        return;
      }

      if (ApiConfig.debugMode) {
        debugPrint("Fetching orders for userId: $userId");
      }

      // ApiConfig'den URL alınıyor
      final url = '${ApiConfig.orderEndpoint}/user/$userId';
      
      if (ApiConfig.debugMode) {
        debugPrint("Request URL: $url");
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(Duration(milliseconds: ApiConfig.apiTimeout));

      if (ApiConfig.debugMode) {
        debugPrint("Response status: ${response.statusCode}");
        debugPrint("Response body: ${response.body}");
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          siparisler = data is List ? data : [];
          isLoading = false;
        });
      } else if (response.statusCode == 404) {
        setState(() {
          siparisler = [];
          isLoading = false;
        });
      } else {
        throw Exception('Server error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Sipariş yükleme hatası: $e');
      setState(() {
        errorMessage = 'Siparişler yüklenirken hata oluştu: ${e.toString()}';
        isLoading = false;
      });
      
      // Kullanıcıya toast/snackbar göster
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Siparişler yüklenirken hata oluştu'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Tekrar Dene',
              onPressed: fetchSiparisler,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sipariş Geçmişi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchSiparisler,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: fetchSiparisler,
                        child: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                )
              : siparisler.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text(
                            "Henüz siparişiniz yok.",
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "İlk siparişinizi vermek için alışverişe başlayın!",
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: fetchSiparisler,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: siparisler.length,
                        itemBuilder: (context, index) {
                          final siparis = siparisler[index];
                          final durum = siparis['status'] ?? 'Bilinmiyor';
                          final durumRenk = getDurumRenk(durum);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            elevation: 2,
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
                                    'Tarih: ${formatDate(siparis['createdAt'])}',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: durumRenk.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: durumRenk.withOpacity(0.3)),
                                    ),
                                    child: Text(
                                      durum,
                                      style: TextStyle(
                                        color: durumRenk,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '₺${(siparis['totalAmount'] ?? 0).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.green,
                                    ),
                                  ),
                                  Text(
                                    '${siparis['products']?.length ?? 0} ürün',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              children: [
                                const Divider(),
                                buildOrderDetails(siparis),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
    );
  }

  Widget buildOrderDetails(Map<String, dynamic> siparis) {
    final products = siparis['products'] as List<dynamic>? ?? [];
    final durum = siparis['status'] ?? 'Bilinmiyor';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sipariş Detayı:',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        if (products.isNotEmpty)
          ...products.map((urun) {
            final product = urun['product'] as Map<String, dynamic>? ?? {};
            final urunAdi = product['name'] ?? 'Ürün adı yok';
            final miktar = urun['quantity'] ?? 1;
            final fiyat = urun['price'] ?? product['price'] ?? 0;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check, size: 16, color: Colors.green[700]),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          urunAdi,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          '$miktar adet × ₺${fiyat.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '₺${(miktar * fiyat).toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            );
          }).toList()
        else
          Container(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Ürün bilgisi bulunamadı',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlinedButton.icon(
              onPressed: () {
                // Sipariş detaylarına git - burada Navigator.push ekleyebilirsiniz
                showOrderDetailsDialog(context, siparis);
              },
              icon: const Icon(Icons.info_outline),
              label: const Text('Detaylar'),
            ),
            if (durum != 'Teslim Edildi' && durum != 'İptal Edildi')
              ElevatedButton.icon(
                onPressed: () {
                  // Siparişi takip et - burada tracking sayfasına yönlendirme yapabilirsiniz
                  showTrackingInfo(context, siparis);
                },
                icon: const Icon(Icons.track_changes),
                label: const Text('Takip Et'),
              ),
          ],
        ),
      ],
    );
  }

  Color getDurumRenk(String durum) {
    switch (durum.toLowerCase()) {
      case 'teslim edildi':
      case 'delivered':
        return Colors.green;
      case 'hazırlanıyor':
      case 'preparing':
        return Colors.orange;
      case 'yolda':
      case 'shipping':
        return Colors.blue;
      case 'iptal edildi':
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String formatDate(String? dateString) {
    if (dateString == null) return 'Tarih bilinmiyor';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
    } catch (e) {
      return 'Tarih bilinmiyor';
    }
  }

  void showOrderDetailsDialog(BuildContext context, Map<String, dynamic> siparis) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Sipariş #${siparis['_id'].toString().substring(0, 8).toUpperCase()}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Durum: ${siparis['status'] ?? 'Bilinmiyor'}'),
              Text('Tarih: ${formatDate(siparis['createdAt'])}'),
              Text('Toplam: ₺${(siparis['totalAmount'] ?? 0).toStringAsFixed(2)}'),
              if (siparis['deliveryAddress'] != null)
                Text('Adres: ${siparis['deliveryAddress']}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  void showTrackingInfo(BuildContext context, Map<String, dynamic> siparis) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sipariş Takibi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_shipping, size: 48, color: Colors.blue),
            const SizedBox(height: 16),
            Text('Sipariş Durumu: ${siparis['status'] ?? 'Bilinmiyor'}'),
            const SizedBox(height: 8),
            Text('Sipariş ID: ${siparis['_id'].toString().substring(0, 8).toUpperCase()}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }
}