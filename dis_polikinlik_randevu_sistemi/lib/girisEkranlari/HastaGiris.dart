import 'package:dis_polikinlik_randevu_sistemi/Hastalar.dart';
import 'package:dis_polikinlik_randevu_sistemi/girisEkranlari/HastaKayitOl.dart';
import 'package:flutter/material.dart';

import '../hastaAnasayfa/HastaAnasayfaBottomNavigation.dart';

class Hastagiris extends StatefulWidget {
  const Hastagiris({super.key});

  @override
  State<Hastagiris> createState() => _HastagirisState();
}

class _HastagirisState extends State<Hastagiris> {

  late var ekranBilgisi = MediaQuery.of(context);
  late final double ekranYuksekligi = ekranBilgisi.size.height;
  late final double ekranGenisligi = ekranBilgisi.size.width;

  var tfEposta = TextEditingController();
  var tfSifre = TextEditingController();

  var hastaListesi = HastaListesi.hastaListesi;



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage("girisEkraniResimler/arkaplan2.png"),
              fit: BoxFit.cover,
            ),
          ),
        
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                    width: ekranGenisligi*0.6,
                    height: ekranYuksekligi*0.4,
                    child: Image.asset("girisEkraniResimler/novadental.png")
                ),
        
                Padding(
                  padding: const EdgeInsets.only(top: 5.0,bottom: 40.0),
                  child: Text("Gülümsemenize Değer Katıyoruz",
                    style: TextStyle(color: Color(0xFF00695C),),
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
                      controller: tfEposta,
                      decoration: InputDecoration(
                        hintText: "E-posta Adresiniz",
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
                      controller: tfSifre,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: "Şifreniz",
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      ),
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
                        print("Giriş yapıldı");
                        List<Hastalar> tumKayitliHastalar = HastaListesi.hastaListesi;

                        String girilenEmail = tfEposta.text;
                        String girilenSifre = tfSifre.text;
        
                        Hastalar? bulunanHasta;
        
                        for (var hasta in tumKayitliHastalar) {
                          if (hasta.hasta_mailAdresi == girilenEmail && hasta.hasta_sifre == girilenSifre) {
                            bulunanHasta = hasta;
                            break;
                          }
                        }

                        if (bulunanHasta != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Hastaanasayfabottomnavigation(hasta: bulunanHasta!),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Email veya şifre hatalı!")),
                          );
                        }
                      },
                      child: Text("Giriş Yap",style: TextStyle(fontSize: ekranGenisligi/25,color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(backgroundColor:Color(0xFF005A9C),),
        
                    ),
                  ),
                ),
        
                TextButton(
                  onPressed: (){
                    print("Şifremi unuttuma basıldı");
                  },
                  child: Text(
                    "Şifremi Unuttum",
                    style: TextStyle(
                      color: Color(0xFF9AA8B6),
                      fontWeight: FontWeight.bold,
                      fontSize: ekranGenisligi/30,
                    ),
                  ),
        
                ),
                TextButton(
                  onPressed: (){
                    print("Geçiş yapıldı");
                    Navigator.push(context, MaterialPageRoute(builder: (context) => Hastakayitol(),));
                  },
                  child: Text(
                    "Hesabın yok mu? Kayıt ol",
                    style: TextStyle(
                      color: Color(0xFF005A9C),
                      fontWeight: FontWeight.bold,
                      fontSize: ekranGenisligi/30,
                    ),
                  ),

                ),
                SizedBox(height: 15,)
              ],
            ),
          ),
        ),
      ),

    );
  }
}
