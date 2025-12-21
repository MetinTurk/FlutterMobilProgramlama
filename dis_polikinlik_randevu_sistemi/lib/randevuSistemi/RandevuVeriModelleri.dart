import 'package:dis_polikinlik_randevu_sistemi/Hastalar.dart';
import 'package:flutter/material.dart';

import '../Doktor.dart';

class Hizmet {
  final String ad;
  final String aciklama;
  final IconData icon;

  Hizmet({required this.ad, required this.aciklama, required this.icon});
}

final List<Hizmet> sabitHizmetler = [
  Hizmet(ad: "Diş Taşı Temizliği", aciklama: "Sağlıklı diş etleri için...", icon: Icons.cleaning_services_outlined),
  Hizmet(ad: "Dolgu (Kompozit)", aciklama: "Çürük tedavisi", icon: Icons.healing_outlined),
  Hizmet(ad: "Kanal Tedavisi", aciklama: "Ağrısız tedavi", icon: Icons.construction_outlined),
  Hizmet(ad: "İmplant Danışmanlığı", aciklama: "Eksik dişleriniz için", icon: Icons.settings_applications_outlined),
  Hizmet(ad: "Diş Beyazlatma", aciklama: "Parlak gülüşler", icon: Icons.lightbulb_outline),
  Hizmet(ad: "Çocuk Diş Hekimliği", aciklama: "Minik gülüşler", icon: Icons.child_care_outlined),
];

final List<Doktor> sabitDoktorlar = [
  Doktor(
    ad: "Dt. Ayşe Yılmaz",
    uzmanlik: "Ortodonti Uzmanı",
    fotoUrl: "https://placehold.co/100x100/4AB7D8/FFFFFF?text=Dr.+A",
    TcKimlik: "11122233345",
    sifre: "123456",
    Eposta: "ayse123@gmail.com"
  ),
  Doktor(
    ad: "Dt. Metin Türk",
    uzmanlik: "Kanal Tedavisi ve Dolgu Uzmanı",
    fotoUrl: "https://placehold.co/100x100/005A9C/FFFFFF?text=Dr.+M",
    TcKimlik: "11223344556",
    sifre: "123456",
    Eposta: "metin345@gmail.com"
  ),
  Doktor(
      ad: "Dt. Sıla Aydin",
      uzmanlik: "Pedodonti",
      fotoUrl: "https://placehold.co/100x100/005A9C/FFFFFF?text=Dr.+M",
      TcKimlik: "1234567890",
      sifre: "123456",
      Eposta: "sila88@gmail.com"
  ),
];


enum RandevuDurum { Onaylandi, Beklemede, IptalEdildi, Gecmis }


class Randevu {
  final Hizmet hizmet;
  final Doktor doktor;
  final DateTime tarih;
  final String saat;
  RandevuDurum durum;
  String? not;

  Randevu({
    required this.hizmet,
    required this.doktor,
    required this.tarih,
    required this.saat,
    this.durum = RandevuDurum.Beklemede,
    required this.not
  });
}


List<Randevu> mockRandevular = [
  Randevu(
    hizmet: sabitHizmetler[1],
    doktor: sabitDoktorlar[1],
    tarih: DateTime.now(),
    saat: "14:30",
    durum: RandevuDurum.Onaylandi,
    not: null
  ),
  Randevu(
    hizmet: sabitHizmetler[1],
    doktor: sabitDoktorlar[1],
    tarih: DateTime.now().add(Duration(days: 3)),
    saat: "14:30",
    durum: RandevuDurum.Onaylandi,
      not: null
  ),
  Randevu(
    hizmet: sabitHizmetler[0],
    doktor: sabitDoktorlar[0],
    tarih: DateTime.now().add(Duration(days: 10)),
    saat: "10:00",
    durum: RandevuDurum.Beklemede,
      not: null
  ),
  Randevu(
    hizmet: sabitHizmetler[2],
    doktor: sabitDoktorlar[1],
    tarih: DateTime.now().subtract(Duration(days: 7)),
    saat: "11:00",
    durum: RandevuDurum.Gecmis,
      not: null
  ),
];

class Kullanici{
  String adi;
  String eposta;

  Kullanici(this.adi, this.eposta);

}

List<Hastalar> hastaListesi = HastaListesi.hastaListesi;
