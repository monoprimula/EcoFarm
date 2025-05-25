import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'app_footer.dart';
import 'istatistikler_page.dart';
import '../config/api_config.dart';

class SiparislerimPage extends StatefulWidget {
  final String sellerId;
  const SiparislerimPage({super.key, required this.sellerId});

  @override
  State<SiparislerimPage> createState() => _SiparislerimPageState();
}

class _SiparislerimPageState extends State<SiparislerimPage> 
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();
  final List<String> _filterOptions = ['Tümü', 'Yeni', 'Hazırlanıyor', 'Kargoda', 'Teslim Edildi', 'İptal'];
  String _selectedFilter = 'Tümü';
  bool _isFiltering = false;
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _orders = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    http.Response? response; // Declare response outside try block
    try {
      final url = '${ApiConfig.orderEndpoint}/seller/${widget.sellerId}';
      if (ApiConfig.debugMode) {
        print('Starting fetchOrders');
        print('Fetching orders from: $url');
      }

      response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          // 'Authorization': 'Bearer your_token_here', // Uncomment and add token if required
        },
      ).timeout(Duration(milliseconds: ApiConfig.apiTimeout));

      if (ApiConfig.debugMode) {
        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> ordersData;

        if (data is List) {
          ordersData = data;
        } else if (data is Map && data.containsKey('data')) {
          ordersData = data['data'];
        } else {
          throw Exception('Unexpected response format');
        }

        setState(() {
          _orders = ordersData.map((order) {
            return {
              'id': order['id']?.toString() ?? 'Unknown',
              'customerName': order['customerName'] ?? 'Bilinmeyen Müşteri',
              'date': order['date'] ?? 'Bilinmeyen Tarih',
              'status': order['status'] ?? 'Yeni',
              'amount': order['amount'] ?? '₺0,00',
              'items': List<Map<String, dynamic>>.from(order['items'] ?? []),
              'address': order['address'] ?? 'Bilinmeyen Adres',
              'phone': order['phone'] ?? 'Bilinmeyen Telefon',
            };
          }).toList();
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load orders: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      if (ApiConfig.debugMode) {
        print('Error fetching orders: $e');
      }
      setState(() {
        _isLoading = false;
        _errorMessage = response != null
            ? (response.statusCode == 404
                ? 'Satıcı bulunamadı. Lütfen satıcı ID\'sini kontrol edin.'
                : response.statusCode == 401
                    ? 'Yetkilendirme hatası. Lütfen giriş yapın.'
                    : 'Sunucu hatası oluştu: ${response.statusCode} - ${e.toString()}')
            : 'Bağlantı hatası: ${e.toString()}';
      });
    }
  }

  List<Map<String, dynamic>> get _filteredOrders {
    return _orders.where((order) {
      final matchesStatus = _selectedFilter == 'Tümü' || order['status'] == _selectedFilter;
      final matchesSearch = _searchQuery.isEmpty || 
          order['customerName'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          order['id'].toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesStatus && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Siparişlerim",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.blue,
          ),
        ),
        backgroundColor: const Color(0xFFA5D6A7),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Sipariş Listesi'),
            Tab(text: 'İstatistikler'),
          ],
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.black54,
          indicatorColor: Colors.blue,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrdersTab(),
          IstatistiklerPage(orders: _orders),
        ],
      ),
      bottomNavigationBar: AppFooter(
        currentIndex: 2,
        onTabChanged: (index) {},
      ),
    );
  }

  Widget _buildOrdersTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Sipariş ID veya müşteri adı ile ara',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'Filtrele:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _filterOptions.map((option) {
                          final isSelected = _selectedFilter == option;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Text(option),
                              selected: isSelected,
                              selectedColor: Colors.blue.withOpacity(0.2),
                              onSelected: (selected) {
                                setState(() {
                                  _selectedFilter = option;
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _isFiltering ? Icons.filter_list_off : Icons.filter_list,
                      color: _isFiltering ? Colors.blue : Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        _isFiltering = !_isFiltering;
                        if (!_isFiltering) {
                          _selectedFilter = 'Tümü';
                        }
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _fetchOrders,
                            child: const Text('Tekrar Dene'),
                          ),
                        ],
                      ),
                    )
                  : _filteredOrders.isEmpty
                      ? const Center(
                          child: Text(
                            'Sipariş bulunamadı',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filteredOrders.length,
                          itemBuilder: (context, index) {
                            final order = _filteredOrders[index];
                            return _buildOrderCard(order);
                          },
                        ),
        ),
      ],
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    Color statusColor;
    
    switch (order['status']) {
      case 'Yeni':
        statusColor = Colors.blue;
        break;
      case 'Hazırlanıyor':
        statusColor = Colors.orange;
        break;
      case 'Kargoda':
        statusColor = Colors.purple;
        break;
      case 'Teslim Edildi':
        statusColor = Colors.green;
        break;
      case 'İptal':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        title: Row(
          children: [
            Text(
              order['id'],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                order['status'],
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Müşteri: ${order['customerName']}'),
            const SizedBox(height: 2),
            Text('Tarih: ${order['date']}'),
            const SizedBox(height: 2),
            Text('Toplam: ${order['amount']}', 
              style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const Text(
                  'Sipariş Detayları',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: (order['items'] as List).length,
                  itemBuilder: (context, index) {
                    final item = order['items'][index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(item['name'] ?? 'Unknown Item'),
                          ),
                          Text('${item['quantity'] ?? 0} adet'),
                          const SizedBox(width: 16),
                          Text(item['price'] ?? '₺0,00'),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Teslimat Bilgileri',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Adres: ${order['address']}'),
                const SizedBox(height: 4),
                Text('Telefon: ${order['phone']}'),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sipariş Durumu: ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                    order['status'] != 'Teslim Edildi' && order['status'] != 'İptal'
                      ? _buildStatusDropdown(order)
                      : Text(
                          order['status'],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.print, size: 16),
                      label: const Text('Yazdır'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Yazdırma işlemi başlatılıyor...'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                    if (order['status'] != 'İptal' && order['status'] != 'Teslim Edildi')
                      ElevatedButton.icon(
                        icon: const Icon(Icons.cancel, size: 16),
                        label: const Text('İptal Et'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          _showCancelConfirmation(order);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDropdown(Map<String, dynamic> order) {
    List<String> availableStatuses = [];
    
    switch (order['status']) {
      case 'Yeni':
        availableStatuses = ['Yeni', 'Hazırlanıyor', 'İptal'];
        break;
      case 'Hazırlanıyor':
        availableStatuses = ['Hazırlanıyor', 'Kargoda', 'İptal'];
        break;
      case 'Kargoda':
        availableStatuses = ['Kargoda', 'Teslim Edildi', 'İptal'];
        break;
      default:
        availableStatuses = [order['status']];
    }

    return DropdownButton<String>(
      value: order['status'],
      items: availableStatuses.map((String status) {
        Color color;
        switch (status) {
          case 'Yeni':
            color = Colors.blue;
            break;
          case 'Hazırlanıyor':
            color = Colors.orange;
            break;
          case 'Kargoda':
            color = Colors.purple;
            break;
          case 'Teslim Edildi':
            color = Colors.green;
            break;
          case 'İptal':
            color = Colors.red;
            break;
          default:
            color = Colors.grey;
        }
        
        return DropdownMenuItem<String>(
          value: status,
          child: Text(
            status,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        );
      }).toList(),
      onChanged: (String? newValue) async {
        if (newValue != null) {
          if (newValue == 'İptal') {
            _showCancelConfirmation(order);
          } else {
            try {
              final url = '${ApiConfig.orderEndpoint}/${order['id']}';
              if (ApiConfig.debugMode) {
                print('Updating order status: $url, new status: $newValue');
              }
              final response = await http.put(
                Uri.parse(url),
                headers: {
                  'Content-Type': 'application/json',
                  // 'Authorization': 'Bearer your_token_here', // Uncomment and add token if required
                },
                body: jsonEncode({'status': newValue}),
              );

              if (response.statusCode == 200) {
                setState(() {
                  for (var i = 0; i < _orders.length; i++) {
                    if (_orders[i]['id'] == order['id']) {
                      _orders[i]['status'] = newValue;
                      break;
                    }
                  }
                });
              } else {
                if (ApiConfig.debugMode) {
                  print('Failed to update status: ${response.statusCode} - ${response.body}');
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Durum güncelleme başarısız oldu: ${response.statusCode}'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            } catch (e) {
              if (ApiConfig.debugMode) {
                print('Error updating status: $e');
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Hata: $e'),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          }
        }
      },
      underline: Container(
        height: 2,
        color: Colors.blue,
      ),
    );
  }

  void _showCancelConfirmation(Map<String, dynamic> order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sipariş İptali'),
        content: const Text('Bu siparişi iptal etmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            child: const Text('Vazgeç'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          TextButton(
            child: const Text('İptal Et', style: TextStyle(color: Colors.red)),
            onPressed: () async {
              try {
                final url = '${ApiConfig.orderEndpoint}/${order['id']}';
                if (ApiConfig.debugMode) {
                  print('Canceling order: $url');
                }
                final response = await http.put(
                  Uri.parse(url),
                  headers: {
                    'Content-Type': 'application/json',
                    // 'Authorization': 'Bearer your_token_here', // Uncomment and add token if required
                  },
                  body: jsonEncode({'status': 'İptal'}),
                );

                if (response.statusCode == 200) {
                  setState(() {
                    for (var i = 0; i < _orders.length; i++) {
                      if (_orders[i]['id'] == order['id']) {
                        _orders[i]['status'] = 'İptal';
                        break;
                      }
                    }
                  });
                  Navigator.of(context).pop();
                } else {
                  if (ApiConfig.debugMode) {
                    print('Failed to cancel order: ${response.statusCode} - ${response.body}');
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Sipariş iptali başarısız oldu: ${response.statusCode}'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              } catch (e) {
                if (ApiConfig.debugMode) {
                  print('Error canceling order: $e');
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Hata: $e'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}