import 'package:flutter/material.dart';

class DegerlendirmelerimPage extends StatefulWidget {
  const DegerlendirmelerimPage({super.key});

  @override
  _DegerlendirmelerimPageState createState() => _DegerlendirmelerimPageState();
}

class _DegerlendirmelerimPageState extends State<DegerlendirmelerimPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> degerlendirmeler = [
    {
      'urunAdi': 'Organik Domates (1 kg)',
      'satici': 'Mevsim Çiftliği',
      'puan': 5,
      'yorum': 'Çok taze ve lezzetli domatesler. Kesinlikle tekrar alacağım.',
      'tarih': '12 Mart 2025',
      'urunResmi': 'assets/domates.png',
    },
  ];

  final List<Map<String, dynamic>> saticilar = [
    {
      'isim': 'Mevsim Çiftliği',
      'urun': 'Organik Sebze & Meyve',
      'takipci': '458',
      'resim': 'assets/satici1.png',
      'konum': 'Antalya',
      'puan': 4,
      'yorum': 'Ürünler çok taze ve kaliteli.',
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Değerlendirmelerim'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Ürünlerim'),
            Tab(text: 'Satıcılar'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _urunDegerlendirmeleri(),
          _saticiDegerlendirmeleri(),
        ],
      ),
    );
  }

  Widget _urunDegerlendirmeleri() {
    return degerlendirmeler.isEmpty
        ? const Center(child: Text('Henüz ürün yorumu yapmadınız'))
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: degerlendirmeler.length,
            itemBuilder: (context, index) {
              final degerlendirme = degerlendirmeler[index];
              return DegerlendirmeKarti(
                degerlendirme: degerlendirme,
                onEdit: () => _duzenleDegerlendirme(context, degerlendirme),
                onDelete: () => _silDegerlendirme(index),
              );
            },
          );
  }

  Widget _saticiDegerlendirmeleri() {
    return saticilar.isEmpty
        ? const Center(child: Text('Henüz satıcı derecelendirmesi yapmadınız'))
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: saticilar.length,
            itemBuilder: (context, index) {
              final satici = saticilar[index];
              return SaticiKarti(
                satici: satici,
                onEdit: () => _duzenleDegerlendirme(context, satici),
                onDelete: () => _silDegerlendirme(index),
              );
            },
          );
  }

  void _duzenleDegerlendirme(BuildContext context, Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Değerlendirmeyi Düzenle'),
          content: TextField(
            decoration: const InputDecoration(hintText: 'Yorumunuzu güncelleyin'),
            controller: TextEditingController(text: item['yorum']),
            maxLines: 4,
            onChanged: (value) {
              setState(() {
                item['yorum'] = value;
              });
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Vazgeç'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Değerlendirme güncellendi'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
  }

  void _silDegerlendirme(int index) {
    setState(() {
      degerlendirmeler.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Değerlendirme silindi'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

class DegerlendirmeKarti extends StatelessWidget {
  final Map<String, dynamic> degerlendirme;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const DegerlendirmeKarti({
    super.key,
    required this.degerlendirme,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      fit: BoxFit.cover,
                      image: AssetImage(degerlendirme['urunResmi']),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        degerlendirme['urunAdi'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Satıcı: ${degerlendirme['satici']}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  degerlendirme['tarih'],
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: List.generate(5, (index) {
                return Icon(
                  index < degerlendirme['puan'] ? Icons.star : Icons.star_border,
                  color: index < degerlendirme['puan'] ? Colors.amber : Colors.grey,
                  size: 18,
                );
              }),
            ),
            const SizedBox(height: 8),
            Text(
              degerlendirme['yorum'],
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Düzenle'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[700],
                  ),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Sil'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SaticiKarti extends StatelessWidget {
  final Map<String, dynamic> satici;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SaticiKarti({
    super.key,
    required this.satici,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 80,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      fit: BoxFit.cover,
                      image: AssetImage(satici['resim']),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        satici['isim'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        satici['urun'],
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            satici['konum'],
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            Icons.people,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${satici['takipci']} takipçi',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: List.generate(5, (index) {
                return Icon(
                  index < satici['puan'] ? Icons.star : Icons.star_border,
                  color: index < satici['puan'] ? Colors.amber : Colors.grey,
                  size: 18,
                );
              }),
            ),
            const SizedBox(height: 8),
            Text(
              satici['yorum'],
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Düzenle'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[700],
                  ),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Sil'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}