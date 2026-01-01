import 'package:dis_polikinlik_randevu_sistemi/randevuSistemi/RandevuHizmet.dart';
import 'package:dis_polikinlik_randevu_sistemi/styleClasslar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Hastalar.dart';
import '../hastaAnasayfa/HizliErisimItem.dart';

class Hastaanasayfa extends StatefulWidget {
  Hasta hasta;

   Hastaanasayfa({required this.hasta});

  @override
  State<Hastaanasayfa> createState() => _HastaanasayfaState();
}


class _HastaanasayfaState extends State<Hastaanasayfa> {
  late Future<List<HizliErisimItem>> _hizliErisimFuture;

  Future<List<HizliErisimItem>> _fetchHizliErisimItems() async {
    await Future.delayed(Duration(milliseconds: 1500));

    return [
      HizliErisimItem(
        icon: Icons.person_search_outlined,
        title: "Doktorlarımız",
        subtitle: "Sektörün iyilerini...",
        iconColor: Colors.teal,
      ),
      HizliErisimItem(
        icon: Icons.medical_services_outlined,
        title: "Hizmetlerimiz",
        subtitle: "Hizmete tıkla...",
        iconColor: Colors.teal,
      ),
      HizliErisimItem(
        icon: Icons.apartment_outlined,
        title: "Kliniğimiz",
        subtitle: "Nerdeyiz?...",
        iconColor: Colors.teal,
      ),
      HizliErisimItem(
        icon: Icons.phone_in_talk_outlined,
        title: "Acil Durum",
        subtitle: ""
            "Bize 7/24 ulaşın",
        iconColor: Colors.teal,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _hizliErisimFuture = _fetchHizliErisimItems();
  }


  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: false, // Geri tuşuyla sayfanın kapanmasını engeller
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;

          // Kullanıcıya çıkış onay diyaloğu gösterelim
          final bool cikisOnay = await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("Uygulamadan Çıkılsın mı?"),
              content: const Text("Çıkmak istediğinize emin misiniz?"),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Hayır")),
                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Evet")),
              ],
            ),
          ) ?? false;

          if (cikisOnay) {
            // Eğer kullanıcı 'Evet' derse uygulamayı kapatmak için sistem seviyesinde geri gitmeye izin ver
            // Navigator.of(context).pop(); yerine sistem çıkışı için:
            SystemChannels.platform.invokeMethod('SystemNavigator.pop');
          }
        },
        child: Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 40.0, left: 16.0, right: 16.0, bottom: 20.0),
              child: Row(
                children: [
                  Icon(
                    Icons.account_circle_outlined,
                    size: 45,
                    color: Colors.grey[600],
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Merhaba, ${widget.hasta.ad}!",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Kliniğimize hoş geldin!",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _buildRandevuKarti(),

            Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 24.0, bottom: 8.0),
              child: Text(
                "Hızlı Erişim",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),

            _buildHizliErisimList(),

            SizedBox(height: 30),
          ],
        ),
      ),
    )
    );
  }

  Widget _buildHizliErisimList() {
    return FutureBuilder<List<HizliErisimItem>>(
      future: _hizliErisimFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: CircularProgressIndicator(),
            ),
          );
        } else if (snapshot.hasError) {
          return Center(
            child: Text("İnternet bağlantınızı kontrol edin: ${snapshot.error}"),
          );
        } else if (snapshot.hasData) {
          final items = snapshot.data!;

          return ListView(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            children: [
              Row(
                children: [
                  Expanded(child: _buildHizliErisimKarti(items[0])),
                  SizedBox(width: 16),
                  Expanded(child: _buildHizliErisimKarti(items[1])),
                ],
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildHizliErisimKarti(items[2])),
                  SizedBox(width: 16),
                  Expanded(child: _buildHizliErisimKarti(items[3])),
                ],
              ),
            ],
          );
        } else {
          return Center(child: Text("Hızlı erişim menüsü bulunamadı."));
        }
      },
    );
  }

  Widget _buildHizliErisimKarti(HizliErisimItem item) {
    return InkWell(
      onTap: () {
        print("${item.title} tıklandı!");
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(item.icon, size: 40, color: item.iconColor),
            SizedBox(height: 12),
            Text(
              item.title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 4),
            Text(
              item.subtitle,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRandevuKarti() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: Color(0xFFE0F2F1),
          borderRadius: BorderRadius.circular(20.0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: SizedBox(
                width: 90,
                height: 90,
                child: Image.asset(
                  'girisEkraniResimler/HastaAnasayfaDis.png',
                  width: 70,
                ),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Gülümsemen İçin Buradayız!",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Color(0xFF00695C),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Size uygun bir randevu bulmak ister misiniz?",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: () {
                      print("Randevu Oluştur tıklandı!");
                      Navigator.push(context, MaterialPageRoute(builder: (context) => RandevuHizmet(hasta: widget.hasta,),));
                    },
                    child: Text("HEMEN RANDEVU OLUŞTUR"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFF57C00),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.0),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      elevation: 3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}