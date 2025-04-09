import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import 'home_screen.dart'; // HomeScreen'i dahil edin

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Image.asset('assets/image/logo.png', height: 100),
            const SizedBox(height: 20),
            Text('KAYIT OL', style: GoogleFonts.openSans(fontSize: 24, color: primaryColor, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            
            // İsim
            TextField(
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.person, color: primaryColor),
                labelText: 'Ad Soyad',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            
            // Numara
            TextField(
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.phone, color: primaryColor),
                labelText: 'Numara',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            
            // Email
            TextField(
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.email, color: primaryColor),
                labelText: 'E-posta',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            
            // Şifre
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.lock, color: primaryColor),
                labelText: 'Şifre',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),
            
            // İleri Butonu
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () {
                  // İleri butonu HomeScreen'e yönlendirecek
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                  );
                },
                child: const Text('İLERLE', style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),
            
            // Giriş Yap Seçeneği
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Hesabın var mı?', style: TextStyle(color: Colors.black)),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text('Giriş yap!', style: TextStyle(color: primaryColor)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}