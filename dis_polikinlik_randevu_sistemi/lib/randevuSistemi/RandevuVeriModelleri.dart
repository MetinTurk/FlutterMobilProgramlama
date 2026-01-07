import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../Doktor.dart';

// Hizmet Sınıfı (Aynı kalıyor)
class Hizmet {
  final String ad;
  final String aciklama;
  final IconData icon;

  Hizmet({required this.ad, required this.aciklama, required this.icon});
}

// Sabit Hizmetler Listesi (UI için gerekli, veritabanına yazarken sadece adını alacağız)
final List<Hizmet> sabitHizmetler = [
  Hizmet(ad: "Diş Taşı Temizliği", aciklama: "Sağlıklı diş etleri için...", icon: Icons.cleaning_services_outlined),
  Hizmet(ad: "Dolgu (Kompozit)", aciklama: "Çürük tedavisi", icon: Icons.healing_outlined),
  Hizmet(ad: "Kanal Tedavisi", aciklama: "Ağrısız tedavi", icon: Icons.construction_outlined),
  Hizmet(ad: "İmplant Danışmanlığı", aciklama: "Eksik dişleriniz için", icon: Icons.settings_applications_outlined),
  Hizmet(ad: "Diş Beyazlatma", aciklama: "Parlak gülüşler", icon: Icons.lightbulb_outline),
  Hizmet(ad: "Çocuk Diş Hekimliği", aciklama: "Minik gülüşler", icon: Icons.child_care_outlined),
];

// Randevu Durum Enum'ı (String olarak kaydedeceğiz)
enum RandevuDurum { Onaylandi, Beklemede, IptalEdildi, Gecmis }

// Dinamik Randevu Sınıfı
class Randevu {
  String? id; // Firebase Belge ID'si
  final String hizmetAdi; // Nesne yerine adını tutuyoruz
  final String doktorAdi;
  final String doktorId;
  final String hastaId;
  final String hastaAdSoyad;
  final DateTime tarih;
  final String saat;
  String durum; // Enum yerine String tutup çevireceğiz
  String? not;

  Randevu({
    this.id,
    required this.hizmetAdi,
    required this.doktorAdi,
    required this.doktorId,
    required this.hastaId,
    required this.hastaAdSoyad,
    required this.tarih,
    required this.saat,
    required this.durum,
    this.not,
  });

  // Firebase'den veri okurken kullanılacak (Map -> Object)
  factory Randevu.fromMap(Map<String, dynamic> map, String docId) {
    return Randevu(
      id: docId,
      hizmetAdi: map['hizmet_adi'] ?? '',
      doktorAdi: map['doktor_adi'] ?? '',
      doktorId: map['doktor_id'] ?? '',
      hastaId: map['hasta_id'] ?? '',
      hastaAdSoyad: map['hasta_ad_soyad'] ?? '',
      tarih: (map['tarih'] as Timestamp).toDate(),
      saat: map['saat'] ?? '',
      durum: map['durum'] ?? 'Beklemede',
      not: map['not'],
    );
  }

  // Firebase'e veri yazarken kullanılacak (Object -> Map)
  Map<String, dynamic> toMap() {
    return {
      'hizmet_adi': hizmetAdi,
      'doktor_adi': doktorAdi,
      'doktor_id': doktorId,
      'hasta_id': hastaId,
      'hasta_ad_soyad': hastaAdSoyad,
      'tarih': Timestamp.fromDate(tarih), // DateTime -> Timestamp
      'saat': saat,
      'durum': durum,
      'not': not,
    };
  }
}

// Helper fonksiyon: String durumu Enum'a çevirir (UI'da kullanmak için)
RandevuDurum stringToEnum(String durum) {
  switch (durum) {
    case 'Onaylandi': return RandevuDurum.Onaylandi;
    case 'Beklemede': return RandevuDurum.Beklemede;
    case 'IptalEdildi': return RandevuDurum.IptalEdildi;
    case 'Gecmis': return RandevuDurum.Gecmis;
    default: return RandevuDurum.Beklemede;
  }
}


class Kullanici{
  String adi;
  String eposta;

  Kullanici(this.adi, this.eposta);

}

class Recete {
  String? id;
  final String randevuId;
  final String hastaId;
  final String hastaAdSoyad;
  final String doktorId;
  final String doktorAdi;
  final String receteNo;
  final DateTime tarih;
  final String ilaclarVeNotlar;

  Recete({
    this.id,
    required this.randevuId,
    required this.hastaId,
    required this.hastaAdSoyad,
    required this.doktorId,
    required this.doktorAdi,
    required this.receteNo,
    required this.tarih,
    required this.ilaclarVeNotlar,
  });

  // Firestore'dan veri okumak için
  factory Recete.fromMap(Map<String, dynamic> map, String docId) {
    return Recete(
      id: docId,
      randevuId: map['randevu_id'] ?? '',
      hastaId: map['hasta_id'] ?? '',
      hastaAdSoyad: map['hasta_ad_soyad'] ?? '',
      doktorId: map['doktor_id'] ?? '',
      doktorAdi: map['doktor_adi'] ?? '',
      receteNo: map['recete_no'] ?? '',
      tarih: (map['tarih'] as Timestamp).toDate(),
      ilaclarVeNotlar: map['ilaclar_ve_notlar'] ?? '',
    );
  }

  // Firestore'a veri yazmak için
  Map<String, dynamic> toMap() {
    return {
      'randevu_id': randevuId,
      'hasta_id': hastaId,
      'hasta_ad_soyad': hastaAdSoyad,
      'doktor_id': doktorId,
      'doktor_adi': doktorAdi,
      'recete_no': receteNo,
      'tarih': Timestamp.fromDate(tarih),
      'ilaclar_ve_notlar': ilaclarVeNotlar,
    };
  }
}

