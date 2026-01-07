import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dis_polikinlik_randevu_sistemi/girisEkranlari/anaGirisEkrani.dart';
import 'package:dis_polikinlik_randevu_sistemi/randevuSistemi/RandevuVeriModelleri.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../adminPanel/AdminAnaSayfa.dart';
import '../styleClasslar.dart';

class Ayarlar extends StatefulWidget {
  Ayarlar({Key? key , required this.kullanici}) : super(key: key);

  Kullanici kullanici;

  @override
  _AyarlarState createState() => _AyarlarState();
}

class _AyarlarState extends State<Ayarlar> {
  bool _randevuHatirlaticilari = true;
  bool _promosyonlarVeDuyurular = true;

  // --- GÜVENLİ ADMİN DOĞRULAMA PENCERESİ ---
  void _adminGirisPenceresiAc() {
    TextEditingController _adminEmailController = TextEditingController();
    TextEditingController _adminPassController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        bool _localLoading = false;

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              // 1. DÜZELTME: Bu satırı ekleyerek dialogun kaydırılabilir olmasını sağlıyoruz
              scrollable: true,

              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              title: Row(
                children: [
                  Icon(Icons.verified_user, color: Renkler.kKoyuMavi),
                  SizedBox(width: 10),
                  Text("Yönetici Girişi"),
                ],
              ),
              // 2. DÜZELTME: İçeriği garanti olsun diye SingleChildScrollView ile sarıyoruz
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                        "Devam etmek için yetkili yönetici hesabıyla giriş yapmalısınız.",
                        style: TextStyle(fontSize: 13, color: Colors.grey[700])
                    ),
                    SizedBox(height: 15),
                    TextField(
                      controller: _adminEmailController,
                      keyboardType: TextInputType.emailAddress, // Klavye tipi eklendi
                      decoration: InputDecoration(
                        labelText: "Yönetici E-posta",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: _adminPassController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: "Yönetici Şifre",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                    if (_localLoading) ...[
                      SizedBox(height: 15),
                      CircularProgressIndicator(),
                    ]
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Vazgeç", style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Renkler.kKoyuMavi),
                  onPressed: _localLoading ? null : () async {
                    // ... (Buradaki kodlar aynı kalacak, değiştirmene gerek yok)
                    setStateDialog(() => _localLoading = true);

                    String email = _adminEmailController.text.trim();
                    String password = _adminPassController.text.trim();

                    if(email.isEmpty || password.isEmpty) {
                      setStateDialog(() => _localLoading = false);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lütfen bilgileri giriniz.")));
                      return;
                    }

                    try {
                      var adminQuery = await FirebaseFirestore.instance
                          .collection('Yoneticiler')
                          .where('email', isEqualTo: email)
                          .get();

                      if (adminQuery.docs.isEmpty) {
                        setStateDialog(() => _localLoading = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Bu hesap yönetici yetkisine sahip değil!"), backgroundColor: Colors.red)
                        );
                        return;
                      }

                      FirebaseApp tempApp = await Firebase.initializeApp(
                        name: 'AdminAuthCheck',
                        options: Firebase.app().options,
                      );

                      try {
                        await FirebaseAuth.instanceFor(app: tempApp).signInWithEmailAndPassword(
                            email: email,
                            password: password
                        );

                        await tempApp.delete();
                        Navigator.pop(context);

                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AdminAnaSayfa()),
                        );

                      } on FirebaseAuthException catch (e) {
                        await tempApp.delete();
                        setStateDialog(() => _localLoading = false);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Şifre hatalı!"), backgroundColor: Colors.red));
                      }

                    } catch (e) {
                      setStateDialog(() => _localLoading = false);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e")));
                    }
                  },
                  child: Text("Doğrula ve Gir", style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Renkler.kAcikGri,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildKullaniciKarti(widget.kullanici.adi, widget.kullanici.eposta),
              SizedBox(height: 20),

              // --- SADECE SILA HANIM GÖREBİLİR ---
              if (widget.kullanici.eposta == "sila@novadental.com") ...[
                _buildAyarGrubu(
                  baslik: "Yönetim",
                  children: [
                    _buildAyarListTile(
                      icon: Icons.shield, // Admin ikonu
                      text: "Yönetici Paneli Girişi",
                      renk: Renkler.kKoyuMavi,
                      onTap: () {
                        // Tıklayınca direkt açılmaz, şifre sorar
                        _adminGirisPenceresiAc();
                      },
                    ),
                  ],
                ),
                SizedBox(height: 20),
              ],
              // ------------------------------------

              _buildAyarGrubu(
                baslik: "Hesap Bilgileri",
                children: [
                  _buildAyarListTile(
                    icon: Icons.person_outline,
                    text: "Profil Bilgilerini Düzenle",
                    onTap: () { print("Profil Düzenle"); },
                  ),
                  _buildAyarListTile(
                    icon: Icons.lock_outline,
                    text: "Şifremi Değiştir",
                    onTap: () { print("Şifre Değiştir"); },
                  ),
                ],
              ),
              SizedBox(height: 20),

              _buildAyarGrubu(
                baslik: "Bildirimler",
                children: [
                  _buildAyarSwitchTile(
                    icon: Icons.notifications_none_outlined,
                    text: "Randevu Hatırlatıcıları",
                    value: _randevuHatirlaticilari,
                    onChanged: (val) => setState(() => _randevuHatirlaticilari = val),
                  ),
                  _buildAyarSwitchTile(
                    icon: Icons.campaign_outlined,
                    text: "Promosyonlar ve Duyurular",
                    value: _promosyonlarVeDuyurular,
                    onChanged: (val) => setState(() => _promosyonlarVeDuyurular = val),
                  ),
                ],
              ),
              SizedBox(height: 20),

              _buildAyarGrubu(
                baslik: "Yardım ve Destek",
                children: [
                  _buildAyarListTile(icon: Icons.help_outline, text: "Sıkça Sorulan Sorular", onTap: () {}),
                  _buildAyarListTile(icon: Icons.description_outlined, text: "Gizlilik Politikası", onTap: () {}),
                  _buildAyarListTile(icon: Icons.info_outline, text: "Hakkımızda", onTap: () {}),
                ],
              ),
              SizedBox(height: 20),

              _buildCikisButtonu(),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // --- Yardımcı Widgetlar (Aynı) ---
  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Renkler.kAcikGri,
      elevation: 0,
      centerTitle: true,
      title: Text("Ayarlar", style: TextStyle(color: Renkler.kAntrasit, fontWeight: FontWeight.bold)),
      automaticallyImplyLeading: false,
    );
  }

  Widget _buildKullaniciKarti(String ad, String email) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(color: Renkler.kAcikMavi.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          CircleAvatar(radius: 30, backgroundColor: Colors.white, child: Icon(Icons.person_outline, size: 30, color: Renkler.kKoyuMavi)),
          SizedBox(width: 16),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("Merhaba, $ad", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Renkler.kAntrasit)),
            SizedBox(height: 4),
            Text(email, style: TextStyle(fontSize: 14, color: Renkler.kPasifMetin)),
          ]),
        ],
      ),
    );
  }

  Widget _buildAyarGrubu({required String baslik, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 8.0, bottom: 8.0, left: 4.0), child: Text(baslik, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Renkler.kAntrasit))),
        ...List.generate(children.length, (index) => Column(children: [if (index > 0) Divider(height: 1, color: Renkler.kAcikGri), children[index]])),
      ]),
    );
  }

  Widget _buildAyarListTile({required IconData icon, required String text, required VoidCallback onTap, Color? renk}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: renk ?? Renkler.kKoyuMavi),
      title: Text(text, style: TextStyle(fontSize: 15, color: renk ?? Renkler.kAntrasit.withOpacity(0.9), fontWeight: FontWeight.w500)),
      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Renkler.kPasifMetin),
      onTap: onTap,
    );
  }

  Widget _buildAyarSwitchTile({required IconData icon, required String text, required bool value, required ValueChanged<bool> onChanged}) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icon, color: Renkler.kKoyuMavi),
      title: Text(text, style: TextStyle(fontSize: 15, color: Renkler.kAntrasit.withOpacity(0.9), fontWeight: FontWeight.w500)),
      value: value,
      onChanged: onChanged,
      activeColor: Renkler.kYesilRenk,
    );
  }

  Widget _buildCikisButtonu() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4))]),
      child: TextButton(
        style: TextButton.styleFrom(backgroundColor: Renkler.kKoyuMavi.withOpacity(0.1), padding: EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        onPressed: () {
          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => Anagirisekrani()), (route) => false);
        },
        child: Text("Oturumu Kapat", style: TextStyle(fontSize: 16, color: Renkler.kKoyuMavi, fontWeight: FontWeight.bold)),
      ),
    );
  }
}