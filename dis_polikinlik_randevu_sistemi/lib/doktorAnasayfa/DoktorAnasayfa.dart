import 'package:dis_polikinlik_randevu_sistemi/Doktor.dart';
import 'package:flutter/material.dart';
import '../styleClasslar.dart';
import '../randevuSistemi/RandevuVeriModelleri.dart';
import 'package:intl/intl.dart';

class Doktoranasayfa extends StatelessWidget {
  late Doktor doktor;
  Doktoranasayfa({Key? key , required this.doktor}) : super(key: key);

  final DateFormat _tarihFormatlayici = DateFormat('d MMMM y', 'tr_TR');

  @override
  Widget build(BuildContext context) {
    final bugununRandevulari = mockRandevular.where((r) {
      final simdi = DateTime.now();
      return r.tarih.year == simdi.year &&
          r.tarih.month == simdi.month &&
          r.tarih.day == simdi.day &&
          r.durum != RandevuDurum.IptalEdildi;
    }).toList();

    return Scaffold(
      backgroundColor: Renkler.kAcikGri,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16.0,top: 16.0,left: 16.0,right: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildKullaniciKarti(doktor.ad,doktor.Eposta),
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
      ),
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
          Column(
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
            title: Text("Hasta Adı: Metin",
              style: TextStyle(fontWeight: FontWeight.bold, color: Renkler.kAntrasit),
            ),
            subtitle: Text("Hizmet: ${randevu.hizmet.ad}"),
            trailing: _buildDurumChip(randevu.durum),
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