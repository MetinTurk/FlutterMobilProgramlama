import 'package:cloud_firestore/cloud_firestore.dart'; // Firebase eklendi
import 'package:dis_polikinlik_randevu_sistemi/hastaAnasayfa/HastaAnasayfaBottomNavigation.dart';
import 'package:firebase_auth/firebase_auth.dart';     // Auth eklendi
import 'package:flutter/material.dart';
import '../Hastalar.dart';
import '../styleClasslar.dart';
import 'RandevuSayfasi.dart';
import 'RandevuVeriModelleri.dart'; // Yeni model dosyası
import '../Doktor.dart';

class RandevuOnay extends StatelessWidget {
  // ... (Değişkenlerin ve Constructor aynen kalıyor) ...
  final Hizmet secilenHizmet;
  final Doktor secilenDoktor;
  final DateTime secilenGun;
  final String secilenSaat;
  final Hasta hasta;

  const RandevuOnay({
    Key? key,
    required this.secilenHizmet,
    required this.secilenDoktor,
    required this.secilenGun,
    required this.secilenSaat,
    required this.hasta
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Spacer(),
              Icon(Icons.check_circle_rounded, color: Renkler.kYesilRenk, size: 100),
              SizedBox(height: 24),
              Text(
                "Randevunuz Başarıyla Oluşturuldu!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Renkler.kAntrasit,
                ),
              ),
              SizedBox(height: 12),
              Text(
                "Gülüşünüze giden yolculuk başladı!",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Renkler.kPasifMetin),
              ),
              SizedBox(height: 40),
              _buildDetayKarti(),
              Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Renkler.kKoyuMavi,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  try {
                    // ... (Çakışma kontrolü ve Firebase kayıt kodların aynen kalıyor) ...
                    var cakismaKontrol = await FirebaseFirestore.instance
                        .collection('randevular')
                        .where('doktor_id', isEqualTo: secilenDoktor.id)
                        .where('tarih', isEqualTo: Timestamp.fromDate(secilenGun))
                        .where('saat', isEqualTo: secilenSaat)
                        .where('durum', isNotEqualTo: 'IptalEdildi')
                        .get();

                    if (cakismaKontrol.docs.isNotEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Üzgünüz, bu randevu az önce başkası tarafından alındı!"), backgroundColor: Colors.orange),
                      );
                      return;
                    }

                    String uid = FirebaseAuth.instance.currentUser?.uid ?? "misafir_id";
                    await FirebaseFirestore.instance.collection('randevular').add({
                      'hizmet_adi': secilenHizmet.ad,
                      'doktor_adi': secilenDoktor.ad,
                      'doktor_id': secilenDoktor.id,
                      'hasta_id': uid,
                      'hasta_ad_soyad': hasta.ad,
                      'tarih': Timestamp.fromDate(secilenGun),
                      'saat': secilenSaat,
                      'durum': 'Beklemede',
                      'not': null,
                      'olusturulma_tarihi': FieldValue.serverTimestamp(),
                    });

                    // --- ÖNEMLİ DEĞİŞİKLİK BURADA ---
                    // Artık BottomNavigation sayfasına yönlendiriyoruz ve 1. indeksi açıyoruz.
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => Hastaanasayfabottomnavigation(
                          hasta: hasta,
                          baslangicIndeksi: 1, // 1 = Randevularım Sekmesi
                        ),
                      ),
                          (route) => false, // Geçmişteki tüm sayfaları siler (Back stack temizlenir)
                    );

                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: $e")));
                  }
                },
                child: Text(
                  "Randevularımı Görüntüle",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetayKarti() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Renkler.kAcikGri,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetaySatiri("Hizmet:", secilenHizmet.ad),
          Divider(color: Renkler.kOrtaGri.withOpacity(0.5)),
          _buildDetaySatiri("Doktor:", secilenDoktor.ad),
          Divider(color: Renkler.kOrtaGri.withOpacity(0.5)),
          _buildDetaySatiri("Tarih:", "${secilenGun.day}/${secilenGun.month}/${secilenGun.year}"),
          Divider(color: Renkler.kOrtaGri.withOpacity(0.5)),
          _buildDetaySatiri("Saat:", secilenSaat),
        ],
      ),
    );
  }

  Widget _buildDetaySatiri(String baslik, String deger) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            baslik,
            style: TextStyle(fontSize: 15, color: Renkler.kPasifMetin, fontWeight: FontWeight.w500),
          ),
          Text(
            deger,
            style: TextStyle(fontSize: 16, color: Renkler.kAntrasit, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}