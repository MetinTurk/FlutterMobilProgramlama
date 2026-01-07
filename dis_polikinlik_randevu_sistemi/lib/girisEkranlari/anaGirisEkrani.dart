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
    // Ekran boyutlarını alıyoruz
    var ekranBilgisi = MediaQuery.of(context);
    final double ekranYuksekligi = ekranBilgisi.size.height;
    final double ekranGenisligi = ekranBilgisi.size.width;

    return Scaffold(
      body: Stack(
        children: [
          // KATMAN 1: Arkaplan Resmi (Duvar Kağıdı Gibi)
          Container(
            height: ekranYuksekligi,
            width: ekranGenisligi,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("girisEkraniResimler/girisarkaplan.png"),
                fit: BoxFit.cover, // Ekranı doldurur
              ),
            ),
          ),

          // KATMAN 2: İçerik
          SafeArea(
            child: Column(
              children: [
                // --- DÜZELTME BURADA ---
                // Ekran yüksekliğinin %18'i kadar boşluk bırakıyoruz.
                // Bu sayede "NOVA DENTAL" yazısı, arkaplandaki diş logosunun altına iner.
                SizedBox(height: ekranYuksekligi * 0.18),

                // --- LOGO YAZISI ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "NOVA ",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Renkler.KoyuMavi,
                      ),
                    ),
                    Text(
                      "DENTAL",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20), // Yazı ile resim arası boşluk

                // --- ORTA RESİM (DOKTORLAR) ---
                // Expanded kullanarak kalan alana yayılmasını sağlıyoruz
                // Flex değerini artırarak resme daha fazla yer ayırdık
                Expanded(
                  flex: 6,
                  child: Container(
                    width: ekranGenisligi * 0.85, // Genişliğin %85'ini kaplasın
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20.0),
                      child: Image.asset(
                        'girisEkraniResimler/anagirisEkrani.png',
                        fit: BoxFit.cover, // Resmi çerçeveye sığdır
                        alignment: Alignment.topCenter, // Resmi yukarı hizala
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // --- BUTONLAR ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: Row(
                    children: [
                      // Hasta Giriş
                      Expanded(
                        child: SizedBox(
                          height: 55,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const Hastagiris()));
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Renkler.KoyuMavi,
                              foregroundColor: Colors.white,
                              elevation: 5,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: const Text('Hasta Giriş', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),

                      const SizedBox(width: 15),

                      // Doktor Giriş
                      Expanded(
                        child: SizedBox(
                          height: 55,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const Doktorgiris()));
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Renkler.KoyuMavi,
                              foregroundColor: Colors.white,
                              elevation: 5,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: const Text('Doktor Giriş', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // --- ALT KISIM (Linkler) ---
                // Spacer, kalan boşluğu iterek linkleri en alta yapıştırır
                const Spacer(flex: 1),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 20.0),
                      child: TextButton(
                        child: Text("Yardım ve destek", style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                        onPressed: () {
                          // Yardım işlemleri
                        },
                      ),
                    ),

                    // Gizli Admin Butonu (Sağ altta)
                    Padding(
                      padding: const EdgeInsets.only(right: 20.0),
                      child: IconButton(
                        icon: Icon(Icons.admin_panel_settings_outlined, size: 20, color: Colors.grey[400]),
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminGiris()));
                        },
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10), // En alttan biraz boşluk
              ],
            ),
          ),
        ],
      ),
    );
  }
}