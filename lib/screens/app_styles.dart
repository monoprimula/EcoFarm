import 'package:flutter/material.dart';

class AppStyles {
  // AppBar stilleri
  static const appBarTitleStyle = TextStyle(
    fontWeight: FontWeight.bold,
    color: Colors.blue,
    fontSize: 20,
  );

  static const appBarBackgroundColor = Color(0xFFA5D6A7);
  static const appBarIconTheme = IconThemeData(color: Colors.blue);

  // Text stilleri
  static const sectionTitleStyle = TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 16,
  );

  static const productStatusTextStyle = TextStyle(
    color: Colors.white,
    fontSize: 12,
  );

  // Button stilleri
  static final primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: Colors.blue,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
    minimumSize: const Size(double.infinity, 50),
  );

  static const buttonTextStyle = TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );

  // Input stilleri
  static InputDecoration inputDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  // Card stilleri
  static const cardMargin = EdgeInsets.symmetric(vertical: 8);
  static const cardElevation = 2.0;

  // Container stilleri
  static BoxDecoration imageContainerDecoration = BoxDecoration(
    color: Colors.grey.shade200,
    borderRadius: BorderRadius.circular(10),
  );

  // Dropdown stilleri
  static BoxDecoration dropdownDecoration = BoxDecoration(
    border: Border.all(color: Colors.grey.shade400),
    borderRadius: BorderRadius.circular(10),
  );

  // Renkler
  static Color getStatusColor(String status) {
    switch (status) {
      case 'Aktif':
        return Colors.green;
      case 'Tükenen':
        return Colors.orange;
      case 'İndirimde':
        return Colors.purple;
      case 'Pasif':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }
}