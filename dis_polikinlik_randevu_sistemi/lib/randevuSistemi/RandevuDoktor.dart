import 'package:cloud_firestore/cloud_firestore.dart'; // Firebase eklendi
import 'package:flutter/material.dart';
import '../styleClasslar.dart';
import '../Hastalar.dart';
import '../Doktor.dart';
import 'RandevuVeriModelleri.dart';
import 'RandevuTarih.dart';

class RandevuDoktor extends StatefulWidget {
  final Hizmet secilenHizmet;
  final Hasta hasta;

  const RandevuDoktor({
    Key? key,
    required this.secilenHizmet,
    required this.hasta,
  }) : super(key: key);

  @override
  _RandevuDoktorState createState() => _RandevuDoktorState();
}

class _RandevuDoktorState extends State<RandevuDoktor> {
  // Seçilen doktoru tutmak için
  Doktor? _secilenDoktor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Renkler.kAcikGri,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Renkler.kAntrasit),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Randevu Al", style: TextStyle(color: Renkler.kAntrasit, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            // --- FIREBASE BAĞLANTISI ---
            child: StreamBuilder<QuerySnapshot>(
              // Koleksiyon adının Firestore'da 'Doktorlar' (büyük/küçük harf duyarlı) olduğundan emin ol
              stream: FirebaseFirestore.instance.collection('Doktorlar').snapshots(),
              builder: (context, snapshot) {
                // 1. Yükleniyor durumu
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                // 2. Hata durumu
                if (snapshot.hasError) {
                  return Center(child: Text("Bir hata oluştu: ${snapshot.error}"));
                }

                // 3. Veri yoksa
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text("Kayıtlı doktor bulunamadı."));
                }

                // 4. Verileri Doktor Listesine Çevir
                final doktorlarListesi = snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  // Firestore verisini Doktor nesnesine çeviriyoruz
                  // Eğer Doktor class'ında fromMap varsa onu kullanabilirsin: Doktor.fromMap(data, doc.id)
                  // Yoksa manuel olarak böyle oluşturuyoruz:
                  return Doktor(
                    id: doc.id, // Firestore belge ID'si
                    ad: data['ad'] ?? 'İsimsiz Doktor',
                    uzmanlik: data['uzmanlik'] ?? 'Uzmanlık Belirtilmemiş',
                    fotoUrl: data['fotoUrl'] ?? 'https://placehold.co/100x100/png?text=Dr', // Varsayılan resim
                    tcKimlik: data['tcKimlik'] ?? '',
                    email: data['email'] ?? '',
                  );
                }).toList();

                return ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: doktorlarListesi.length,
                  itemBuilder: (context, index) {
                    final doktor = doktorlarListesi[index];
                    // Seçim kontrolünü ID üzerinden yapıyoruz
                    final isSelected = _secilenDoktor?.id == doktor.id;

                    return _buildDoktorKarti(doktor, isSelected);
                  },
                );
              },
            ),
          ),
          _buildNextButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Adım 2/3: Doktor Seçimi", style: TextStyle(color: Renkler.kKoyuMavi, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text("Tedavinizi kimin yapmasını istersiniz?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Renkler.kAntrasit)),
        ],
      ),
    );
  }

  Widget _buildDoktorKarti(Doktor doktor, bool isSelected) {
    return Card(
      elevation: isSelected ? 4 : 1,
      color: isSelected ? Colors.blue[50] : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isSelected ? Renkler.kKoyuMavi : Colors.transparent, width: 2),
      ),
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          setState(() {
            _secilenDoktor = doktor;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                // Resim URL'si boş veya hatalıysa çökmemesi için basit kontrol
                backgroundImage: (doktor.fotoUrl.isNotEmpty)
                    ? NetworkImage(doktor.fotoUrl)
                    : null,
                backgroundColor: Renkler.kAcikMavi,
                child: (doktor.fotoUrl.isEmpty)
                    ? Icon(Icons.person, color: Colors.white)
                    : null,
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doktor.ad, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(doktor.uzmanlik, style: TextStyle(color: Renkler.kPasifMetin, fontSize: 13)),
                  ],
                ),
              ),
              if (isSelected) Icon(Icons.check_circle, color: Renkler.kKoyuMavi),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    bool isActive = _secilenDoktor != null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isActive ? Renkler.kKoyuMavi : Renkler.kOrtaGri,
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
        child: Text("Devam Et", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}