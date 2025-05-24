// AdresEkleDuzenlePage.dart
import 'package:flutter/material.dart';

class AdresEkleDuzenlePage extends StatefulWidget {
  final Map<String, dynamic>? adres;

  const AdresEkleDuzenlePage({super.key, this.adres});

  @override
  State<AdresEkleDuzenlePage> createState() => _AdresEkleDuzenlePageState();
}

class _AdresEkleDuzenlePageState extends State<AdresEkleDuzenlePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _baslikController;
  late TextEditingController _adresController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.adres != null;
    _baslikController = TextEditingController(text: _isEditing ? widget.adres!['baslik'] : '');
    _adresController = TextEditingController(text: _isEditing ? widget.adres!['adres'] : '');
  }

  @override
  void dispose() {
    _baslikController.dispose();
    _adresController.dispose();
    super.dispose();
  }

  void _kaydet() {
    if (_formKey.currentState!.validate()) {
      final yeniAdres = {
        'baslik': _baslikController.text,
        'adres': _adresController.text,
        'varsayilan': _isEditing ? widget.adres!['varsayilan'] : false, // Mevcut varsayılan durumunu koru veya yeni için false yap
      };
      Navigator.pop(context, yeniAdres);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Adresi Düzenle' : 'Yeni Adres Ekle'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _baslikController,
                decoration: const InputDecoration(labelText: 'Başlık (Ev, İş vb.)'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Başlık boş bırakılamaz.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _adresController,
                decoration: const InputDecoration(labelText: 'Adres'),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Adres boş bırakılamaz.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _kaydet,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(_isEditing ? 'Güncelle' : 'Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}