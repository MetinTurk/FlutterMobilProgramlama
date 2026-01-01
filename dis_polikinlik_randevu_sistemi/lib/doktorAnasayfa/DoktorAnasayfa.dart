import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../Doktor.dart'; // Proje yapına göre import yolunu kontrol et
import '../styleClasslar.dart';
import '../randevuSistemi/RandevuVeriModelleri.dart';
import 'package:intl/intl.dart';

class Doktoranasayfa extends StatelessWidget {
  final Doktor doktor;
  Doktoranasayfa({Key? key , required this.doktor}) : super(key: key);

  final DateFormat _tarihFormatlayici = DateFormat('d MMMM y', 'tr_TR');

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: false, // Geri tuşuyla sayfanın kapanmasını engeller
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;

          // Kullanıcıya çıkış onay diyaloğu gösterelim
          final bool cikisOnay = await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("Uygulamadan Çıkılsın mı?"),
              content: const Text("Çıkmak istediğinize emin misiniz?"),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Hayır")),
                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Evet")),
              ],
            ),
          ) ?? false;

          if (cikisOnay) {
            // Eğer kullanıcı 'Evet' derse uygulamayı kapatmak için sistem seviyesinde geri gitmeye izin ver
            // Navigator.of(context).pop(); yerine sistem çıkışı için:
            SystemChannels.platform.invokeMethod('SystemNavigator.pop');
          }
        },
        child: Scaffold(
      backgroundColor: Renkler.kAcikGri,
      body: StreamBuilder<QuerySnapshot>(
        // --- DÜZELTME: SORGUDAN ORDERBY KALDIRILDI ---
        // Sadece 'where' kullanarak veriyi çekiyoruz, sıralamayı aşağıda yapacağız.
        // Bu sayede "Index Oluşturma" hatasından kurtuluyoruz.
        stream: FirebaseFirestore.instance
            .collection('randevular')
            .where('doktor_id', isEqualTo: doktor.id)
            .snapshots(),
        builder: (context, snapshot) {
          final now = DateTime.now();
          // 1. Veri Yükleniyor mu?
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          // 2. Hata var mı?
          if (snapshot.hasError) {
            return Center(child: Text("Bir hata oluştu: ${snapshot.error}"));
          }

          // 3. Verileri Listeye Çevir
          List<Randevu> tumRandevular = snapshot.data?.docs.map((doc) {
            return Randevu.fromMap(doc.data() as Map<String, dynamic>, doc.id);
          }).toList() ?? [];

          // --- DÜZELTME: KOD İÇİNDE SIRALAMA (SORT) ---
          // Veritabanı yerine burada sıralıyoruz
          tumRandevular.sort((a, b) => a.tarih.compareTo(b.tarih));

          // 4. "Bugünün" Randevularını Filtrele
          final bugununRandevulari = tumRandevular.where((r) {
            return r.tarih.year == now.year &&
                r.tarih.month == now.month &&
                r.tarih.day == now.day &&
                r.durum != 'IptalEdildi';
          }).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildKullaniciKarti(doktor.ad, doktor.email),
                SizedBox(height: 20),
                _buildOzetKarti(bugununRandevulari.length),
                SizedBox(height: 20),
                Text(
                  "Bugünkü Randevular",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Renkler.kAntrasit,
                  ),
                ),
                SizedBox(height: 12),
                if (bugununRandevulari.isEmpty)
                  _buildBosListeKarti()
                else
                  _buildRandevuListesi(bugununRandevulari),
              ],
            ),
          );
        },
      ),
        )
    );
  }

  Widget _buildKullaniciKarti(String ad, String email) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Renkler.kAcikMavi.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Icon(Icons.medical_services_outlined, size: 30, color: Renkler.kKoyuMavi),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hoş geldiniz, $ad",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Renkler.kAntrasit,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  email,
                  style: TextStyle(
                    fontSize: 14,
                    color: Renkler.kPasifMetin,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOzetKarti(int randevuSayisi) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Renkler.kKoyuMavi,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _tarihFormatlayici.format(DateTime.now()),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          SizedBox(height: 8),
          Text(
            randevuSayisi == 0
                ? "Bugün için planlanmış randevunuz bulunmuyor."
                : "Bugün toplam $randevuSayisi randevunuz var.",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBosListeKarti() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12)
      ),
      child: Center(
        child: Text("Bugün için randevu yok.",
          style: TextStyle(fontSize: 16, color: Renkler.kPasifMetin),
        ),
      ),
    );
  }

  Widget _buildRandevuListesi(List<Randevu> randevular) {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: randevular.length,
      itemBuilder: (context, index) {
        final randevu = randevular[index];
        RandevuDurum durumEnum = stringToEnum(randevu.durum);

        return Card(
          color: Colors.white,
          elevation: 1,
          shadowColor: Colors.black.withOpacity(0.1),
          margin: EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  randevu.saat,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Renkler.kKoyuMavi
                  ),
                ),
              ],
            ),
            title: Text("Hasta: ${randevu.hastaAdSoyad}",
              style: TextStyle(fontWeight: FontWeight.bold, color: Renkler.kAntrasit),
            ),
            subtitle: Text("Hizmet: ${randevu.hizmetAdi}"),
            trailing: _buildDurumChip(durumEnum),
          ),
        );
      },
    );
  }

  Widget _buildDurumChip(RandevuDurum durum) {
    String text;
    Color chipColor;
    Color textColor;

    switch (durum) {
      case RandevuDurum.Onaylandi:
        text = "ONAYLANDI";
        chipColor = Renkler.kYesilRenk.withOpacity(0.1);
        textColor = Renkler.kYesilRenk;
        break;
      case RandevuDurum.Beklemede:
        text = "BEKLEMEDE";
        chipColor = Renkler.kAcikMavi.withOpacity(0.15);
        textColor = Renkler.kAcikMavi;
        break;
      default:
        text = "DİĞER";
        chipColor = Renkler.kOrtaGri.withOpacity(0.3);
        textColor = Renkler.kPasifMetin;
    }

    return Chip(
      label: Text(text, style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 12)),
      backgroundColor: chipColor,
      padding: EdgeInsets.symmetric(horizontal: 4),
      side: BorderSide.none,
    );
  }
}