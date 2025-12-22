import 'package:dis_polikinlik_randevu_sistemi/Hastalar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../styleClasslar.dart';
import 'RandevuDoktor.dart';
import 'RandevuVeriModelleri.dart'; // Bu dosyada 'sabitHizmetler' ve 'Hizmet' sınıfı olduğundan emin ol.


class RandevuHizmet extends StatefulWidget {
  const RandevuHizmet({Key? key , required this.hasta}) : super(key: key);

  final Hasta hasta;

  @override
  _RandevuHizmetState createState() => _RandevuHizmetState();
}

class _RandevuHizmetState extends State<RandevuHizmet> {
  Hizmet? _secilenHizmet;

  @override
  Widget build(BuildContext context) {
    // sabitHizmetler listesi RandevuVeriModelleri.dart dosyasından geliyor.
    // Eğer hata alıyorsan o dosyada bu listenin tanımlı olduğundan emin ol.

    return Scaffold(
      backgroundColor: Renkler.kAcikGri,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          _buildStepHeader(
            "Adım 1/3: Hizmet Seçimi",
            "Hangi hizmeti almak istersiniz?",
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: sabitHizmetler.length,
              itemBuilder: (context, index) {
                final hizmet = sabitHizmetler[index];
                final bool isSelected = _secilenHizmet == hizmet;

                return _buildHizmetKarti(hizmet, isSelected);
              },
            ),
          ),
          _buildNextButton(context),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withOpacity(0.1),
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new, color: Renkler.kAntrasit),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        "Randevu Al",
        style: TextStyle(color: Renkler.kAntrasit, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStepHeader(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Renkler.kKoyuMavi,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              color: Renkler.kAntrasit,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHizmetKarti(Hizmet hizmet, bool isSelected) {
    return Card(
      elevation: 3,
      // Colors.green[100] yerine stil sınıfını kullanabiliriz, ama orijinalini korudum
      color: isSelected ? Colors.green[50] : Colors.white,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? Renkler.kYesilRenk : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _secilenHizmet = hizmet;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Icon(hizmet.icon, color: Renkler.kKoyuMavi, size: 30),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hizmet.ad,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: Renkler.kAntrasit,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      hizmet.aciklama,
                      style: TextStyle(fontSize: 14, color: Renkler.kPasifMetin),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: Renkler.kYesilRenk),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton(BuildContext context) {
    bool isActive = _secilenHizmet != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, -5))
          ]
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isActive ? Renkler.kKoyuMavi : Renkler.kOrtaGri,
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: isActive
            ? () {
          // RandevuDoktor sayfasına geçiş
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RandevuDoktor(
                secilenHizmet: _secilenHizmet!,
                hasta: widget.hasta,
              ),
            ),
          );
        }
            : null,
        child: Text("Devam Et", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),),
      ),
    );
  }
}