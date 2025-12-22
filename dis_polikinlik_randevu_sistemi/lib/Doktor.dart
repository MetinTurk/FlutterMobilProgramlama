class Doktor {
  String id; // Firebase Auth UID
  String ad;
  String uzmanlik;
  String fotoUrl;
  String tcKimlik;
  String email;
  // DİKKAT: Şifre alanı kaldırıldı!

  Doktor({
    required this.id,
    required this.ad,
    required this.tcKimlik,
    required this.uzmanlik,
    required this.fotoUrl,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ad': ad,
      'uzmanlik': uzmanlik,
      'fotoUrl': fotoUrl,
      'tcKimlik': tcKimlik,
      'email': email,
      'role': 'doktor', // Giriş yaparken kim doktor kim hasta ayırmak için
    };
  }

// fromMap fonksiyonu da Hasta modelindeki gibi olacak...
}