import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dis_polikinlik_randevu_sistemi/Doktor.dart';
import 'package:dis_polikinlik_randevu_sistemi/doktorAnasayfa/doktorBottomNavigation.dart';
import 'package:dis_polikinlik_randevu_sistemi/styleClasslar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Doktorgiris extends StatefulWidget {
  const Doktorgiris({super.key});

  @override
  State<Doktorgiris> createState() => _DoktorgirisState();
}

class _DoktorgirisState extends State<Doktorgiris> {
  // Controller isimleri
  var tfEmail = TextEditingController();
  var tfsifre = TextEditingController();

  // Yükleniyor animasyonu
  bool isLoading = false;

  // Giriş Fonksiyonu
  Future<void> doktorGirisYap() async {
    String girilenEmail = tfEmail.text.trim();
    String girilenSifre = tfsifre.text.trim();

    if (girilenEmail.isEmpty || girilenSifre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lütfen tüm alanları doldurun.")),
      );
      return;
    }

    // 1. ADIM: DOMAIN KONTROLÜ
    if (!girilenEmail.endsWith("@novadental.com")) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Sadece kurumsal (@novadental.com) mail ile giriş yapılabilir!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // 2. ADIM: FIREBASE AUTH GİRİŞİ
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: girilenEmail,
        password: girilenSifre,
      );

      // 3. ADIM: DOKTOR VERİSİNİ FIRESTORE'DAN ÇEKME
      DocumentSnapshot docSnapshot = await FirebaseFirestore.instance
          .collection('Doktorlar')
          .doc(userCredential.user!.uid)
          .get();

      if (docSnapshot.exists) {
        Map<String, dynamic> doktorData = docSnapshot.data() as Map<String, dynamic>;

        Doktor girisYapanDoktor = Doktor(
          id: userCredential.user!.uid,
          ad: doktorData['ad'] ?? "",
          tcKimlik: doktorData['tcKimlik'] ?? "",
          email: doktorData['email'] ?? "",
          uzmanlik: doktorData['uzmanlik'] ?? "Genel Diş Hekimi",
          fotoUrl: doktorData['fotoUrl'] ?? "",
        );

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => Doktorbottomnavigation(doktor: girisYapanDoktor),
            ),
          );
        }
      } else {
        await FirebaseAuth.instance.signOut();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Doktor kaydı bulunamadı!")),
        );
      }

    } on FirebaseAuthException catch (e) {
      String errorMessage = "Giriş başarısız.";
      if (e.code == 'user-not-found') {
        errorMessage = "Bu mail adresiyle kayıtlı bir doktor bulunamadı.";
      } else if (e.code == 'wrong-password') {
        errorMessage = "Şifre hatalı.";
      } else if (e.code == 'invalid-email') {
        errorMessage = "Geçersiz mail formatı.";
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // --- DOKTOR ŞİFRE SIFIRLAMA PENCERESİ ---
  void _sifreSifirlamaPenceresiAc() {
    TextEditingController _resetEmailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Şifre Sıfırlama"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Lütfen kurumsal e-posta adresinizi giriniz."),
            SizedBox(height: 10),
            TextField(
              controller: _resetEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: "isim@novadental.com",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("İptal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Renkler.kKoyuMavi),
            onPressed: () async {
              String girilenEmail = _resetEmailController.text.trim();

              if (girilenEmail.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Lütfen e-posta adresinizi girin.")),
                );
                return;
              }

              if (!girilenEmail.endsWith('@novadental.com')) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text("Hata: Sadece @novadental.com uzantılı doktor hesapları işlem yapabilir."),
                      backgroundColor: Colors.red
                  ),
                );
                return;
              }

              try {
                await FirebaseAuth.instance.sendPasswordResetEmail(email: girilenEmail);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Sıfırlama bağlantısı kurumsal adresinize gönderildi!"), backgroundColor: Renkler.kYesilRenk),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Hata: Kullanıcı bulunamadı veya bir sorun oluştu."), backgroundColor: Colors.red),
                );
              }
            },
            child: Text("Gönder", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var ekranBilgisi = MediaQuery.of(context);
    final double ekranYuksekligi = ekranBilgisi.size.height;
    final double ekranGenisligi = ekranBilgisi.size.width;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      // 1. ÖNEMLİ: Klavye açılınca ekranı sıkıştırma diyoruz
      resizeToAvoidBottomInset: false,

      // 2. ÖNEMLİ: Stack kullanıyoruz (Arkaplan sabit, içerik kayar)
      body: Stack(
        children: [
          // KATMAN 1: Arkaplan Resmi
          Container(
            height: ekranYuksekligi,
            width: ekranGenisligi,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("girisEkraniResimler/arkaplan.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // KATMAN 2: İçerik
          Positioned.fill(
            child: SingleChildScrollView(
              // Klavye açılınca alttan boşluk bırak (Padding)
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                // İçeriği dikeyde ortalamak için ekran yüksekliği kadar yer veriyoruz
                height: ekranYuksekligi,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // --- DOKTOR RESİMLERİ ---
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Image.asset("girisEkraniResimler/doktorkadin.png"),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Image.asset("girisEkraniResimler/doktorerkek.png"),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.only(top: 5.0, bottom: 40.0),
                        child: Text(
                          "Hekim Girişi",
                          style: TextStyle(
                            color: Colors.indigo[700],
                            fontSize: 24.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      // --- MAİL GİRİŞ ALANI ---
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: ekranYuksekligi / 25,
                          vertical: ekranYuksekligi / 80,
                        ),
                        child: Material(
                          elevation: 10.0,
                          shadowColor: Colors.blueGrey.withOpacity(0.3), // withOpacity kullandım
                          borderRadius: BorderRadius.circular(10.0),
                          color: Colors.white,
                          child: TextField(
                            controller: tfEmail,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: "Kurumsal E-posta",
                              helperText: "*Sadece @novadental.com",
                              helperStyle: TextStyle(color: Colors.indigo),
                              prefixIcon: Icon(Icons.email_outlined, color: Colors.indigo),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            ),
                          ),
                        ),
                      ),

                      // --- ŞİFRE GİRİŞ ALANI ---
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: ekranYuksekligi / 25,
                          vertical: ekranYuksekligi / 80,
                        ),
                        child: Material(
                          elevation: 10.0,
                          shadowColor: Colors.blueGrey.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(10.0),
                          color: Colors.white,
                          child: TextField(
                            controller: tfsifre,
                            obscureText: true,
                            decoration: InputDecoration(
                              hintText: "Şifre",
                              prefixIcon: Icon(Icons.lock_outline, color: Colors.indigo),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            ),
                          ),
                        ),
                      ),

                      TextButton(
                        onPressed: _sifreSifirlamaPenceresiAc,
                        child: Text(
                          "Şifremi Unuttum",
                          style: TextStyle(
                            color: Colors.black45,
                            fontWeight: FontWeight.bold,
                            fontSize: ekranGenisligi / 30,
                          ),
                        ),
                      ),

                      // --- GİRİŞ BUTONU ---
                      Padding(
                        padding: EdgeInsets.all(ekranYuksekligi / 30),
                        child: SizedBox(
                          width: ekranGenisligi / 1.2,
                          height: ekranYuksekligi / 12,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : doktorGirisYap,
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                            child: isLoading
                                ? CircularProgressIndicator(color: Colors.white)
                                : Text(
                              "Giriş Yap",
                              style: TextStyle(fontSize: ekranGenisligi / 25, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 65)
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}