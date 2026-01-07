import 'package:dis_polikinlik_randevu_sistemi/adminPanel/AdminAnaSayfa.dart';
import 'package:dis_polikinlik_randevu_sistemi/styleClasslar.dart';
import 'package:flutter/material.dart';

class AdminGiris extends StatefulWidget {
  const AdminGiris({super.key});

  @override
  State<AdminGiris> createState() => _AdminGirisState();
}

class _AdminGirisState extends State<AdminGiris> {
  final _emailController = TextEditingController();
  final _sifreController = TextEditingController();

  void _adminGirisYap() {
    // Admin kullanıcı adı: admin@novadental.com
    // Admin şifresi: 123456

    if (_emailController.text == "admin@novadental.com" && _sifreController.text == "123456") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AdminAnaSayfa()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Hatalı yönetici bilgisi!"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Yönetici Girişi"),
          centerTitle: true,
          backgroundColor: Renkler.kKoyuMavi
      ),
      // --- DÜZELTME BURADA BAŞLIYOR ---
      body: Center( // İçeriği ortalar
        child: SingleChildScrollView( // Klavye açılınca kaydırmayı sağlar
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.admin_panel_settings, size: 80, color: Renkler.kKoyuMavi),
              const SizedBox(height: 20),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: "Yönetici E-posta",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _sifreController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Yönetici Şifre",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Renkler.kKoyuMavi,
                      padding: const EdgeInsets.all(15)
                  ),
                  onPressed: _adminGirisYap,
                  child: const Text(
                      "Yönetim Paneline Gir",
                      style: TextStyle(color: Colors.white, fontSize: 16)
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}