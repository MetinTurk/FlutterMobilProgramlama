class Hasta {
  String id; // Firebase Auth UID'si buraya gelecek
  String ad;
  String soyad;
  String email;
  String adres;
  String cinsiyet; // Bool yerine String daha yönetilebilir olabilir ("Erkek", "Kadın")
  String dogumTarihi;
  // DİKKAT: Şifre alanı kaldırıldı!

  Hasta({
    required this.id,
    required this.ad,
    required this.soyad,
    required this.email,
    required this.adres,
    required this.cinsiyet,
    required this.dogumTarihi,
  });

  // Veritabanına (Firestore) veri gönderirken kullanılır
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ad': ad,
      'soyad': soyad,
      'email': email,
      'adres': adres,
      'cinsiyet': cinsiyet,
      'dogumTarihi': dogumTarihi,
      'role': 'hasta', // Rol tabanlı kontrol için önemli
    };
  }

  // Veritabanından veri çekerken kullanılır
  factory Hasta.fromMap(Map<String, dynamic> map) {
    return Hasta(
      id: map['id'] ?? '',
      ad: map['ad'] ?? '',
      soyad: map['soyad'] ?? '',
      email: map['email'] ?? '',
      adres: map['adres'] ?? '',
      cinsiyet: map['cinsiyet'] ?? '',
      dogumTarihi: map['dogumTarihi'] ?? '',
    );
  }
}