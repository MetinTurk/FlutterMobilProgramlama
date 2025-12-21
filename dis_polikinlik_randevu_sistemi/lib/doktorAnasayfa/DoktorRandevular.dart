import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../styleClasslar.dart';
import '../randevuSistemi/RandevuVeriModelleri.dart';
import 'package:intl/intl.dart';

class Doktorrandevular extends StatefulWidget {
  const Doktorrandevular({Key? key}) : super(key: key);



  @override
  _DoktorrandevularState createState() => _DoktorrandevularState();
}

class _DoktorrandevularState extends State<Doktorrandevular> {
  int _seciliSegment = 0;
  late List<Randevu> _gosterilecekRandevular;
  final DateFormat _tarihFormatlayici = DateFormat('d MMMM y', 'tr_TR');

  @override
  void initState() {
    super.initState();
    _filtreleListeyi(0);
  }

  void _filtreleListeyi(int index) {
    setState(() {
      _seciliSegment = index;
      if (index == 0) {
        _gosterilecekRandevular = mockRandevular
            .where((r) => r.tarih.isAfter(DateTime.now()))
            .toList();
      } else {
        _gosterilecekRandevular = mockRandevular
            .where((r) => r.tarih.isBefore(DateTime.now()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Renkler.kAcikGri,
      appBar: AppBar(
        backgroundColor: Renkler.kAcikGri,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Randevular",
          style: TextStyle(color: Renkler.kAntrasit, fontWeight: FontWeight.bold),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          _buildSegmentControl(),
          if (_gosterilecekRandevular.isEmpty)
            _buildBosListeKarti()
          else
            _buildRandevuListesi(),
        ],
      ),
    );
  }

  Widget _buildSegmentControl() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      child: CupertinoSlidingSegmentedControl<int>(
        backgroundColor: Renkler.kOrtaGri.withOpacity(0.5),
        thumbColor: Renkler.kKoyuMavi,
        groupValue: _seciliSegment,
        onValueChanged: (int? newValue) {
          if (newValue != null) {
            _filtreleListeyi(newValue);
          }
        },
        children: {
          0: _buildSegmentText("Gelecek Randevular", _seciliSegment == 0),
          1: _buildSegmentText("Geçmiş Randevular", _seciliSegment == 1),
        },
      ),
    );
  }

  Widget _buildSegmentText(String text, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Text(
        text,
        style: TextStyle(
          color: isSelected ? Colors.white : Renkler.kAntrasit,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildBosListeKarti() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today_outlined, size: 60, color: Renkler.kPasifMetin),
            SizedBox(height: 16),
            Text(
              _seciliSegment == 0
                  ? "Gelecek randevu bulunmuyor."
                  : "Geçmiş randevu bulunmuyor.",
              style: TextStyle(fontSize: 16, color: Renkler.kPasifMetin),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRandevuListesi() {
    return Expanded(
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16),
        itemCount: _gosterilecekRandevular.length,
        itemBuilder: (context, index) {
          final randevu = _gosterilecekRandevular[index];
          return _buildRandevuKarti(randevu);
        },
      ),
    );
  }

  Widget _buildRandevuKarti(Randevu randevu) {
    return Card(
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withOpacity(0.1),
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${_tarihFormatlayici.format(randevu.tarih)}, ${randevu.saat}",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Renkler.kAntrasit,
                  ),
                ),
                _buildDurumChip(randevu.durum),
              ],
            ),
            Divider(height: 24, color: Renkler.kAcikGri),
            Text(
              "Hasta Adı: Metib",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Renkler.kAntrasit.withOpacity(0.8),
              ),
            ),
            SizedBox(height: 4),
            Text(
              "Hizmet: ${randevu.hizmet.ad}",
              style: TextStyle(fontSize: 14, color: Renkler.kPasifMetin),
            ),
            if (randevu.durum == RandevuDurum.Beklemede)
              _buildAksiyonButonlari(randevu),
          ],
        ),
      ),
    );
  }

  Widget _buildAksiyonButonlari(Randevu randevu) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                setState(() {
                  randevu.durum = RandevuDurum.IptalEdildi;
                  _filtreleListeyi(_seciliSegment);
                });
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red[700],
                side: BorderSide(color: Colors.red[700]!),
              ),
              child: Text("Reddet"),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  randevu.durum = RandevuDurum.Onaylandi;
                  _filtreleListeyi(_seciliSegment);
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Renkler.kYesilRenk,
                foregroundColor: Colors.white,
              ),
              child: Text("Onayla"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurumChip(RandevuDurum durum) {
    String text;
    Color chipColor;
    Color textColor;

    switch (durum) {
      case RandevuDurum.Onaylandi:
        text = "ONAYLANDI";
        chipColor = Renkler.kYesilRenk.withOpacity(0.1);
        textColor = Renkler.kYesilRenk;
        break;
      case RandevuDurum.Beklemede:
        text = "BEKLEMEDE";
        chipColor = Renkler.kAcikMavi.withOpacity(0.15);
        textColor = Renkler.kAcikMavi;
        break;
      case RandevuDurum.IptalEdildi:
        text = "İPTAL EDİLDİ";
        chipColor = Colors.red.withOpacity(0.1);
        textColor = Colors.red[700]!;
        break;
      case RandevuDurum.Gecmis:
        text = "TAMAMLANDI";
        chipColor = Renkler.kOrtaGri.withOpacity(0.3);
        textColor = Renkler.kPasifMetin;
        break;
    }

    return Chip(
      label: Text(text, style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 12)),
      backgroundColor: chipColor,
      padding: EdgeInsets.symmetric(horizontal: 4),
      side: BorderSide.none,
    );
  }
}