import 'package:dis_polikinlik_randevu_sistemi/Ayarlar.dart';
import 'package:dis_polikinlik_randevu_sistemi/Doktor.dart';
import 'package:dis_polikinlik_randevu_sistemi/doktorAnasayfa/DoktorAnasayfa.dart';
import 'package:dis_polikinlik_randevu_sistemi/doktorAnasayfa/DoktorRandevular.dart';
import 'package:dis_polikinlik_randevu_sistemi/hastaAnasayfa/HastaAnasayfa.dart';
import 'package:dis_polikinlik_randevu_sistemi/randevuSistemi/RandevuSayfasi.dart';
import 'package:flutter/material.dart';

import '../Hastalar.dart';
import '../randevuSistemi/RandevuVeriModelleri.dart';
import '../styleClasslar.dart';

class Doktorbottomnavigation extends StatefulWidget {
  late Doktor doktor;
  Doktorbottomnavigation({super.key , required this.doktor});

  @override
  State<Doktorbottomnavigation> createState() => _DoktorbottomnavigationState();
}

class _DoktorbottomnavigationState extends State<Doktorbottomnavigation> {

  late var sayafListesi = [
    Doktoranasayfa(doktor: widget.doktor,),
    Doktorrandevular(doktor: widget.doktor,),
    Ayarlar(kullanici: Kullanici(widget.doktor.ad.toString(),widget.doktor.email.toString()))];
  int secilenIndeks = 0;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: sayafListesi[secilenIndeks],
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
              icon: Icon(Icons.domain),
              label: "Anasayfa"
          ),
          BottomNavigationBarItem(
              icon: Icon(Icons.date_range_sharp),
              label: "Randevular"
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
