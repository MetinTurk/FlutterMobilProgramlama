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

  void _receteGoruntule(String randevuId) async {
    // Firestore'dan bu randevuya ait reçeteyi sorguluyoruz
    var snap = await FirebaseFirestore.instance
        .collection('receteler')
        .where('randevu_id', isEqualTo: randevuId)
        .get();

    if (snap.docs.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Bu randevuya ait reçete henüz sisteme işlenmemiş."))
        );
      }
      return;
    }

    // Gelen veriyi Recete modeline çeviriyoruz
    Recete recete = Recete.fromMap(snap.docs.first.data() as Map<String, dynamic>, snap.docs.first.id);

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Row(
            children: [
              Icon(Icons.description_outlined, color: Renkler.kKoyuMavi),
              const SizedBox(width: 10),
              const Text("Reçete Detayı"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _receteBilgiSatiri("Reçete No:", recete.receteNo),
              _receteBilgiSatiri("Tarih:", _tarihFormatlayici.format(recete.tarih)),
              _receteBilgiSatiri("Doktor:", recete.doktorAdi),
              const Divider(height: 25),
              const Text("İlaçlar ve Notlar:", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Renkler.kAcikGri,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(recete.ilaclarVeNotlar, style: const TextStyle(fontStyle: FontStyle.italic)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Kapat"),
            ),
          ],
        ),
      );
    }
  }

// Yardımcı widget
  Widget _receteBilgiSatiri(String baslik, String deger) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black, fontSize: 14),
          children: [
            TextSpan(text: "$baslik ", style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: deger),
          ],
        ),
      ),
    );
  }

  // Randevu İptal Etme (Firestore Güncelleme)
  void _randevuIptalEt(String docId) async {
    await FirebaseFirestore.instance
        .collection('randevular')
        .doc(docId)
        .update({'durum': 'IptalEdildi'});
  }
/*
  void _receteGoruntule(String randevuId) async {
    var snap = await FirebaseFirestore.instance
        .collection('receteler')
        .where('randevu_id', isEqualTo: randevuId)
        .get();

    if (snap.docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Bu randevuya ait reçete bulunamadı.")));
      return;
    }

    Recete recete = Recete.fromMap(snap.docs.first.data(), snap.docs.first.id);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Reçete Bilgileri", style: TextStyle(color: Renkler.kKoyuMavi, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("No: ${recete.receteNo}", style: TextStyle(fontWeight: FontWeight.bold)),
            Text("Tarih: ${_tarihFormatlayici.format(recete.tarih)}"),
            Text("Doktor: ${recete.doktorAdi}"),
            Divider(),
            Text("İlaçlar ve Notlar:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(recete.ilaclarVeNotlar),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text("Kapat"))],
      ),
    );
  }
  */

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
                  .where('hasta_id', isEqualTo: currentUid)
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

                // 1. ADIM: Verileri çekip Randevu objesine çeviriyoruz
                final tumRandevular = snapshot.data!.docs.map((doc) {
                  return Randevu.fromMap(doc.data() as Map<String, dynamic>, doc.id);
                }).toList();

                // 2. ADIM: Tarih + Saat birleştirip tam zamanı hesaplayan yardımcı fonksiyon
                // Bu sayede "Bugün 10:30" ile "Şu an"ı doğru kıyaslarız.
                DateTime randevuTamZamani(Randevu r) {
                  try {
                    // Saat stringini (örn: "10:30") parçalıyoruz
                    var saatParcalari = r.saat.split(':');
                    int saat = int.parse(saatParcalari[0]);
                    int dakika = int.parse(saatParcalari[1]);

                    // Tarihin üzerine saati ekliyoruz
                    return DateTime(r.tarih.year, r.tarih.month, r.tarih.day, saat, dakika);
                  } catch (e) {
                    // Eğer saat formatında hata varsa sadece tarihi al
                    return r.tarih;
                  }
                }

                // 3. ADIM: Sıralama (Yeniden eskiye doğru, saati de dikkate alarak)
                tumRandevular.sort((a, b) {
                  return randevuTamZamani(b).compareTo(randevuTamZamani(a));
                });

                // 4. ADIM: Filtreleme Mantığı (Gelecek vs Geçmiş)
                List<Randevu> gosterilecekler;
                final now = DateTime.now();

                if (_seciliSegment == 0) {
                  // --- GELECEK RANDEVULAR ---
                  // Randevunun tam zamanı şu andan SONRA ise
                  // VEYA Durumu özellikle iptal/geçmiş yapılmadıysa
                  gosterilecekler = tumRandevular.where((r) {
                    DateTime tamZaman = randevuTamZamani(r);
                    return tamZaman.isAfter(now) &&
                        r.durum != 'IptalEdildi' &&
                        r.durum != 'Gecmis';
                  }).toList();
                } else {
                  // --- GEÇMİŞ RANDEVULAR ---
                  // Randevunun tam zamanı şu andan ÖNCE ise
                  // VEYA Durumu İptal/Geçmiş ise
                  gosterilecekler = tumRandevular.where((r) {
                    DateTime tamZaman = randevuTamZamani(r);
                    return tamZaman.isBefore(now) ||
                        r.durum == 'IptalEdildi' ||
                        r.durum == 'Gecmis';
                  }).toList();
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
      automaticallyImplyLeading: false,
      backgroundColor: Renkler.kAcikGri,
      elevation: 0,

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
            // --- ÜST KISIM (Tarih ve Not Butonu) ---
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

            // --- ALT KISIM (Durum Çipi ve İptal Butonu) ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDurumChip(durumEnum),

                // İptal butonu sadece Gelecek Randevulardaysa ve Beklemede/Onaylandı ise görünsün
                if ((durumEnum == RandevuDurum.Beklemede || durumEnum == RandevuDurum.Onaylandi) && _seciliSegment == 0)
                  TextButton(
                    onPressed: randevu.id != null ? () => _randevuIptalEt(randevu.id!) : null,
                    child: Text("İptal Et", style: TextStyle(color: Colors.red)),
                  ),
              ],
            ), // <--- ROW BURADA BİTİYOR

            // --- REÇETE BUTONU (Row'un DIŞINDA, Column'un İÇİNDE olmalı) ---
            if (durumEnum == RandevuDurum.Gecmis)
              Padding(
                padding: const EdgeInsets.only(top: 12.0), // Biraz üst boşluk
                child: SizedBox(
                  width: double.infinity, // Artık hata vermez, çünkü Column içinde
                  child: OutlinedButton.icon(
                    onPressed: randevu.id != null ? () => _receteGoruntule(randevu.id!) : null,
                    icon: const Icon(Icons.receipt_long),
                    label: const Text("Reçeteyi Görüntüle"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Renkler.kKoyuMavi,
                      side: BorderSide(color: Renkler.kKoyuMavi),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ),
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

