import 'package:flutter/material.dart';
import 'app_footer.dart';

class SiparislerimPage extends StatefulWidget {
  const SiparislerimPage({super.key});

  @override
  State<SiparislerimPage> createState() => _SiparislerimPageState();
}

class _SiparislerimPageState extends State<SiparislerimPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();
  final List<String> _filterOptions = ['Tümü', 'Yeni', 'Hazırlanıyor', 'Kargoda', 'Teslim Edildi', 'İptal'];
  String _selectedFilter = 'Tümü';
  bool _isFiltering = false;
  
  // Sipariş verileri (gerçek uygulamada bir API'den gelecektir)
  final List<Map<String, dynamic>> _orders = [
    {
      'id': 'SP100432',
      'customerName': 'Ali Yılmaz',
      'date': '23 Nisan 2025',
      'status': 'Yeni',
      'amount': '₺245,90',
      'items': [
        {'name': 'Organik Elma (1kg)', 'quantity': 2, 'price': '₺75,00'},
        {'name': 'Taze Domates (1kg)', 'quantity': 1, 'price': '₺95,90'},
      ],
      'address': 'Atatürk Mah. Cumhuriyet Cad. No:123 Daire:5, Ankara',
      'phone': '0532 123 45 67',
    },
    {
      'id': 'SP100431',
      'customerName': 'Ayşe Demir',
      'date': '22 Nisan 2025',
      'status': 'Hazırlanıyor',
      'amount': '₺356,50',
      'items': [
        {'name': 'Organik Çilek (500g)', 'quantity': 1, 'price': '₺85,00'},
        {'name': 'Taze Roka (1 demet)', 'quantity': 2, 'price': '₺35,75'},
        {'name': 'Organik Bal (850g)', 'quantity': 1, 'price': '₺200,00'},
      ],
      'address': 'Bahçelievler Mah. Gül Sok. No:45 Daire:12, İstanbul',
      'phone': '0533 987 65 43',
    },
    {
      'id': 'SP100430',
      'customerName': 'Mehmet Öz',
      'date': '21 Nisan 2025',
      'status': 'Kargoda',
      'amount': '₺178,25',
      'items': [
        {'name': 'Köy Yumurtası (15 adet)', 'quantity': 1, 'price': '₺85,00'},
        {'name': 'Taze Maydanoz (1 demet)', 'quantity': 1, 'price': '₺18,25'},
        {'name': 'Organik Limon (500g)', 'quantity': 1, 'price': '₺75,00'},
      ],
      'address': 'Yenişehir Mah. Lale Cad. No:78 Daire:3, İzmir',
      'phone': '0535 456 78 90',
    },
    {
      'id': 'SP100429',
      'customerName': 'Zeynep Kaya',
      'date': '20 Nisan 2025',
      'status': 'Teslim Edildi',
      'amount': '₺432,75',
      'items': [
        {'name': 'Organik Ceviz (500g)', 'quantity': 1, 'price': '₺185,00'},
        {'name': 'Köy Peyniri (350g)', 'quantity': 1, 'price': '₺165,50'},
        {'name': 'Taze Dereotu (1 demet)', 'quantity': 2, 'price': '₺41,25'},
      ],
      'address': 'Çiçek Mah. Papatya Sok. No:15 Daire:7, Bursa',
      'phone': '0536 789 01 23',
    },
    {
      'id': 'SP100428',
      'customerName': 'Can Türk',
      'date': '19 Nisan 2025',
      'status': 'İptal',
      'amount': '₺125,50',
      'items': [
        {'name': 'Organik Ispanak (1 demet)', 'quantity': 2, 'price': '₺45,50'},
        {'name': 'Köy Tereyağı (250g)', 'quantity': 1, 'price': '₺80,00'},
      ],
      'address': 'Yıldız Mah. Ay Sok. No:34 Daire:10, Antalya',
      'phone': '0538 234 56 78',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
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
          _buildStatsTab(),
        ],
      ),
      bottomNavigationBar: AppFooter(
        currentIndex: 2, // Siparişlerim sekmesi seçili
        onTabChanged: (index) {
          // Tab değiştiğinde yapılacak işlemler
        },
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
              // Arama alanı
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
              // Filtre seçenekleri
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
        
        // Sipariş listesi
        Expanded(
          child: _filteredOrders.isEmpty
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
                // Sipariş ürünleri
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
                            child: Text(item['name']),
                          ),
                          Text('${item['quantity']} adet'),
                          const SizedBox(width: 16),
                          Text(item['price']),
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
                // Durum güncelleme alanı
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
                // Butonlar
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
    // Mevcut duruma göre sonraki adımlar gösterilir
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
      onChanged: (String? newValue) {
        if (newValue != null) {
          setState(() {
            if (newValue == 'İptal') {
              _showCancelConfirmation(order);
            } else {
              for (var i = 0; i < _orders.length; i++) {
                if (_orders[i]['id'] == order['id']) {
                  _orders[i]['status'] = newValue;
                  break;
                }
              }
            }
          });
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
            onPressed: () {
              setState(() {
                for (var i = 0; i < _orders.length; i++) {
                  if (_orders[i]['id'] == order['id']) {
                    _orders[i]['status'] = 'İptal';
                    break;
                  }
                }
              });
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatsTab() {
    // Durum bazında sipariş sayıları
    final Map<String, int> statusCounts = {};
    for (var order in _orders) {
      final status = order['status'];
      statusCounts[status] = (statusCounts[status] ?? 0) + 1;
    }
    
    // Toplam kazanç hesaplama
    double totalEarnings = 0;
    for (var order in _orders) {
      if (order['status'] != 'İptal') {
        // ₺ işaretini ve virgülü kaldırıp double'a çeviriyoruz
        final amountStr = order['amount'].toString().replaceAll('₺', '').replaceAll(',', '.');
        totalEarnings += double.tryParse(amountStr) ?? 0;
      }
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Özet Kartları
          Row(
            children: [
              _buildStatCard(
                title: 'Toplam Sipariş',
                value: _orders.length.toString(),
                icon: Icons.shopping_basket,
                color: Colors.blue,
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                title: 'Toplam Kazanç',
                value: '₺${totalEarnings.toStringAsFixed(2)}',
                icon: Icons.attach_money,
                color: Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatCard(
                title: 'Bekleyen',
                value: '${(statusCounts['Yeni'] ?? 0) + (statusCounts['Hazırlanıyor'] ?? 0)}',
                icon: Icons.pending_actions,
                color: Colors.orange,
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                title: 'Tamamlanan',
                value: (statusCounts['Teslim Edildi'] ?? 0).toString(),
                icon: Icons.check_circle,
                color: Colors.green,
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          const Text(
            'Sipariş Durumları',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          
          // Durum Çubukları
          ..._filterOptions.where((option) => option != 'Tümü').map((status) {
            final count = statusCounts[status] ?? 0;
            final percentage = _orders.isNotEmpty 
                ? (count / _orders.length * 100).toStringAsFixed(1) 
                : '0';
            
            Color statusColor;
            switch (status) {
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
            
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        status,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        '$count (%$percentage)',
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: _orders.isNotEmpty ? count / _orders.length : 0,
                    backgroundColor: Colors.grey.shade200,
                    color: statusColor,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            );
          }).toList(),
          
          const SizedBox(height: 24),
          // Son hareketler
          const Text(
            'Son Hareketler',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3, // Son 3 hareketi gösteriyoruz
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                if (index >= _orders.length) return const SizedBox();
                
                final order = _orders[index];
                IconData activityIcon;
                String activityText;
                
                switch (order['status']) {
                  case 'Yeni':
                    activityIcon = Icons.add_circle;
                    activityText = 'Yeni sipariş alındı';
                    break;
                  case 'Hazırlanıyor':
                    activityIcon = Icons.pending;
                    activityText = 'Sipariş hazırlanıyor';
                    break;
                  case 'Kargoda':
                    activityIcon = Icons.local_shipping;
                    activityText = 'Sipariş kargoya verildi';
                    break;
                  case 'Teslim Edildi':
                    activityIcon = Icons.check_circle;
                    activityText = 'Sipariş teslim edildi';
                    break;
                  case 'İptal':
                    activityIcon = Icons.cancel;
                    activityText = 'Sipariş iptal edildi';
                    break;
                  default:
                    activityIcon = Icons.info;
                    activityText = 'Durum güncellendi';
                }
                
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.withOpacity(0.2),
                    child: Icon(activityIcon, color: Colors.blue),
                  ),
                  title: Text(
                    '$activityText: ${order['id']}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${order['customerName']} - ${order['date']}'),
                );
              },
            ),
          ),
          
          const SizedBox(height: 24),
          // Excel'e aktarma butonu
          Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.download),
              label: const Text('Raporu İndir (Excel)'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Rapor indiriliyor...'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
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
                    title,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Icon(icon, color: color),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}