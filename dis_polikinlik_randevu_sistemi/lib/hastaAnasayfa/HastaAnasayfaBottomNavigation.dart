import 'package:dis_polikinlik_randevu_sistemi/Ayarlar.dart';
import 'package:dis_polikinlik_randevu_sistemi/hastaAnasayfa/HastaAnasayfa.dart';
import 'package:dis_polikinlik_randevu_sistemi/randevuSistemi/RandevuSayfasi.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Uygulamadan çıkış komutu için gerekli

import '../Hastalar.dart';
import '../randevuSistemi/RandevuVeriModelleri.dart';
import '../styleClasslar.dart';

class Hastaanasayfabottomnavigation extends StatefulWidget {
  Hastaanasayfabottomnavigation({required this.hasta});
  final Hasta hasta;

  @override
  State<Hastaanasayfabottomnavigation> createState() => _HastaanasayfabottomnavigationState();
}

class _HastaanasayfabottomnavigationState extends State<Hastaanasayfabottomnavigation> {

  late final List<Widget> sayfaListesi;
  int secilenIndeks = 0;

  @override
  void initState() {
    super.initState();
    sayfaListesi = [
      Hastaanasayfa(hasta: widget.hasta),
      RandevuSayfasi(hasta: widget.hasta,),
      Ayarlar(kullanici: Kullanici(widget.hasta.ad.toString(),widget.hasta.email.toString())),
    ];
  }

  // Çıkış uyarısı fonksiyonu (Dilersen tasarımını özelleştirebilirsin)
  Future<bool> _cikisSorusu() async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Çıkış"),
        content: Text("Uygulamadan çıkmak istiyor musunuz?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false), // Hayır
            child: Text("İptal"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true), // Evet
            child: Text("Çık"),
          ),
        ],
      ),
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    // WillPopScope: Fiziksel geri tuşunu dinler
    return WillPopScope(
      onWillPop: () async {
        // EĞER Anasayfada değilsek (Randevular veya Ayarlar'daysak)
        if (secilenIndeks != 0) {
          setState(() {
            secilenIndeks = 0; // Bizi Anasayfaya gönder
          });
          return false; // Uygulamadan çıkmayı engelle
        }
        // EĞER Zaten Anasayfadaysak
        else {
          // Çıkış sorusunu sor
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