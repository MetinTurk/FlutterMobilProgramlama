import 'package:dis_polikinlik_randevu_sistemi/Doktor.dart';
import 'package:dis_polikinlik_randevu_sistemi/doktorAnasayfa/doktorBottomNavigation.dart';
import 'package:flutter/material.dart';

import '../randevuSistemi/RandevuVeriModelleri.dart';

class Doktorgiris extends StatefulWidget {
  const Doktorgiris({super.key});

  @override
  State<Doktorgiris> createState() => _DoktorgirisState();
}

class _DoktorgirisState extends State<Doktorgiris> {

  @override
  Widget build(BuildContext context) {

    var ekranBilgisi = MediaQuery.of(context);
    final double ekranYuksekligi = ekranBilgisi.size.height;
    final double ekranGenisligi = ekranBilgisi.size.width;

    var tfTcKimlik = TextEditingController();
    var tfsifre = TextEditingController();

    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 23),
          child: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("girisEkraniResimler/arkaplan.png"),
                fit: BoxFit.cover,
              ),
            ),

            child: Padding(
              padding: const EdgeInsets.only(top: 35),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Image.asset("girisEkraniResimler/doktorkadin.png"),
                          ),
                        ),


                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Image.asset("girisEkraniResimler/doktorerkek.png"),
                          ),
                        ),
                      ],
                    ),

                    Padding(
                      padding: const EdgeInsets.only(top: 5.0,bottom: 40.0),
                      child: Text("Hekim Girişi", style: TextStyle(color: Colors.indigo[700], fontSize: 24.0, fontWeight: FontWeight.bold,
                       ),
                      ),
                    ),


                    Padding(
                      padding:  EdgeInsets.symmetric(
                        horizontal: ekranYuksekligi/25,
                        vertical: ekranYuksekligi/80,
                      ),
                      child: Material(
                        elevation: 10.0,
                        shadowColor: Colors.blueGrey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(10.0),
                        color: Colors.white,
                        child: TextField(
                          controller: tfTcKimlik,
                          decoration: InputDecoration(
                            hintText: "TC Kimlik Numaranız",
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                          ),
                        ),
                      ),
                    ),

                    Padding(
                      padding:  EdgeInsets.symmetric(
                        horizontal: ekranYuksekligi/25,
                        vertical: ekranYuksekligi/80,
                      ),
                      child: Material(
                        elevation: 10.0,
                        shadowColor: Colors.blueGrey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(10.0),
                        color: Colors.white,
                        child: TextField(
                          controller: tfsifre,
                          obscureText: true,
                          decoration: InputDecoration(
                            hintText: "***",
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                          ),
                        ),
                      ),
                    ),

                    TextButton(
                      onPressed: (){
                        print("Şifremi unuttuma basıldı");
                      },
                      child: Text(
                        "Şifremi Unuttum", style: TextStyle(color: Colors.black12, fontWeight: FontWeight.bold, fontSize: ekranGenisligi/30,
                        ),
                      ),
                    ),

                    Padding(
                      padding:  EdgeInsets.all(ekranYuksekligi/30),
                      child: SizedBox(
                        width: ekranGenisligi/1.2,
                        height: ekranYuksekligi/12,
                        child: ElevatedButton(
                          onPressed: (){
                            List<Doktor> tumKayitliDoktorlar = sabitDoktorlar;

                            String girilenTcKimlik = tfTcKimlik.text;
                            String girilenSifre = tfsifre.text;

                            Doktor? bulunanDoktor;

                            for (var doktor in tumKayitliDoktorlar) {
                              if (doktor.TcKimlik == girilenTcKimlik && doktor.sifre == girilenSifre) {
                                bulunanDoktor = doktor;
                                break;
                              }
                            }

                            if (bulunanDoktor != null) {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => Doktorbottomnavigation(doktor: bulunanDoktor!)),);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Email veya şifre hatalı!")),
                              );
                            print("Giriş yapıldı");
                          }
                          },
                          style: ElevatedButton.styleFrom(backgroundColor:Colors.blueAccent),
                          child: Text("Giriş Yap",style: TextStyle(fontSize: ekranGenisligi/25,color: Colors.white),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 65,)
                  ],
                ),
              ),
            ),
          ),
        ),
      ),

    );
  }
}
