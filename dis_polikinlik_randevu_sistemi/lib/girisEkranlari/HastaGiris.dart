import 'package:cloud_firestore/cloud_firestore.dart'; // Veriyi çekmek için gerekli
import 'package:dis_polikinlik_randevu_sistemi/girisEkranlari/GoogleProfilTamamla.dart';
import 'package:dis_polikinlik_randevu_sistemi/styleClasslar.dart';
import 'package:firebase_auth/firebase_auth.dart';     // UID almak için gerekli
import 'package:flutter/material.dart';
import '../Hastalar.dart'; // Hastalar model sınıfının olduğu yer
import '../hastaAnasayfa/HastaAnasayfaBottomNavigation.dart';
import '../service/auth_service.dart'; // Servis dosyamızı import ettik
import 'HastaKayitOl.dart';

class Hastagiris extends StatefulWidget {
  const Hastagiris({super.key});

  @override
  State<Hastagiris> createState() => _HastagirisState();
}

class _HastagirisState extends State<Hastagiris> {
  // Controllerlar
  final tfEposta = TextEditingController();
  final tfSifre = TextEditingController();

  // Servis ve Durum Değişkenleri
  final AuthService _authService = AuthService();
  bool _isLoading = false; // Yükleniyor animasyonu için

  // --- GİRİŞ YAPMA FONKSİYONU ---
  Future<void> _girisYap() async {
    // 1. Boş alan kontrolü
    if (tfEposta.text.isEmpty || tfSifre.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen e-posta ve şifrenizi giriniz.")),
      );
      return;
    }

    setState(() {
      _isLoading = true; // Yükleniyor başlat
    });

    try {
      // 2. Servis üzerinden giriş yap (AuthService'deki hata düzeltilince burası çalışacak)
      await _authService.signIn(tfEposta.text.trim(), tfSifre.text.trim());

      // 3. Giriş başarılı ise, Anasayfaya göndermek için kullanıcının detaylarını çekmemiz lazım
      String uid = FirebaseAuth.instance.currentUser!.uid;

      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('hastalar')
          .doc(uid)
          .get();

      if (userDoc.exists) {
        // Firestore'dan gelen veriyi Map olarak alıyoruz
        Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;

        // Bu veriyi senin Hastalar nesnene çeviriyoruz.
        // NOT: Hastalar modeline 'fromMap' eklemediysen burada manuel eşleştirme yapıyorum:
        // Sınıfın adı 'Hasta' olduğu için 'Hastalar' yerine 'Hasta' kullanıyoruz.
        Hasta girisYapanHasta = Hasta(
          id: userData['id'] ?? "",
          ad: userData['ad'] ?? "",
          soyad: userData['soyad'] ?? "",
          email: userData['email'] ?? "",
          adres: userData['adres'] ?? "Adres Yok",
          // Modelde String tanımladığın için direkt String veriyoruz, bool değil.
          cinsiyet: userData['cinsiyet'] ?? "Belirtilmedi",
          dogumTarihi: userData['dogumTarihi'] ?? "",
        );

        // 4. Sayfa Yönlendirmesi
        if (mounted) {
          Navigator.pushReplacement( // Geri tuşuna basınca giriş ekranına dönmesin diye pushReplacement
            context,
            MaterialPageRoute(
              builder: (context) => Hastaanasayfabottomnavigation(hasta: girisYapanHasta),
            ),
          );
        }
      }

    } catch (e) {
      // Hata durumunda kullanıcıya bilgi ver
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      // İşlem bitince yükleniyor animasyonunu durdur
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _sifreSifirlamaPenceresiAc() {
    TextEditingController _resetEmailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Şifre Sıfırlama"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Lütfen kayıtlı e-posta adresinizi girin. Size bir sıfırlama bağlantısı göndereceğiz."),
            SizedBox(height: 10),
            TextField(
              controller: _resetEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: "E-posta adresiniz",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // İptal
            child: Text("İptal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Renkler.kKoyuMavi),
            onPressed: () async {
              if (_resetEmailController.text.isNotEmpty) {
                try {
                  // Servisi çağır (AuthService örneğin varsa onu kullan, yoksa direkt instance)
                  await FirebaseAuth.instance.sendPasswordResetEmail(email: _resetEmailController.text.trim());

                  Navigator.pop(context); // Pencereyi kapat

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Sıfırlama bağlantısı e-posta adresinize gönderildi!"), backgroundColor: Renkler.kYesilRenk),
                  );
                } catch (e) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Hata: Bu e-posta ile kayıtlı kullanıcı bulunamadı."), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: Text("Gönder", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  // --- GOOGLE İLE GİRİŞ FONKSİYONU ---
  Future<void> _googleIleGirisYap() async {
    setState(() => _isLoading = true);

    try {
      final userCredential = await _authService.signInWithGoogle();
      if (userCredential == null) return;

      String uid = userCredential.user!.uid;

      // Firestore'da bu hasta var mı kontrol et
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('hastalar').doc(uid).get();

      if (doc.exists) {
        // VARSA: Direkt Anasayfaya
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        Hasta hasta = Hasta(
          id: uid,
          ad: data['ad'],
          soyad: data['soyad'],
          email: data['email'],
          adres: data['adres'] ?? "",
          cinsiyet: data['cinsiyet'],
          dogumTarihi: data['dogumTarihi'],
        );

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Hastaanasayfabottomnavigation(hasta: hasta)),
          );
        }
      } else {
        // YOKSA: Bilgi Tamamlama Ekranına
        if (mounted) {
          Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => GoogleProfilTamamla(
                ad: userCredential.user!.displayName ?? "",
                email: userCredential.user!.email ?? "",
                uid: uid,
              ))
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    var ekranBilgisi = MediaQuery.of(context);
    final double ekranYuksekligi = ekranBilgisi.size.height;
    final double ekranGenisligi = ekranBilgisi.size.width;

    return Scaffold(
      backgroundColor: Colors.white,

      // 1. KRİTİK AYAR: Bunu false yapınca klavye ekranı sıkıştırmaz, böylece odak kaybı ve titreme olmaz.
      resizeToAvoidBottomInset: false,

      body: Stack(
        children: [
          // 2. KATMAN: ARKAPLAN RESMİ (Sabit durur, klavyeden etkilenmez)
          Container(
            height: ekranYuksekligi,
            width: ekranGenisligi,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("girisEkraniResimler/arkaplan2.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 3. KATMAN: İÇERİK (Klavye açılınca scroll edilebilir olur)
          Positioned.fill(
            child: SingleChildScrollView(
              // Klavye açıldığında altta kalan alan kadar boşluk (padding) ekle
              padding: EdgeInsets.only(bottom: MediaQuery
                  .of(context)
                  .viewInsets
                  .bottom),

              child: Container(
                // İçeriği ortalamak için ekran yüksekliği kadar alan veriyoruz
                height: ekranYuksekligi,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // --- LOGO VE YAZILAR ---
                      SizedBox(
                          width: ekranGenisligi * 0.6,
                          height: ekranYuksekligi * 0.3,
                          child: Image.asset(
                              "girisEkraniResimler/novadental.png")
                      ),

                      Padding(
                        padding: const EdgeInsets.only(top: 5.0, bottom: 40.0),
                        child: const Text(
                          "Gülümsemenize Değer Katıyoruz",
                          style: TextStyle(
                              color: Color(0xFF00695C),
                              fontWeight: FontWeight.bold
                          ),
                        ),
                      ),

                      // --- E-POSTA ALANI ---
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
                            controller: tfEposta,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              hintText: "E-posta Adresiniz",
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 15),
                              prefixIcon: Icon(Icons.email, color: Colors.grey),
                            ),
                          ),
                        ),
                      ),

                      // --- ŞİFRE ALANI ---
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
                            controller: tfSifre,
                            obscureText: true,
                            decoration: const InputDecoration(
                              hintText: "Şifreniz",
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 15),
                              prefixIcon: Icon(Icons.lock, color: Colors.grey),
                            ),
                          ),
                        ),
                      ),

                      // --- GİRİŞ BUTONU ---
                      Padding(
                        padding: EdgeInsets.all(ekranYuksekligi / 30),
                        child: SizedBox(
                          width: ekranGenisligi / 1.2,
                          height: ekranYuksekligi / 14,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _girisYap,
                            style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF005A9C),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30)
                                )
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                color: Colors.white)
                                : Text(
                              "Giriş Yap",
                              style: TextStyle(
                                  fontSize: ekranGenisligi / 25,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold
                              ),
                            ),
                          ),
                        ),
                      ),

                      // --- GOOGLE İLE GİRİŞ ---
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 25.0, vertical: 10.0),
                        child: OutlinedButton.icon(
                          onPressed: _isLoading ? null : _googleIleGirisYap,
                          icon: Image.asset(
                              "girisEkraniResimler/google_logo.png",
                              height: 24),
                          label: const Text("Google ile Devam Et",
                              style: TextStyle(color: Colors.black87)),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                            side: const BorderSide(color: Color(0xFFD1DDE5)),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30)),
                          ),
                        ),
                      ),

                      // --- LİNKLER (Şifremi Unuttum & Kayıt Ol) ---
                      TextButton(
                        onPressed: _sifreSifirlamaPenceresiAc,
                        child: Text(
                          "Şifremi Unuttum",
                          style: TextStyle(
                            color: const Color(0xFF9AA8B6),
                            fontWeight: FontWeight.bold,
                            fontSize: ekranGenisligi / 30,
                          ),
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const Hastakayitol(),
                              ));
                        },
                        child: Text(
                          "Hesabın yok mu? Kayıt ol",
                          style: TextStyle(
                            color: const Color(0xFF005A9C),
                            fontWeight: FontWeight.bold,
                            fontSize: ekranGenisligi / 30,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15)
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