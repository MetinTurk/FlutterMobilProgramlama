import 'package:dis_polikinlik_randevu_sistemi/Ayarlar.dart';
import 'package:dis_polikinlik_randevu_sistemi/hastaAnasayfa/HastaAnasayfa.dart';
import 'package:dis_polikinlik_randevu_sistemi/randevuSistemi/RandevuSayfasi.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Hastalar.dart';
import '../randevuSistemi/RandevuVeriModelleri.dart';
import '../styleClasslar.dart';

class Hastaanasayfabottomnavigation extends StatefulWidget {
  // GÜNCELLEME 1: baslangicIndeksi parametresi eklendi, varsayılanı 0 (Anasayfa)
  const Hastaanasayfabottomnavigation({
    Key? key,
    required this.hasta,
    this.baslangicIndeksi = 0
  }) : super(key: key);

  final Hasta hasta;
  final int baslangicIndeksi;

  @override
  State<Hastaanasayfabottomnavigation> createState() => _HastaanasayfabottomnavigationState();
}

class _HastaanasayfabottomnavigationState extends State<Hastaanasayfabottomnavigation> {

  late final List<Widget> sayfaListesi;
  int secilenIndeks = 0;

  @override
  void initState() {
    super.initState();
    // GÜNCELLEME 2: Dışarıdan gelen indeksi başlangıç değeri olarak atıyoruz
    secilenIndeks = widget.baslangicIndeksi;

    sayfaListesi = [
      Hastaanasayfa(hasta: widget.hasta),
      RandevuSayfasi(hasta: widget.hasta,),
      Ayarlar(kullanici: Kullanici(widget.hasta.ad.toString(),widget.hasta.email.toString())),
    ];
  }

  // ... (Geri kalan _cikisSorusu ve build metodun AYNEN kalacak) ...
  // Sadece yukarıdaki constructor ve initState kısımlarını değiştirmen yeterli.

  Future<bool> _cikisSorusu() async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Çıkış"),
        content: Text("Uygulamadan çıkmak istiyor musunuz?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text("İptal"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text("Çık"),
          ),
        ],
      ),
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (secilenIndeks != 0) {
          setState(() {
            secilenIndeks = 0;
          });
          return false;
        }
        else {
          return await _cikisSorusu();
        }
      },
      child: Scaffold(
        body: sayfaListesi[secilenIndeks],
        bottomNavigationBar: BottomNavigationBar(
          items: [
            BottomNavigationBarItem(
                icon: Icon(Icons.domain),
                label: "Anasayfa"
            ),
            BottomNavigationBarItem(
                icon: Icon(Icons.date_range_sharp),
                label: "Randevularım"
            ),
            BottomNavigationBarItem(
                icon: Icon(Icons.settings),
                label: "Ayarlar"
            ),
          ],
          backgroundColor: Renkler.AcikMavi,
          selectedItemColor: Renkler.vurguRenk,
          unselectedItemColor: Colors.white,
          currentIndex: secilenIndeks,
          onTap: (indeks){
            setState(() {
              secilenIndeks = indeks;
            });
          },
        ),
      ),
    );
  }
}