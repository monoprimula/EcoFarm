// KisiselBilgilerPage.dart
import 'package:flutter/material.dart';
import '../services/user_service.dart';

class KisiselBilgilerPage extends StatefulWidget {
  const KisiselBilgilerPage({super.key});

  @override
  State<KisiselBilgilerPage> createState() => _KisiselBilgilerPageState();
}

class _KisiselBilgilerPageState extends State<KisiselBilgilerPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _adSoyadController = TextEditingController();
  final TextEditingController _telefonController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final username = await UserService.getUsername();
      final phone = await UserService.getPhone();
      final email = await UserService.getEmail();

      setState(() {
        _adSoyadController.text = username ?? '';
        _telefonController.text = phone ?? '';
        _emailController.text = email ?? '';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bilgiler yüklenirken hata oluştu: $e')),
      );
    }
  }

  @override
  void dispose() {
    _adSoyadController.dispose();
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildTextField(_adSoyadController, 'Ad Soyad', TextInputType.name),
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