class Hastalar {
  String hasta_id;
  String hasta_adi;
  String hasta_soyadi;
  String hasta_mailAdresi;
  String hasta_adres;
  bool cinsiyet;
  String dogumTarihi;
  String hasta_sifre;

  Hastalar(this.hasta_id, this.hasta_adi, this.hasta_soyadi,
      this.hasta_mailAdresi, this.hasta_adres, this.cinsiyet, this.dogumTarihi,this.hasta_sifre);
}

class HastaListesi{

  static List<Hastalar> hastaListesi = <Hastalar>[
    Hastalar(
        "1",
        "Metin",
        "Türk",
        "hasta@gmail.com",
        "Eskişehir",
        true,
        "11/05/2005",
        "123456"
    ),
  ];

  static void HastaEkle(Hastalar hasta){
    hastaListesi.add(hasta);
  }
}