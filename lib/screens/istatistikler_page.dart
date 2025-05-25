import 'package:flutter/material.dart';

class IstatistiklerPage extends StatelessWidget {
  final List<Map<String, dynamic>> orders;

  const IstatistiklerPage({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    // Durum bazında sipariş sayıları
    final Map<String, int> statusCounts = {};
    for (var order in orders) {
      final status = order['status'];
      statusCounts[status] = (statusCounts[status] ?? 0) + 1;
    }
    
    // Toplam kazanç hesaplama
    double totalEarnings = 0;
    for (var order in orders) {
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
                value: orders.length.toString(),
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
          ...['Yeni', 'Hazırlanıyor', 'Kargoda', 'Teslim Edildi', 'İptal'].map((status) {
            final count = statusCounts[status] ?? 0;
            final percentage = orders.isNotEmpty 
                ? (count / orders.length * 100).toStringAsFixed(1) 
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
                    value: orders.isNotEmpty ? count / orders.length : 0,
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
              itemCount: orders.length > 3 ? 3 : orders.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final order = orders[index];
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