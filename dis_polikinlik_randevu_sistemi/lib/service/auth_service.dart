import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart'; // Bu importu en üste ekle



class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // --- GOOGLE KULLANICISI İÇİN FIRESTORE KAYIT FONKSİYONU ---
  Future<void> saveGoogleUserToFirestore({
    required String uid,
    required String ad,
    required String soyad,
    required String email,
    required String cinsiyet,
    required String dogumTarihi,
  }) async {
    try {
      // Sadece Firestore dökümanını oluşturuyoruz
      await _firestore.collection('hastalar').doc(uid).set({
        'id': uid,
        'ad': ad,
        'soyad': soyad,
        'email': email,
        'cinsiyet': cinsiyet,
        'dogumTarihi': dogumTarihi,
        'rol': 'hasta',
        'kayitTarihi': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw "Firestore kaydı sırasında hata oluştu: $e";
    }
  }

  // --- GOOGLE İLE GİRİŞ FONKSİYONU ---
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // 1. Google ile oturum açma penceresini başlat
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // Kullanıcı pencereyi kapattıysa

      // 2. Kimlik doğrulama detaylarını al
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // 3. Firebase için yeni bir credential (kimlik belgesi) oluştur
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 4. Firebase Auth ile giriş yap
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      throw "Google ile giriş yapılırken bir hata oluştu: $e";
    }
  }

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
  // Şifre Sıfırlama Maili Gönder
  Future<void> passwordReset(String email) async {
    try {
      // _firebaseAuth yerine FirebaseAuth.instance kullanıyoruz
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    } catch (e) {
      // Hata olursa fırlat
      throw e;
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