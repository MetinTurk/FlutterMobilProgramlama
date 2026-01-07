import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../styleClasslar.dart';
import '../randevuSistemi/RandevuVeriModelleri.dart'; // Randevu ve Recete modelleri burada
import '../Doktor.dart'; // Doktor modeli burada
import 'package:intl/intl.dart';

class Doktorrandevular extends StatefulWidget {
  // GİRİŞ YAPAN DOKTORU ARTIK BURAYA ALIYORUZ
  final Doktor doktor;

  const Doktorrandevular({Key? key, required this.doktor}) : super(key: key);

  @override
  _DoktorrandevularState createState() => _DoktorrandevularState();
}

class _DoktorrandevularState extends State<Doktorrandevular> {
  int _seciliSegment = 0;
  final DateFormat _tarihFormatlayici = DateFormat('d MMMM y', 'tr_TR');

  // Randevu durumu güncelleme
  Future<void> _randevuDurumGuncelle(String docId, String yeniDurum) async {
    await FirebaseFirestore.instance
        .collection('randevular')
        .doc(docId)
        .update({'durum': yeniDurum});
  }

  // Reçete Yazma Popup'ı
  void _receteYazPopupAc(Randevu randevu) {
    TextEditingController receteController = TextEditingController();
    String yeniReceteNo = "R-${DateTime.now().millisecondsSinceEpoch}";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Reçete Yaz (No: $yeniReceteNo)"),
        content: TextField(
          controller: receteController,
          maxLines: 4,
          decoration: InputDecoration(
              hintText: "İlaçlar ve kullanım talimatları...",
              border: OutlineInputBorder()
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("İptal")
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Renkler.kYesilRenk),
            onPressed: () async {
              // Recete modeline uygun map oluşturuyoruz
              // Senin Recete.toMap() fonksiyonunla uyumlu
              await FirebaseFirestore.instance.collection('receteler').add({
                'randevu_id': randevu.id,
                'hasta_id': randevu.hastaId,
                'hasta_ad_soyad': randevu.hastaAdSoyad,
                'doktor_id': randevu.doktorId,
                'doktor_adi': randevu.doktorAdi,
                'recete_no': yeniReceteNo,
                'tarih': Timestamp.now(),
                'ilaclar_ve_notlar': receteController.text,
              });

              // Randevuyu 'Gecmis' yap
              await _randevuDurumGuncelle(randevu.id!, 'Gecmis');

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Randevu tamamlandı ve reçete oluşturuldu."))
              );
            },
            child: Text("Tamamla ve Kaydet", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Renkler.kAcikGri,
      appBar: AppBar(
        title: Text("Randevularım", style: TextStyle(color: Renkler.kAntrasit, fontWeight: FontWeight.bold)),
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
              // --- KRİTİK DÜZELTME BURADA ---
              // Senin RandevuVeriModelleri.dart dosyan 'doktor_id' olarak kaydediyor.
              // Biz de burada 'doktor_id' anahtarına göre filtreliyoruz.
                  .where('doktor_id', isEqualTo: widget.doktor.id)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildBosListeKarti();
                }

                // Verileri Modele Çevir
                final tumRandevular = snapshot.data!.docs.map((doc) {
                  return Randevu.fromMap(doc.data() as Map<String, dynamic>, doc.id);
                }).toList();

                // Tarih Sıralama Yardımcısı
                DateTime randevuTamZamani(Randevu r) {
                  try {
                    var saatParcalari = r.saat.split(':');
                    return DateTime(
                        r.tarih.year,
                        r.tarih.month,
                        r.tarih.day,
                        int.parse(saatParcalari[0]),
                        int.parse(saatParcalari[1])
                    );
                  } catch (e) {
                    return r.tarih;
                  }
                }

                // Sıralama
                tumRandevular.sort((a, b) {
                  return randevuTamZamani(a).compareTo(randevuTamZamani(b));
                });

                List<Randevu> gosterilecekler;
                final now = DateTime.now();

                // Filtreleme (Gelecek / Geçmiş)
                if (_seciliSegment == 0) {
                  // GELECEK
                  gosterilecekler = tumRandevular.where((r) {
                    DateTime tamZaman = randevuTamZamani(r);
                    return tamZaman.isAfter(now) &&
                        r.durum != 'IptalEdildi' &&
                        r.durum != 'Gecmis';
                  }).toList();
                } else {
                  // GEÇMİŞ
                  gosterilecekler = tumRandevular.where((r) {
                    DateTime tamZaman = randevuTamZamani(r);
                    return tamZaman.isBefore(now) ||
                        r.durum == 'IptalEdildi' ||
                        r.durum == 'Gecmis';
                  }).toList();
                  gosterilecekler = gosterilecekler.reversed.toList();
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

            if (durumEnum == RandevuDurum.Onaylandi)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _receteYazPopupAc(randevu),
                    icon: Icon(Icons.assignment_turned_in_outlined),
                    label: Text("Randevuyu Tamamla & Reçete Yaz"),
                    style: ElevatedButton.styleFrom(backgroundColor: Renkler.kKoyuMavi, foregroundColor: Colors.white),
                  ),
                ),
              ),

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