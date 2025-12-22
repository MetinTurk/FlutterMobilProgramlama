import 'package:cloud_firestore/cloud_firestore.dart';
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
  final DateFormat _tarihFormatlayici = DateFormat('d MMMM y', 'tr_TR');

  // Firestore üzerinde randevu durumunu güncelleme (Onay/Red)
  Future<void> _randevuDurumGuncelle(String docId, String yeniDurum) async {
    await FirebaseFirestore.instance
        .collection('randevular')
        .doc(docId)
        .update({'durum': yeniDurum});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Renkler.kAcikGri,
      appBar: AppBar(
        title: Text("Randevular", style: TextStyle(color: Renkler.kAntrasit, fontWeight: FontWeight.bold)),
        backgroundColor: Renkler.kAcikGri,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          _buildSegmentControl(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('randevular')
                  .orderBy('tarih', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildBosListeKarti();
                }

                final tumRandevular = snapshot.data!.docs.map((doc) {
                  return Randevu.fromMap(doc.data() as Map<String, dynamic>, doc.id);
                }).toList();

                List<Randevu> gosterilecekler;
                final now = DateTime.now();

                if (_seciliSegment == 0) {
                  // Gelecek Randevular
                  gosterilecekler = tumRandevular.where((r) => r.tarih.isAfter(now)).toList();
                } else {
                  // Geçmiş Randevular
                  gosterilecekler = tumRandevular.where((r) => r.tarih.isBefore(now)).toList();
                }

                if (gosterilecekler.isEmpty) return _buildBosListeKarti();

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: gosterilecekler.length,
                  itemBuilder: (context, index) {
                    return _buildRandevuKarti(gosterilecekler[index]);
                  },
                );
              },
            ),
          ),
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
            setState(() {
              _seciliSegment = newValue;
            });
          }
        },
        children: {
          0: Padding(
              padding: EdgeInsets.all(10),
              child: Text("Gelecek", style: TextStyle(color: _seciliSegment == 0 ? Colors.white : Renkler.kAntrasit))
          ),
          1: Padding(
              padding: EdgeInsets.all(10),
              child: Text("Geçmiş", style: TextStyle(color: _seciliSegment == 1 ? Colors.white : Renkler.kAntrasit))
          ),
        },
      ),
    );
  }

  // --- DOKTOR İÇİN BOŞ LİSTE GÖRÜNÜMÜ ---
  Widget _buildBosListeKarti() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy_outlined,
            size: 80,
            color: Renkler.kPasifMetin.withOpacity(0.4),
          ),
          SizedBox(height: 16),
          Text(
            _seciliSegment == 0
                ? "Şu an bekleyen veya gelecek\nbir randevu bulunmuyor."
                : "Geçmişe ait herhangi bir\nrandevu kaydı bulunmuyor.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              color: Renkler.kPasifMetin,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRandevuKarti(Randevu randevu) {
    RandevuDurum durumEnum = stringToEnum(randevu.durum);

    return Card(
      color: Colors.white,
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
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                _buildDurumChip(durumEnum),
              ],
            ),
            Divider(height: 24),
            Text("Hasta: ${randevu.hastaAdSoyad}", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            SizedBox(height: 4),
            Text("Hizmet: ${randevu.hizmetAdi}", style: TextStyle(color: Renkler.kPasifMetin)),

            if (durumEnum == RandevuDurum.Beklemede)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _randevuDurumGuncelle(randevu.id!, 'IptalEdildi'),
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: BorderSide(color: Colors.red)),
                        child: Text("Reddet"),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _randevuDurumGuncelle(randevu.id!, 'Onaylandi'),
                        style: ElevatedButton.styleFrom(backgroundColor: Renkler.kYesilRenk, foregroundColor: Colors.white),
                        child: Text("Onayla"),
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

  Widget _buildDurumChip(RandevuDurum durum) {
    String text;
    Color color;
    switch (durum) {
      case RandevuDurum.Onaylandi: text = "ONAYLANDI"; color = Renkler.kYesilRenk; break;
      case RandevuDurum.Beklemede: text = "BEKLEMEDE"; color = Renkler.kAcikMavi; break;
      case RandevuDurum.IptalEdildi: text = "İPTAL"; color = Colors.red; break;
      default: text = "GEÇMİŞ"; color = Colors.grey;
    }
    return Chip(
      label: Text(text, style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
      backgroundColor: color,
      side: BorderSide.none,
      padding: EdgeInsets.zero,
    );
  }
}