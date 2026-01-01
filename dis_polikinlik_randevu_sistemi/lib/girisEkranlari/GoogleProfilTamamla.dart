import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../service/auth_service.dart';
import '../styleClasslar.dart'; // Renkler sınıfı için
import '../Hastalar.dart';      // Hasta modeli için
import '../hastaAnasayfa/HastaAnasayfaBottomNavigation.dart';

class GoogleProfilTamamla extends StatefulWidget {
  final String ad;
  final String email;
  final String uid;

  const GoogleProfilTamamla({
    super.key,
    required this.ad,
    required this.email,
    required this.uid,
  });

  @override
  State<GoogleProfilTamamla> createState() => _GoogleProfilTamamlaState();
}

class _GoogleProfilTamamlaState extends State<GoogleProfilTamamla> {
  // Google'dan gelen ad bilgisini ve e-postayı kontrol etmek için controllerlar
  late TextEditingController _adController;
  late TextEditingController _emailController;
  final _soyadController = TextEditingController();

  bool _cinsiyetKadin = true;
  DateTime? _secilenTarih;
  bool _isLoading = false;

  final AuthService _authService = AuthService();
  final DateFormat _tarihFormatlayici = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    // Google'dan gelen verileri TextField'lara atıyoruz
    _adController = TextEditingController(text: widget.ad);
    _emailController = TextEditingController(text: widget.email);
  }

  // --- KAYDI TAMAMLA FONKSİYONU ---
  Future<void> _kaydiTamamla() async {
    if (_soyadController.text.isEmpty || _secilenTarih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen eksik alanları doldurun.")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // DEĞİŞİKLİK BURADA: registerPatient yerine saveGoogleUserToFirestore kullanıyoruz
      await _authService.saveGoogleUserToFirestore(
        uid: widget.uid, // Google'dan gelen UID
        ad: widget.ad,
        soyad: _soyadController.text.trim(),
        email: widget.email,
        cinsiyet: _cinsiyetKadin ? "Kadın" : "Erkek",
        dogumTarihi: _tarihFormatlayici.format(_secilenTarih!),
      );

      // Kayıt bitince nesneyi oluştur ve anasayfaya yönlendir
      Hasta yeniHasta = Hasta(
        id: widget.uid,
        ad: widget.ad,
        soyad: _soyadController.text.trim(),
        email: widget.email,
        adres: "Henüz girilmedi",
        cinsiyet: _cinsiyetKadin ? "Kadın" : "Erkek",
        dogumTarihi: _tarihFormatlayici.format(_secilenTarih!),
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Hastaanasayfabottomnavigation(hasta: yeniHasta)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    var ekranBilgisi = MediaQuery.of(context);
    final double ekranYuksekligi = ekranBilgisi.size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Bilgileri Tamamla", style: TextStyle(color: Renkler.kAntrasit, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Renkler.kAntrasit),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          // AppBar yüksekliğini çıkararak ekranı tam kaplamasını sağlıyoruz
          height: ekranYuksekligi - (AppBar().preferredSize.height + ekranBilgisi.padding.top),
          padding: const EdgeInsets.all(20.0),
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("girisEkraniResimler/arkaplan2.png"),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Icon(Icons.account_circle, size: 80, color: Renkler.kKoyuMavi),
              const SizedBox(height: 15),
              Text(
                "Hoş geldin ${widget.ad}!",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Renkler.kAntrasit),
              ),
              const SizedBox(height: 5),
              Text(
                "Profilini oluşturmak için son birkaç adım kaldı.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Renkler.kPasifMetin, fontSize: 14),
              ),
              const SizedBox(height: 30),

              // --- FORM ALANLARI ---
              _buildTextField(_adController, "Adınız", enabled: false), // Ad değiştirilemez
              const SizedBox(height: 12),
              _buildTextField(_emailController, "E-posta", enabled: false), // E-posta değiştirilemez
              const SizedBox(height: 12),
              _buildTextField(_soyadController, "Soyadınız"),
              const SizedBox(height: 12),
              _buildCinsiyetSwitch(),
              const SizedBox(height: 12),
              _buildTarihSecici(context),

              const Spacer(), // Butonu en aşağıya itmek için

              // --- KAYDI TAMAMLA BUTONU ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _kaydiTamamla,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Renkler.kKoyuMavi,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "Kaydı Tamamla",
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // --- YARDIMCI WIDGETLAR (Kayıt ol sayfasından uyarlandı) ---

  Widget _buildTextField(TextEditingController controller, String hintText, {bool enabled = true}) {
    return Material(
      elevation: 5,
      borderRadius: BorderRadius.circular(12),
      shadowColor: Colors.black12,
      child: TextField(
        controller: controller,
        enabled: enabled,
        decoration: InputDecoration(
          hintText: hintText,
          filled: true,
          fillColor: enabled ? Renkler.kAcikGri.withOpacity(0.9) : Colors.grey[200],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          prefixIcon: Icon(hintText.contains("Ad") ? Icons.person_outline : Icons.email_outlined, color: Renkler.kPasifMetin),
        ),
      ),
    );
  }

  Widget _buildCinsiyetSwitch() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: Renkler.kAcikGri.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Cinsiyetiniz:", style: TextStyle(color: Renkler.kPasifMetin, fontSize: 16)),
          Row(
            children: [
              Text(
                _cinsiyetKadin ? "Kadın" : "Erkek",
                style: TextStyle(color: Renkler.kAntrasit, fontWeight: FontWeight.bold),
              ),
              Switch(
                value: _cinsiyetKadin,
                onChanged: (v) => setState(() => _cinsiyetKadin = v),
                activeColor: Renkler.kKoyuMavi,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTarihSecici(BuildContext context) {
    return InkWell(
      onTap: () async {
        final DateTime? secilen = await showDatePicker(
          context: context,
          initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
        );
        if (secilen != null) setState(() => _secilenTarih = secilen);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: Renkler.kAcikGri.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _secilenTarih == null ? "Doğum Tarihiniz" : _tarihFormatlayici.format(_secilenTarih!),
              style: TextStyle(
                color: _secilenTarih == null ? Renkler.kPasifMetin : Renkler.kAntrasit,
                fontWeight: _secilenTarih == null ? FontWeight.normal : FontWeight.bold,
              ),
            ),
            Icon(Icons.calendar_today_outlined, color: Renkler.kKoyuMavi),
          ],
        ),
      ),
    );
  }
}