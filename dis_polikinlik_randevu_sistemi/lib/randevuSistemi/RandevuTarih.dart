import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../Doktor.dart';
import '../Hastalar.dart';
import '../styleClasslar.dart';
import 'RandevuOnay.dart';
import 'RandevuVeriModelleri.dart';

class RandevuTarih extends StatefulWidget {
  final Hizmet secilenHizmet;
  final Doktor secilenDoktor;
  final Hasta hasta;

  const RandevuTarih(
      {Key? key, required this.secilenHizmet, required this.secilenDoktor ,required this.hasta})
      : super(key: key);

  @override
  _RandevuTarihState createState() => _RandevuTarihState();
}

class _RandevuTarihState extends State<RandevuTarih> {
  DateTime? _secilenGun;
  String? _secilenSaat;
  DateTime _odaklanilanGun = DateTime.now();

  final List<String> _musaitSaatler = [
    "10:00", "10:30", "11:00", "11:30", "14:00", "14:30", "15:00",
    "15:30", "16:00", "16:30",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Renkler.kAcikGri,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepHeader(
              "Adım 3/3: Tarih & Saat Seçimi",
              "Lütfen randevu almak istediğiniz tarih ve saati seçiniz.",
            ),
            _buildTableCalendar(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Text(
                _secilenGun == null
                    ? "Lütfen bir tarih seçin"
                    : "${_secilenGun!.day} ${_ayGetir(_secilenGun!.month)} Müsait Saatler",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Renkler.kAntrasit),
              ),
            ),
            _buildMusaitSaatlerGrid(),
            _buildNextButton(context),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTableCalendar() {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 20),
      elevation: 2,
      color: Colors.green[100],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TableCalendar(
          locale: 'tr_TR',
          focusedDay: _odaklanilanGun,
          firstDay: DateTime.now(),
          lastDay: DateTime.now().add(Duration(days: 60)),
          calendarFormat: CalendarFormat.month,
          selectedDayPredicate: (day) => isSameDay(_secilenGun, day),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _secilenGun = selectedDay;
              _odaklanilanGun = focusedDay;
              _secilenSaat = null;
            });
          },
          calendarStyle: CalendarStyle(
            todayDecoration: BoxDecoration(
              color: Renkler.kAcikMavi.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            selectedDecoration: BoxDecoration(
              color: Renkler.kYesilRenk,
              shape: BoxShape.circle,
            ),
          ),
          headerStyle: HeaderStyle(
            titleCentered: true,
            formatButtonVisible: false,
          ),
        ),
      ),
    );
  }

  Widget _buildMusaitSaatlerGrid() {
    if (_secilenGun == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text("Tarih seçildiğinde saatler burada görünecek.",
              style: TextStyle(color: Renkler.kPasifMetin)),
        ),
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('randevular')
          .where('doktor_id', isEqualTo: widget.secilenDoktor.id)
          .where('tarih', isEqualTo: Timestamp.fromDate(_secilenGun!))
          .where('durum', isNotEqualTo: 'IptalEdildi')
          .snapshots(),
      builder: (context, snapshot) {
        // 1. HATA DURUMU: İndeks hatası varsa burada kırmızı yazıyla link uyarısı çıkar
        if (snapshot.hasError) {
          print("Firestore Hatası: ${snapshot.error}"); // Terminale detayı basar
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                "Hata: İndeks oluşturulması gerekiyor. Terminaldeki linke tıklayın.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red[700], fontSize: 13),
              ),
            ),
          );
        }

        // 2. YÜKLENİYOR DURUMU
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // 3. DOLU SAATLERİ AYIKLAMA
        // Seçilen doktor ve tarihteki mevcut randevuların saatlerini alıyoruz
        List<String> doluSaatler = [];
        if (snapshot.hasData) {
          doluSaatler = snapshot.data!.docs.map((doc) => doc['saat'] as String).toList();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Wrap(
            spacing: 12.0,
            runSpacing: 12.0,
            children: _musaitSaatler.map((saat) {
              final bool isDolu = doluSaatler.contains(saat);
              final bool isSelected = _secilenSaat == saat;

              return SizedBox(
                width: (MediaQuery.of(context).size.width - 64) / 3, // 3 sütunlu düzen
                child: ElevatedButton(
                  // Saat doluysa buton pasif (null) olur
                  onPressed: isDolu ? null : () {
                    setState(() {
                      _secilenSaat = saat;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: isDolu ? Colors.grey[300] : (isSelected ? Renkler.kYesilRenk : Colors.white),
                      foregroundColor: isDolu ? Colors.grey[600] : (isSelected ? Colors.white : Renkler.kKoyuMavi),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      side: BorderSide(color: isSelected ? Colors.transparent : Renkler.kOrtaGri)
                  ),
                  child: Text(isDolu ? "DOLU" : saat, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildNextButton(BuildContext context) {
    bool isActive = _secilenGun != null && _secilenSaat != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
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
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => RandevuOnay(
                secilenHizmet: widget.secilenHizmet,
                secilenDoktor: widget.secilenDoktor,
                secilenGun: _secilenGun!,
                secilenSaat: _secilenSaat!,
                hasta: widget.hasta,
              ),
            ),
                (route) => route.isFirst,
          );


        }
            : null,
        child: Text(
          "Randevuyu Onayla",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  String _ayGetir(int month) {
    const aylar = [
      "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran",
      "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"
    ];
    return aylar[month - 1];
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
}