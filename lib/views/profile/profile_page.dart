// lib/views/profile/profile_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controllers/auth_controller.dart';
import '../auth/login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _username = "Loading...";
  File? _imageFile; // Variabel untuk menampung foto yang dipilih

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // Ambil data Username dari Shared Preferences
  void _loadProfile() async {
    String user = await AuthController.getCurrentUser();
    setState(() {
      _username = user;
    });
  }

  // Fungsi Image Picker (Kamera/Galeri) [cite: 54]
  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  // Munculkan pilihan mau ambil foto darimana
  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Ambil dari Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Ambil dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Fungsi Logout [cite: 55]
  void _handleLogout() async {
    await AuthController.logout(); // Hapus sesi
    if (mounted) {
      // Navigasi ke Login dan hapus semua rute sebelumnya
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (c) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile Saya")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // --- Bagian Foto Profil ---
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage:
                      _imageFile != null ? FileImage(_imageFile!) : null,
                  child: _imageFile == null
                      ? const Icon(Icons.person, size: 60, color: Colors.grey)
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              const Text("Ketuk foto untuk mengubah",
                  style: TextStyle(color: Colors.blue)),

              const SizedBox(height: 30),

              // --- Bagian Data Diri [cite: 53] ---
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildProfileItem("Nama Lengkap",
                          "Nama Anda Disini"), // Ganti dengan nama asli
                      const Divider(),
                      _buildProfileItem(
                          "NIM", "123456789"), // Ganti dengan NIM asli
                      const Divider(),
                      _buildProfileItem(
                          "Username", _username), // Dinamis dari SharedPrefs
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // --- Tombol Logout ---
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _handleLogout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text("Logout"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // Widget kecil untuk baris data profil agar rapi
  Widget _buildProfileItem(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }
}
