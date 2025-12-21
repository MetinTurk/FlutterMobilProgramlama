import 'package:flutter/material.dart';
import '../hastaAnasayfa/HastaAnasayfaBottomNavigation.dart';
import '../styleClasslar.dart';
import '../randevuSistemi/RandevuVeriModelleri.dart';
import 'package:intl/intl.dart';
import '../Hastalar.dart';

class RandevuSayfasi extends StatefulWidget {
  const RandevuSayfasi({Key? key, this.hasta}) : super(key: key);

  final Hastalar? hasta;

  @override
  _RandevuSayfasiState createState() => _RandevuSayfasiState();
}

class _RandevuSayfasiState extends State<RandevuSayfasi> {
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
            .where((r) =>
        r.tarih.isAfter(DateTime.now()) &&
            r.durum != RandevuDurum.IptalEdildi)
            .toList();
      } else {
        _gosterilecekRandevular = mockRandevular
            .where((r) =>
        r.tarih.isBefore(DateTime.now()) ||
            r.durum == RandevuDurum.IptalEdildi)
            .toList();
      }
    });
  }

  void _notEklePopupAc(Randevu randevu) {
    TextEditingController notController = TextEditingController(text: randevu.not);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Row(
            children: [
              Icon(Icons.note_add_outlined, color: Renkler.kKoyuMavi),
              SizedBox(width: 10),
              Text("Randevu Notu Ekle", style: TextStyle(color: Renkler.kAntrasit, fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Bu randevu için özel bir açıklama veya hatırlatma ekleyebilirsiniz.",
                style: TextStyle(color: Renkler.kPasifMetin, fontSize: 13),
              ),
              SizedBox(height: 15),
              TextField(
                controller: notController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "Örn: Ağrım sağ tarafta...",
                  filled: true,
                  fillColor: Renkler.kAcikGri.withOpacity(0.5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("İptal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Renkler.kKoyuMavi,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                setState(() {
                  print("Not Eklendi: ${notController.text}");
                });
                Navigator.of(context).pop();

                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Notunuz başarıyla kaydedildi!"),
                      backgroundColor: Renkler.kYesilRenk,
                      duration: Duration(seconds: 2),
                    )
                );
              },
              child: Text("Kaydet", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Renkler.kAcikGri,
      appBar: _buildAppBar(context),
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

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Renkler.kAcikGri,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new, color: Renkler.kAntrasit),
        onPressed: () {
          if (widget.hasta != null) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                  builder: (context) =>
                      Hastaanasayfabottomnavigation(hasta: widget.hasta!)),
                  (route) => false,
            );
          } else {
            Navigator.of(context).pop();
          }
        },
      ),
      title: Text(
        "Randevularım",
        style: TextStyle(color: Renkler.kAntrasit, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSegmentControl() {
    return Container(
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildSegmentButton("Gelecek Randevular", 0),
          _buildSegmentButton("Geçmiş Randevular", 1),
        ],
      ),
    );
  }

  Widget _buildSegmentButton(String text, int index) {
    bool isSelected = _seciliSegment == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _filtreleListeyi(index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Renkler.kKoyuMavi : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                  color: isSelected ? Colors.white : Renkler.kAntrasit,
                  fontWeight: FontWeight.w600,
                  fontSize: 13
              ),
            ),
          ),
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
            Icon(Icons.calendar_today_outlined,
                size: 60, color: Renkler.kPasifMetin),
            SizedBox(height: 16),
            Text(
              _seciliSegment == 0
                  ? "Gelecek randevunuz bulunmuyor."
                  : "Geçmiş randevunuz bulunmuyor.",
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
                if (_seciliSegment == 0)
                  IconButton(
                    icon: Icon(Icons.edit_note, color: Renkler.kKoyuMavi),
                    tooltip: "Açıklama Ekle",
                    onPressed: () {
                      _notEklePopupAc(randevu);
                    },
                  ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              randevu.doktor.ad,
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

            /* if (randevu.not != null && randevu.not!.isNotEmpty) ...[
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.all(8),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.withOpacity(0.3))
                ),
                child: Text(
                  "Not: ${randevu.not}",
                  style: TextStyle(color: Colors.brown, fontSize: 13),
                ),
              ),
            ],
            */

            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDurumChip(randevu.durum),
                if (randevu.durum == RandevuDurum.Beklemede ||
                    randevu.durum == RandevuDurum.Onaylandi)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        mockRandevular.remove(randevu);
                        _filtreleListeyi(_seciliSegment);
                      });
                    },
                    child: Text("İptal Et",
                      style: TextStyle(
                          color: Colors.red[700], fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            )
          ],
        ),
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
      label: Text(text,
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
      backgroundColor: chipColor,
      padding: EdgeInsets.symmetric(horizontal: 8),
      side: BorderSide.none,
    );
  }
}
