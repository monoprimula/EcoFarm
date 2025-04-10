import 'package:flutter/material.dart';

class TakipEttigimSaticilarPage extends StatefulWidget {
  const TakipEttigimSaticilarPage({super.key});

  @override
  _TakipEttigimSaticilarPageState createState() => _TakipEttigimSaticilarPageState();
}

class _TakipEttigimSaticilarPageState extends State<TakipEttigimSaticilarPage> {
  final List<Map<String, dynamic>> _saticilar = [
    {
      'isim': 'Mevsim Çiftliği',
      'urun': 'Organik Sebze & Meyve',
      'takipci': '458',
      'resim': 'assets/satici1.png',
      'konum': 'Antalya',
    },
    {
      'isim': 'Bereket Bağları',
      'urun': 'Üzüm & Meyve',
      'takipci': '327',
      'resim': 'assets/satici2.png',
      'konum': 'İzmir',
    },
    {
      'isim': 'Doğal Köy Ürünleri',
      'urun': 'Süt Ürünleri',
      'takipci': '562',
      'resim': 'assets/satici3.png',
      'konum': 'Bolu',
    },
    {
      'isim': 'Anadolu Lezzetleri',
      'urun': 'Kuru Yemiş & Bakliyat',
      'takipci': '215',
      'resim': 'assets/satici4.png',
      'konum': 'Konya',
    },
    {
      'isim': 'Yeşil Bahçe',
      'urun': 'Taze Sebzeler',
      'takipci': '389',
      'resim': 'assets/satici5.png',
      'konum': 'Bursa',
    },
  ];

  late List<Map<String, dynamic>> _filteredSaticilar; 
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredSaticilar = _saticilar;
    _searchController.addListener(_search);
  }

  void _search() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredSaticilar = _saticilar.where((satici) {
        final isim = satici['isim'].toLowerCase();
        final urun = satici['urun'].toLowerCase();
        return isim.contains(query) || urun.contains(query);
      }).toList();
    });
  }

  void _removeSatici(int index) {
    setState(() {
      _filteredSaticilar.removeAt(index);
    });
    if (_filteredSaticilar.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Henüz takip ettiğiniz satıcı yok'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Takip Ettiğim Satıcılar'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Satıcı ara...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          Expanded(
            child: _filteredSaticilar.isEmpty
                ? const Center(child: Text('Henüz takip ettiğiniz satıcı yok'))
                : ListView.builder(
                    itemCount: _filteredSaticilar.length,
                    itemBuilder: (context, index) {
                      final satici = _filteredSaticilar[index];
                      return SaticiKarti(
                        satici: satici,
                        onTakipCik: () => _removeSatici(index),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class SaticiKarti extends StatelessWidget {
  final Map<String, dynamic> satici;
  final VoidCallback onTakipCik;

  const SaticiKarti({
    super.key,
    required this.satici,
    required this.onTakipCik,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: AssetImage(satici['resim']),
              backgroundColor: Colors.grey[200],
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
            TextButton(
              onPressed: onTakipCik,
              style: TextButton.styleFrom(
                backgroundColor: Colors.red[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                foregroundColor: Colors.red,
              ),
              child: const Text(
                'Takipten Çıkar',
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}