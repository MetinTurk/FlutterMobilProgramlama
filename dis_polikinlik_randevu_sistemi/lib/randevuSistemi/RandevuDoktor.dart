import 'package:flutter/material.dart';
import '../Doktor.dart';
import '../Hastalar.dart';
import '../styleClasslar.dart' show Renkler;
import 'RandevuTarih.dart';
import 'RandevuVeriModelleri.dart';

class RandevuDoktor extends StatefulWidget {
  final Hizmet secilenHizmet;

  const RandevuDoktor({Key? key, required this.secilenHizmet ,required this.hasta})
      : super(key: key);

  final Hastalar hasta;

  @override
  _RandevuDoktorState createState() => _RandevuDoktorState();
}

class _RandevuDoktorState extends State<RandevuDoktor> {
  Doktor? _secilenDoktor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Renkler.kAcikGri,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          _buildStepHeader(
            "Adım 2/3: Doktor Seçimi",
            "Hangi doktorumuzdan randevu almak istersiniz?",
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: sabitDoktorlar.length,
              itemBuilder: (context, index) {
                final doktor = sabitDoktorlar[index];
                final bool isSelected = _secilenDoktor == doktor;

                return _buildDoktorKarti(doktor, isSelected);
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

  Widget _buildDoktorKarti(Doktor doktor, bool isSelected) {
    return Card(
      elevation: 3,
      color: Colors.green[100],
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
            _secilenDoktor = doktor;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Renkler.kAcikMavi,
                backgroundImage: NetworkImage(doktor.fotoUrl),
                onBackgroundImageError: (e, s) => {},
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doktor.ad,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: Renkler.kAntrasit,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      doktor.uzmanlik,
                      style: TextStyle(fontSize: 14, color: Renkler.kPasifMetin),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton(BuildContext context) {
    bool isActive = _secilenDoktor != null;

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
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RandevuTarih(
                secilenHizmet: widget.secilenHizmet,
                secilenDoktor: _secilenDoktor!,
                hasta: widget.hasta,
              ),
            ),
          );
        }
            : null,
        child: Text(
          "Devam Et",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}