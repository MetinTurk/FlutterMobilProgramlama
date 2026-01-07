import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../service/auth_service.dart';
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
  bool _gizlilikKabul = false; // Varsayılan olarak false

  // Yükleniyor durumu
  bool _isLoading = false;

  // Servisler
  final AuthService _authService = AuthService();
  final DateFormat _tarihFormatlayici = DateFormat('dd/MM/yyyy');

  // --- SÖZLEŞME PENCERESİ (POP-UP) ---
  void _sozlesmePenceresiniAc() {
    showDialog(
      context: context,
      barrierDismissible: false, // Boşluğa tıklayınca kapanmasın, seçim yapsın
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Gizlilik Politikası", style: TextStyle(color: Renkler.kAntrasit, fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(
                icon: Icon(Icons.close, color: Colors.red),
                onPressed: () {
                  // Çarpıya basınca kapat ve onaylama
                  Navigator.of(context).pop();
                  setState(() {
                    _gizlilikKabul = false;
                  });
                },
              )
            ],
          ),
          content: Container(
            height: 300, // İçerik uzunsa kaydırılabilir olsun diye yükseklik verdik
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Nova Dental Diş Polikliniği KVKK ve Gizlilik Sözleşmesi\n\n"
                        "1. Taraflar\n"
                        "Bu sözleşme Nova Dental ile kullanıcı arasında yapılmıştır.\n\n"
                        "2. Verilerin Korunması\n"
                        "Kişisel verileriniz (Ad, Soyad, Doğum Tarihi, E-posta vb.) güvenli sunucularda saklanmakta olup üçüncü şahıslarla paylaşılmayacaktır.\n\n"
                        "3. Kullanım Amacı\n"
                        "Verileriniz sadece randevu oluşturma ve sağlık hizmeti takibi amacıyla kullanılacaktır.\n\n"
                        "4. Yasal Haklar\n"
                        "Kullanıcı dilediği zaman verilerinin silinmesini talep edebilir.\n\n",
                    style: TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Renkler.kKoyuMavi,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () {
                  // Onaylıyorum'a basınca:
                  Navigator.of(context).pop(); // Pencereyi kapat
                  setState(() {
                    _gizlilikKabul = true; // Tik işaretini koy
                  });
                },
                child: Text("Okudum, Onaylıyorum", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        );
      },
    );
  }

  // --- KAYIT FONKSİYONU ---
  Future<void> _kayitOl() async {
    // 1. Validasyonlar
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

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.registerPatient(
        ad: _adController.text.trim(),
        soyad: _soyadController.text.trim(),
        email: _emailController.text.trim(),
        password: _sifreController.text.trim(),
        cinsiyet: _cinsiyetKadin ? "Kadın" : "Erkek",
        dogumTarihi: _tarihFormatlayici.format(_secilenTarih!),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Kayıt başarılı! Giriş yapabilirsiniz."),
            backgroundColor: Renkler.kYesilRenk,
          ),
        );
        Navigator.of(context).pop();
      }

    } catch (e) {
      if (mounted) {
        _hataGoster(e.toString());
      }
    } finally {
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
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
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
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Renkler.kAntrasit),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          "Kayıt Ol",
          style: TextStyle(color: Renkler.kAntrasit, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(15.0),
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage("girisEkraniResimler/hastakayit.png"), // Resim yoksa hata verebilir, kontrol et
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
              _buildTextField(_emailController, "E-posta Adresiniz", keyboard: TextInputType.emailAddress),
              SizedBox(height: 12),
              _buildTextField(_sifreController, "Şifre Oluştur", obscure: true),
              SizedBox(height: 12),
              _buildTextField(_sifreTekrarController, "Şifreyi Tekrar Girin", obscure: true),
              SizedBox(height: 12),

              _buildCinsiyetSwitch(),
              SizedBox(height: 12),

              _buildTarihSecici(context),
              SizedBox(height: 20),

              _buildGizlilikCheckbox(),
              SizedBox(height: 20),

              // --- KAYIT BUTONU ---
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  // Eğer Gizlilik kabul edilmediyse VEYA Yükleniyorsa buton tıklanamaz (null)
                  onPressed: (_gizlilikKabul && !_isLoading) ? _kayitOl : null,

                  style: ElevatedButton.styleFrom(
                    // Buton aktifse Mavi, Pasifse Gri
                    backgroundColor: _gizlilikKabul ? Renkler.kKoyuMavi : Colors.grey,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                  ),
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
                ),
              ),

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

  // --- WIDGETLAR ---

  Widget _buildTextField(TextEditingController controller, String hintText,
      {bool obscure = false, TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: Renkler.kAcikGri.withOpacity(0.9),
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
          Text("Cinsiyetiniz:", style: TextStyle(color: Colors.black54, fontSize: 16)),
          Row(
            children: [
              Text(
                _cinsiyetKadin ? "Kadın" : "Erkek",
                style: TextStyle(color: Renkler.kAntrasit, fontWeight: FontWeight.bold, fontSize: 16),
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
              _secilenTarih == null ? "Doğum Tarihiniz" : _tarihFormatlayici.format(_secilenTarih!),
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
    return GestureDetector(
      // Yazıya tıklayınca da popup açılsın
      onTap: () {
        if (!_gizlilikKabul) {
          _sozlesmePenceresiniAc();
        } else {
          setState(() {
            _gizlilikKabul = false;
          });
        }
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Checkbox(
            value: _gizlilikKabul,
            onChanged: (value) {
              if (value == true) {
                // Eğer kullanıcı kutuyu işaretlemek isterse -> POPUP AÇ
                _sozlesmePenceresiniAc();
              } else {
                // Eğer kullanıcı işareti kaldırmak isterse -> DİREKT KALDIR
                setState(() {
                  _gizlilikKabul = false;
                });
              }
            },
            activeColor: Renkler.kKoyuMavi,
          ),
          Flexible(
            child: Text(
              "Gizlilik politikasını okudum ve kabul ediyorum.",
              style: TextStyle(color: Renkler.kPasifMetin, decoration: TextDecoration.underline),
            ),
          ),
        ],
      ),
    );
  }
}