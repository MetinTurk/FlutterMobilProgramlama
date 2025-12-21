import 'package:dis_polikinlik_randevu_sistemi/Hastalar.dart';
import 'package:dis_polikinlik_randevu_sistemi/doktorAnasayfa/doktorBottomNavigation.dart';
import 'package:dis_polikinlik_randevu_sistemi/girisEkranlari/anaGirisEkrani.dart';
import 'package:dis_polikinlik_randevu_sistemi/hastaAnasayfa/HastaAnasayfa.dart';
import 'package:dis_polikinlik_randevu_sistemi/hastaAnasayfa/HastaAnasayfaBottomNavigation.dart';
import 'package:flutter/material.dart';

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
  MyApp({super.key});

  //Hastalar h1 = Hastalar("1", "Metib", "Türk", "Hasta@gmail.com", "Eskişehir", true, "11/05/2005");

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),

      locale: const Locale('tr', 'TR'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('tr', 'TR'),
      ],

      home:  Anagirisekrani(), 
    );
  }
}

class MyHomePage extends StatefulWidget {
  MyHomePage({super.key});


  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(""),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

          ],
        ),
      ),

    );
  }
}