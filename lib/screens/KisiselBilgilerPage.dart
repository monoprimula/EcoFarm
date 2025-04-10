// KisiselBilgilerPage.dart
import 'package:flutter/material.dart';

class KisiselBilgilerPage extends StatefulWidget {
  const KisiselBilgilerPage({super.key});

  @override
  State<KisiselBilgilerPage> createState() => _KisiselBilgilerPageState();
}

class _KisiselBilgilerPageState extends State<KisiselBilgilerPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _adController = TextEditingController(text: "Ahmet");
  final TextEditingController _soyadController = TextEditingController(text: "Çiftçi");
  final TextEditingController _telefonController = TextEditingController(text: "0555 123 4567");
  final TextEditingController _emailController = TextEditingController(text: "ahmet@email.com");

  @override
  void dispose() {
    _adController.dispose();
    _soyadController.dispose();
    _telefonController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kişisel Bilgiler'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildTextField(_adController, 'Ad', TextInputType.name),
              const SizedBox(height: 16),
              _buildTextField(_soyadController, 'Soyad', TextInputType.name),
              const SizedBox(height: 16),
              _buildTextField(_telefonController, 'Telefon', TextInputType.phone),
              const SizedBox(height: 16),
              _buildTextField(_emailController, 'E-posta', TextInputType.emailAddress),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      // Bilgileri kaydet
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Bilgileriniz güncellendi')),
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, TextInputType keyboardType) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        filled: true,
        fillColor: Colors.grey[100],
      ),
      keyboardType: keyboardType,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '$label boş olamaz';
        }
        return null;
      },
    );
  }
}
