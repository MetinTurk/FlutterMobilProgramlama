import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dis_polikinlik_randevu_sistemi/Doktor.dart';
import 'package:dis_polikinlik_randevu_sistemi/doktorAnasayfa/doktorBottomNavigation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Eğer RandevuVeriModelleri'ni artık kullanmıyorsak silebilirsin
// import '../randevuSistemi/RandevuVeriModelleri.dart';

class Doktorgiris extends StatefulWidget {
  const Doktorgiris({super.key});

  @override
  State<Doktorgiris> createState() => _DoktorgirisState();
}

class _DoktorgirisState extends State<Doktorgiris> {
  // Controller isimlerini amaca uygun güncelledim
  var tfEmail = TextEditingController();
  var tfsifre = TextEditingController();

  // Yükleniyor animasyonu için durum değişkeni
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
    // Mail adresi @novadental.com ile bitiyor mu?
    if (!girilenEmail.endsWith("@novadental.com")) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Sadece kurumsal (@novadental.com) mail ile giriş yapılabilir!"),
          backgroundColor: Colors.red,
        ),
      );
      return; // Fonksiyonu burada durduruyoruz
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
      // 'Doktorlar' koleksiyonundan giriş yapan kullanıcının verisini alıyoruz.
      DocumentSnapshot docSnapshot = await FirebaseFirestore.instance
          .collection('Doktorlar')
          .doc(userCredential.user!.uid)
          .get();

      if (docSnapshot.exists) {
        Map<String, dynamic> doktorData = docSnapshot.data() as Map<String, dynamic>;

        // Gelen veriyi Doktor nesnesine çeviriyoruz
        // Firestore'dan gelen veriyi senin Doktor modeline çeviriyoruz
        Doktor girisYapanDoktor = Doktor(
          id: userCredential.user!.uid, // Auth'dan gelen ID
          ad: doktorData['ad'] ?? "", // Firestore'daki 'ad' alanı
          tcKimlik: doktorData['tcKimlik'] ?? "", // Modelde tcKimlik küçük harfle başlıyor
          email: doktorData['email'] ?? "",
          uzmanlik: doktorData['uzmanlik'] ?? "Genel Diş Hekimi", // Eğer boşsa varsayılan
          fotoUrl: doktorData['fotoUrl'] ?? "", // Resim yoksa boş string
        );

        // Başarılı giriş
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => Doktorbottomnavigation(doktor: girisYapanDoktor),
            ),
          );
        }
      } else {
        // Auth başarılı ama Firestore'da kaydı yoksa (Güvenlik önlemi)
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

  @override
  Widget build(BuildContext context) {
    var ekranBilgisi = MediaQuery.of(context);
    final double ekranYuksekligi = ekranBilgisi.size.height;
    final double ekranGenisligi = ekranBilgisi.size.width;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 23),
          child: Container(
            height: ekranYuksekligi, // Arkaplanın tüm ekranı kaplaması için
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("girisEkraniResimler/arkaplan.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 35),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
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
                        shadowColor: Colors.blueGrey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(10.0),
                        color: Colors.white,
                        child: TextField(
                          controller: tfEmail,
                          keyboardType: TextInputType.emailAddress, // Klavye mail için açılır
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
                        shadowColor: Colors.blueGrey.withValues(alpha: 0.3),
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
                      onPressed: () {
                        print("Şifremi unuttuma basıldı");
                        // Buraya şifre sıfırlama ekranı eklenebilir
                      },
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
                          onPressed: isLoading ? null : doktorGirisYap, // Yükleniyorsa buton çalışmaz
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
      ),
    );
  }
}