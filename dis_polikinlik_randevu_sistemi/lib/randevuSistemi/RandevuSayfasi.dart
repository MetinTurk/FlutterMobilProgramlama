import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../hastaAnasayfa/HastaAnasayfaBottomNavigation.dart';
import '../styleClasslar.dart';
import '../randevuSistemi/RandevuVeriModelleri.dart';
import 'package:intl/intl.dart';
import '../Hastalar.dart';

class RandevuSayfasi extends StatefulWidget {
  const RandevuSayfasi({Key? key, this.hasta}) : super(key: key);

  final Hasta? hasta;

  @override
  _RandevuSayfasiState createState() => _RandevuSayfasiState();
}

class _RandevuSayfasiState extends State<RandevuSayfasi> {
  int _seciliSegment = 0;
  final DateFormat _tarihFormatlayici = DateFormat('d MMMM y', 'tr_TR');

  // Not Ekleme Pop-up (Firestore Güncelleme)
  void _notEklePopupAc(Randevu randevu) {
    TextEditingController notController = TextEditingController(text: randevu.not);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text("Randevu Notu Ekle", style: TextStyle(color: Renkler.kAntrasit)),
          content: TextField(
            controller: notController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: "Örn: Ağrım sağ tarafta...",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("İptal"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Renkler.kKoyuMavi),
              onPressed: () async {
                // Notu Firestore'a kaydet
                await FirebaseFirestore.instance
                    .collection('randevular')
                    .doc(randevu.id)
                    .update({'not': notController.text});

                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Not kaydedildi!"), backgroundColor: Renkler.kYesilRenk));
              },
              child: Text("Kaydet", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // Randevu İptal Etme (Firestore Güncelleme)
  void _randevuIptalEt(String docId) async {
    await FirebaseFirestore.instance
        .collection('randevular')
        .doc(docId)
        .update({'durum': 'IptalEdildi'});
  }

  @override
  Widget build(BuildContext context) {
    String currentUid = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      backgroundColor: Renkler.kAcikGri,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          _buildSegmentControl(),
          // --- STREAM BUILDER (CANLI VERİ) ---
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('randevular')
                  .where('hasta_id', isEqualTo: currentUid) // Sadece bu hastanınkiler
              // .orderBy('tarih', descending: true) <-- BU SATIRI KALDIRDIK (Index Hatası Çözümü)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Bir hata oluştu: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildBosListeKarti();
                }

                // Verileri çekip Randevu objesine çeviriyoruz
                final tumRandevular = snapshot.data!.docs.map((doc) {
                  return Randevu.fromMap(doc.data() as Map<String, dynamic>, doc.id);
                }).toList();

                // --- SIRALAMAYI BURADA YAPIYORUZ ---
                // Yeniden eskiye doğru sırala (Descending)
                tumRandevular.sort((a, b) => b.tarih.compareTo(a.tarih));

                // Segment Filtreleme (Gelecek / Geçmiş)
                List<Randevu> gosterilecekler;
                final now = DateTime.now();

                if (_seciliSegment == 0) {
                  // Gelecek
                  gosterilecekler = tumRandevular.where((r) =>
                  r.tarih.isAfter(now) && r.durum != 'IptalEdildi'
                  ).toList();
                } else {
                  // Geçmiş
                  gosterilecekler = tumRandevular.where((r) =>
                  r.tarih.isBefore(now) || r.durum == 'IptalEdildi'
                  ).toList();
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

  // ... (Geri kalan AppBar ve SegmentControl kodların aynı kalacak)
  // Sadece buildRandevuKarti içinde ufak değişiklikler:

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text("Randevularım", style: TextStyle(color: Renkler.kAntrasit)),
      backgroundColor: Renkler.kAcikGri,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios, color: Renkler.kAntrasit),
        onPressed: () => Navigator.pop(context),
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
        onTap: () {
          setState(() {
            _seciliSegment = index;
          });
        },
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
    RandevuDurum durumEnum = stringToEnum(randevu.durum); // String -> Enum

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
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Renkler.kAntrasit),
                ),
                if (_seciliSegment == 0)
                  IconButton(
                    icon: Icon(Icons.edit_note, color: Renkler.kKoyuMavi),
                    onPressed: () => _notEklePopupAc(randevu),
                  ),
              ],
            ),
            SizedBox(height: 8),
            Text(randevu.doktorAdi, style: TextStyle(fontWeight: FontWeight.w600)),
            Text("Hizmet: ${randevu.hizmetAdi}", style: TextStyle(color: Renkler.kPasifMetin)),

            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDurumChip(durumEnum),
                if ((durumEnum == RandevuDurum.Beklemede || durumEnum == RandevuDurum.Onaylandi) && _seciliSegment == 0)
                  TextButton(
                    onPressed: () => _randevuIptalEt(randevu.id!), // Firestore ID gönderiyoruz
                    child: Text("İptal Et", style: TextStyle(color: Colors.red)),
                  ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // _buildDurumChip aynı kalabilir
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