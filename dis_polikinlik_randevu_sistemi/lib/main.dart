import 'package:dis_polikinlik_randevu_sistemi/Hastalar.dart';
import 'package:dis_polikinlik_randevu_sistemi/doktorAnasayfa/doktorBottomNavigation.dart';
import 'package:dis_polikinlik_randevu_sistemi/girisEkranlari/anaGirisEkrani.dart';
import 'package:dis_polikinlik_randevu_sistemi/hastaAnasayfa/HastaAnasayfa.dart';
import 'package:dis_polikinlik_randevu_sistemi/hastaAnasayfa/HastaAnasayfaBottomNavigation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'Doktor.dart';
import 'Hastalar.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await initializeDateFormatting('tr_TR', null);
  try {
    await Firebase.initializeApp();
    print("Firebase başarıyla başlatıldı!");
  } catch (e) {
    print("Firebase başlatılırken hata oluştu: $e");
  }
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nova Dental',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      locale: const Locale('tr', 'TR'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('tr', 'TR')],
      // HOME KISMINI DEĞİŞTİRİYORUZ
      home: AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 1. Bağlantı bekleniyor mu?
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        // 2. Kullanıcı giriş yapmış mı?
        if (snapshot.hasData && snapshot.data != null) {
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('hastalar').doc(snapshot.data!.uid).get(),
            builder: (context, userSnap) {
              if (userSnap.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }

              // Hasta koleksiyonunda varsa Hasta anasayfasına
              if (userSnap.hasData && userSnap.data!.exists) {
                var data = userSnap.data!.data() as Map<String, dynamic>;
                Hasta hasta = Hasta(
                  id: snapshot.data!.uid,
                  ad: data['ad'] ?? "",
                  soyad: data['soyad'] ?? "",
                  email: data['email'] ?? "",
                  adres: data['adres'] ?? "",
                  cinsiyet: data['cinsiyet'] ?? "",
                  dogumTarihi: data['dogumTarihi'] ?? "",
                );
                return Hastaanasayfabottomnavigation(hasta: hasta);
              }

              // Hasta değilse Doktor koleksiyonuna bak
              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('Doktorlar').doc(snapshot.data!.uid).get(),
                builder: (context, docSnap) {
                  if (docSnap.hasData && docSnap.data!.exists) {
                    var data = docSnap.data!.data() as Map<String, dynamic>;
                    Doktor doktor = Doktor(
                      id: snapshot.data!.uid,
                      ad: data['ad'] ?? "",
                      uzmanlik: data['uzmanlik'] ?? "",
                      email: data['email'] ?? "",
                      fotoUrl: data['fotoUrl'] ?? "",
                      tcKimlik: data['tcKimlik'] ?? "",
                    );
                    return Doktorbottomnavigation(doktor: doktor);
                  }
                  return const Anagirisekrani();
                },
              );
            },
          );
        }

        // 3. Giriş yapmamışsa Ana Giriş Ekranına
        return const Anagirisekrani();
      },
    );
  }
}