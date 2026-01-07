import 'package:dis_polikinlik_randevu_sistemi/adminPanel/AdminGiris.dart';
import 'package:dis_polikinlik_randevu_sistemi/girisEkranlari/DoktorGiris.dart';
import 'package:dis_polikinlik_randevu_sistemi/girisEkranlari/HastaGiris.dart';
import 'package:dis_polikinlik_randevu_sistemi/styleClasslar.dart';
import 'package:flutter/material.dart';

class Anagirisekrani extends StatefulWidget {
  const Anagirisekrani({super.key});

  @override
  State<Anagirisekrani> createState() => _AnagirisekraniState();
}

class _AnagirisekraniState extends State<Anagirisekrani> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.only(top: 120),
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage("girisEkraniResimler/girisarkaplan.png"),
              fit: BoxFit.cover,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: 65),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                   Row(
                     mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "NOVA ",
                          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Renkler.KoyuMavi,),
                        ),
                        Text(
                          "DENTAL",
                          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black,),
                        ),
                      ],
                    ),

                  SizedBox(height: 30),

                  Container(
                    width: MediaQuery.of(context).size.width * 0.8,
                    child: AspectRatio(
                      aspectRatio: 17 / 13,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15.0),
                        child: Image.asset(
                          'girisEkraniResimler/anagirisEkrani.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),


                  SizedBox(height: 60),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => Hastagiris(),));
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Renkler.KoyuMavi,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text('Hasta Giriş', style: TextStyle(fontSize: 16)),
                          ),
                        ),
                        SizedBox(width: 20),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => Doktorgiris(),));
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Renkler.KoyuMavi,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text('Doktor Giriş', style: TextStyle(fontSize: 16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0,left: 16.0),
                        child: TextButton(
                            child: Text("Yardım ve destek için tıklayınız."),
                            onPressed: (){

                            },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 25,)
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

