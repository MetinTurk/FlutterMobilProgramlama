import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- HASTA KAYIT FONKSİYONU ---
  Future<void> registerPatient({
    required String ad,
    required String soyad,
    required String email,
    required String password,
    required String cinsiyet,
    required String dogumTarihi,
  }) async {
    try {
      // 1. Firebase Auth'ta kullanıcı oluştur
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Firestore veritabanına kaydet
      await _firestore.collection('hastalar').doc(userCredential.user!.uid).set({
        'id': userCredential.user!.uid,
        'ad': ad,
        'soyad': soyad,
        'email': email,
        'cinsiyet': cinsiyet,
        'dogumTarihi': dogumTarihi,
        'rol': 'hasta',
        'kayitTarihi': FieldValue.serverTimestamp(),
      });

    } on FirebaseAuthException catch (e) {
      throw e.message ?? "Bir hata oluştu";
    }
  }

  // --- GİRİŞ YAPMA FONKSİYONU (Artık sınıfın içinde) ---
  Future<void> signIn(String email, String password) async {
    try {
      // 1. Giriş yap
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Rol Kontrolü (Hasta mı?)
      DocumentSnapshot userDoc = await _firestore
          .collection('hastalar')
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        // Eğer hasta kaydı yoksa çıkış yap ve hata fırlat
        await _auth.signOut();
        throw "Bu mail adresi ile hasta kaydı bulunamadı.";
      }

    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = "Böyle bir kullanıcı bulunamadı.";
          break;
        case 'wrong-password':
          errorMessage = "Şifre hatalı.";
          break;
        case 'invalid-email':
          errorMessage = "Geçersiz e-posta formatı.";
          break;
        case 'user-disabled':
          errorMessage = "Bu kullanıcı engellenmiş.";
          break;
        default:
          errorMessage = "Bir hata oluştu: ${e.message}";
      }
      throw errorMessage;
    } catch (e) {
      throw e.toString();
    }
  }

  // --- ÇIKIŞ YAPMA (Sınıfın içinde) ---
  Future<void> signOut() async {
    await _auth.signOut();
  }

}