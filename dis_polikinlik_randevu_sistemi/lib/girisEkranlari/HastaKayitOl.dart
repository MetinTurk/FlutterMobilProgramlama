import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Firebase Auth eklendi
import '../service/auth_service.dart'; // Az önce yazdığımız servisi import et
import '../styleClasslar.dart';

class Hastakayitol extends StatefulWidget {
  const Hastakayitol({super.key});

  @override
  State<Hastakayitol> createState() => _HastakayitolState();
}

class _HastakayitolState extends State<Hastakayitol> {
  // Controllerlar
  final _adController = TextEditingController();
  final _soyadController = TextEditingController();
  final _emailController = TextEditingController();
  final _sifreController = TextEditingController();
  final _sifreTekrarController = TextEditingController();

  // Değişkenler
  bool _cinsiyetKadin = true;
  DateTime? _secilenTarih;
  bool _gizlilikKabul = false;

  // YENİ: Yükleniyor durumu kontrolü için
  bool _isLoading = false;

  // Servis çağırma
  final AuthService _authService = AuthService();
  final DateFormat _tarihFormatlayici = DateFormat('dd/MM/yyyy');

  // --- KAYIT FONKSİYONU ---
  Future<void> _kayitOl() async {
    // 1. Validasyonlar (Kontroller)
    if (!_gizlilikKabul) {
      _hataGoster("Lütfen gizlilik politikasını kabul edin.");
      return;
    }

    if (_sifreController.text != _sifreTekrarController.text) {
      _hataGoster("Şifreler uyuşmuyor!");
      return;
    }

    if (_adController.text.isEmpty ||
        _soyadController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _sifreController.text.isEmpty ||
        _secilenTarih == null) {
      _hataGoster("Lütfen tüm alanları doldurun.");
      return;
    }

    // 2. Yükleniyor animasyonunu başlat
    setState(() {
      _isLoading = true;
    });

    try {
      // 3. Servise verileri gönder
      await _authService.registerPatient(
        ad: _adController.text.trim(),
        soyad: _soyadController.text.trim(),
        email: _emailController.text.trim(),
        password: _sifreController.text.trim(),
        cinsiyet: _cinsiyetKadin ? "Kadın" : "Erkek", // Veritabanına String olarak kaydedelim
        dogumTarihi: _tarihFormatlayici.format(_secilenTarih!),
      );

      // 4. Başarılı ise kullanıcıya bildir ve sayfayı kapat
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Kayıt başarılı! Giriş yapabilirsiniz."),
            backgroundColor: Renkler.kYesilRenk,
          ),
        );
        Navigator.of(context).pop(); // Giriş sayfasına geri dön
      }

    } catch (e) {
      // 5. Hata varsa göster
      if (mounted) {
        _hataGoster(e.toString());
      }
    } finally {
      // 6. İşlem bitince yükleniyor animasyonunu durdur
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _hataGoster(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mesaj), backgroundColor: Colors.red),
    );
  }

  Future<void> _dogumTarihiSec(BuildContext context) async {
    final DateTime? secilen = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)), // Varsayılan 18 yaş öncesi
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (secilen != null && secilen != _secilenTarih) {
      setState(() {
        _secilenTarih = secilen;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var ekranBilgisi = MediaQuery.of(context);
    final double ekranGenisligi = ekranBilgisi.size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0, // 1 yerine 0 daha temiz durur
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Renkler.kAntrasit),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          "Kayıt Ol",
          style: TextStyle(
              color: Renkler.kAntrasit, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(15.0),
          // Arka plan resmi varsa decoration kalsın, yoksa hata verebilir.
          // Eğer resim dosyan yoksa burayı Colors.white yapabilirsin.
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage("girisEkraniResimler/hastakayit.png"),
              fit: BoxFit.cover,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: ekranGenisligi * 0.40,
                child: Image.asset("girisEkraniResimler/novadental.png"),
              ),
              Text(
                "Gülümsemenize Değer Katıyoruz",
                style: TextStyle(color: Renkler.kPasifMetin, fontSize: 15),
              ),
              SizedBox(height: 30),

              _buildTextField(_adController, "Adınız"),
              SizedBox(height: 12),
              _buildTextField(_soyadController, "Soyadınız"),
              SizedBox(height: 12),
              _buildTextField(_emailController, "E-posta Adresiniz",
                  keyboard: TextInputType.emailAddress),
              SizedBox(height: 12),
              _buildTextField(_sifreController, "Şifre Oluştur", obscure: true),
              SizedBox(height: 12),
              _buildTextField(_sifreTekrarController, "Şifreyi Tekrar Girin",
                  obscure: true),
              SizedBox(height: 12),

              _buildCinsiyetSwitch(),
              SizedBox(height: 12),

              _buildTarihSecici(context),
              SizedBox(height: 20),

              _buildGizlilikCheckbox(),
              SizedBox(height: 20),

              // --- KAYIT BUTONU (Yükleniyor kontrolü eklendi) ---
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _kayitOl, // Yüklenirken tıklamayı kapat
                  child: _isLoading
                      ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  )
                      : const Text(
                    "Kayıt Ol",
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Renkler.kKoyuMavi,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                  ),
                ),
              ),
              // --------------------------------------------------

              SizedBox(height: 10),

              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  "Zaten hesabın var mı? Giriş yap",
                  style: TextStyle(
                    color: Renkler.kKoyuMavi,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper Widgetlar aynen kaldı
  Widget _buildTextField(TextEditingController controller, String hintText,
      {bool obscure = false, TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: Renkler.kAcikGri.withOpacity(0.9), // Okunurluk için opaklığı artırdım
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12.0)),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      ),
    );
  }

  Widget _buildCinsiyetSwitch() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: Renkler.kAcikGri.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Cinsiyetiniz:",
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
          Row(
            children: [
              Text(
                _cinsiyetKadin ? "Kadın" : "Erkek",
                style: TextStyle(
                    color: Renkler.kAntrasit,
                    fontWeight: FontWeight.bold,
                    fontSize: 16),
              ),
              Switch(
                value: _cinsiyetKadin,
                onChanged: (value) {
                  setState(() {
                    _cinsiyetKadin = value;
                  });
                },
                activeColor: Renkler.kKoyuMavi,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTarihSecici(BuildContext context) {
    return InkWell(
      onTap: () => _dogumTarihiSec(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: Renkler.kAcikGri.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _secilenTarih == null
                  ? "Doğum Tarihiniz"
                  : _tarihFormatlayici.format(_secilenTarih!),
              style: TextStyle(
                color: _secilenTarih == null ? Colors.black54 : Renkler.kAntrasit,
                fontSize: 16,
                fontWeight: _secilenTarih == null ? FontWeight.normal : FontWeight.bold,
              ),
            ),
            Icon(Icons.calendar_today_outlined, color: Renkler.kKoyuMavi),
          ],
        ),
      ),
    );
  }

  Widget _buildGizlilikCheckbox() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Checkbox(
          value: _gizlilikKabul,
          onChanged: (value) {
            setState(() {
              _gizlilikKabul = value ?? false;
            });
          },
          activeColor: Renkler.kKoyuMavi,
        ),
        Flexible(
          child: Text(
            "Gizlilik politikasını okudum ve kabul ediyorum.",
            style: TextStyle(
              color: Renkler.kPasifMetin,
            ),
          ),
        ),
      ],
    );
  }
}