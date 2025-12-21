import 'package:dis_polikinlik_randevu_sistemi/Ayarlar.dart';
import 'package:dis_polikinlik_randevu_sistemi/hastaAnasayfa/HastaAnasayfa.dart';
import 'package:dis_polikinlik_randevu_sistemi/randevuSistemi/RandevuSayfasi.dart';
import 'package:flutter/material.dart';

import '../Hastalar.dart';
import '../randevuSistemi/RandevuVeriModelleri.dart';
import '../styleClasslar.dart';

class Hastaanasayfabottomnavigation extends StatefulWidget {
  Hastaanasayfabottomnavigation({required this.hasta});
  final Hastalar hasta;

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
      Ayarlar(kullanici: Kullanici(widget.hasta.hasta_adi.toString(),widget.hasta.hasta_mailAdresi.toString())),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
    );
  }
}
