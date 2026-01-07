import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../styleClasslar.dart';

class AdminAnaSayfa extends StatefulWidget {
  const AdminAnaSayfa({super.key});

  @override
  State<AdminAnaSayfa> createState() => _AdminAnaSayfaState();
}

class _AdminAnaSayfaState extends State<AdminAnaSayfa> {
  final _adController = TextEditingController();
  final _emailController = TextEditingController();
  final _sifreController = TextEditingController();
  final _tcController = TextEditingController();

  String _secilenUzmanlik = "Genel Diş Hekimi";
  final List<String> _uzmanliklar = [
    "Genel Diş Hekimi",
    "Ortodontist",
    "Çene Cerrahı",
    "Pedodontist (Çocuk)",
    "İmplant Uzmanı"
  ];

  bool _isLoading = false;

  Future<void> _doktorEkle() async {
    // 1. BOŞ ALAN KONTROLÜ
    if (_adController.text.isEmpty || _emailController.text.isEmpty || _sifreController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lütfen tüm alanları doldurun.")));
      return;
    }

    // 2. DOMAIN KONTROLÜ (YENİ EKLENDİ)
    // Girilen e-posta @novadental.com ile bitmiyor ise işlemi durdur.
    if (!_emailController.text.trim().endsWith('@novadental.com')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Hata: Sadece '@novadental.com' uzantılı kurumsal mailler eklenebilir!"),
            backgroundColor: Colors.red
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    FirebaseApp? secondaryApp;

    try {
      // Mevcut oturumu korumak için ikincil uygulama başlatılıyor
      secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: Firebase.app().options,
      );

      // İkincil uygulama üzerinden yeni doktor oluşturuluyor
      UserCredential userCredential = await FirebaseAuth.instanceFor(app: secondaryApp)
          .createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _sifreController.text.trim(),
      );

      String uid = userCredential.user!.uid;

      // Firestore'a kayıt
      await FirebaseFirestore.instance.collection('Doktorlar').doc(uid).set({
        'id': uid,
        'ad': _adController.text.trim(),
        'email': _emailController.text.trim(),
        'uzmanlik': _secilenUzmanlik,
        'tcKimlik': _tcController.text.trim(),
        'fotoUrl': "",
        'rol': 'doktor',
        'kayitTarihi': FieldValue.serverTimestamp(),
      });

      // İkincil uygulamayı temizle (İşimiz bitti)
      await secondaryApp.delete();
      secondaryApp = null; // null'a çekelim ki finally bloğunda tekrar silmeye çalışmasın

      if (mounted) {
        // Başarı mesajı
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Doktor başarıyla oluşturuldu! Panelden çıkılıyor..."), backgroundColor: Colors.green),
        );

        // 3. PANELİ KAPATMA (YENİ EKLENDİ)
        // İşlem başarılı olduğu için Admin Paneli sayfasını kapatıp Ayarlar'a dönüyoruz.
        Navigator.pop(context);
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e"), backgroundColor: Colors.red));
    } finally {
      // Olası bir hata durumunda app silinmediyse burada sil
      if (secondaryApp != null) {
        await secondaryApp.delete();
      }

      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Yönetici Paneli"),
        backgroundColor: Renkler.kKoyuMavi,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  Icon(Icons.security, color: Colors.orange),
                  SizedBox(width: 10),
                  Expanded(child: Text("Yönetici modundasınız. Eklenen doktorlar veritabanına kaydedilir.", style: TextStyle(fontSize: 12))),
                ],
              ),
            ),
            SizedBox(height: 20),
            Text("Yeni Doktor Kaydı", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Renkler.kAntrasit)),
            const Divider(),
            const SizedBox(height: 10),

            _buildTextField(_adController, "Doktor Adı Soyadı", Icons.person),
            const SizedBox(height: 10),
            _buildTextField(_tcController, "TC Kimlik No", Icons.badge, keyboard: TextInputType.number),
            const SizedBox(height: 10),

            // Mail alanında kullanıcıya ipucu vermek için hintText ve helperText ekledim
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: "E-posta Adresi",
                hintText: "isim@novadental.com",
                helperText: "* Zorunlu: @novadental.com ile bitmeli", // Kullanıcıyı uyarır
                helperStyle: TextStyle(color: Colors.red[300], fontSize: 11),
                prefixIcon: Icon(Icons.email, color: Renkler.kKoyuMavi),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),

            const SizedBox(height: 10),
            _buildTextField(_sifreController, "Geçici Şifre", Icons.vpn_key),
            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _secilenUzmanlik,
                  isExpanded: true,
                  items: _uzmanliklar.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _secilenUzmanlik = newValue!;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Renkler.kYesilRenk),
                onPressed: _isLoading ? null : _doktorEkle,
                icon: _isLoading ? const SizedBox() : const Icon(Icons.add_circle, color: Colors.white),
                label: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Doktoru Kaydet", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Renkler.kKoyuMavi),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}