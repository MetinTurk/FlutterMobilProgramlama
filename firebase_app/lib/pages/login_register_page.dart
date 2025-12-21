import 'package:firebase_app/pages/home_screen.dart';
import 'package:firebase_app/service/auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class LoginRegisterPage extends StatefulWidget {
  const LoginRegisterPage({super.key});

  @override
  State<LoginRegisterPage> createState() => _LoginRegisterPageState();
}

class _LoginRegisterPageState extends State<LoginRegisterPage> {

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLogin = true;
  String? errorMessage;

  Future<void> createUser() async{
    try{
     await Auth().creatUser(email: emailController.text, password: passwordController.text);
     ScaffoldMessenger.of(
         context,
     ).showSnackBar(SnackBar(content: Text("Kayıt Başarılı"),backgroundColor: Colors.amber,duration: Duration(seconds: 3),));
     Navigator.push(context, MaterialPageRoute(builder: (context){
       return HomeScreen();
     }
     ));
    }on FirebaseAuthException catch(e){
      setState(() {
        errorMessage = e.message;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Kayıt Başarısız"),backgroundColor: Colors.red,duration: Duration(seconds: 3),));
    }
  }

  Future<void> signIn() async{
    try{
      await Auth().signIn(email: emailController.text, password: passwordController.text);
    }on FirebaseAuthException catch(e){
      setState(() {
        errorMessage = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                hintText: "Email",
                border: OutlineInputBorder()
              ),),
              TextField(
                obscureText: true,
                controller: passwordController,
                decoration: InputDecoration(
                hintText: "Password",
                  border: OutlineInputBorder()
              ),
              ),
              errorMessage != null ? Text(errorMessage!) : const SizedBox.shrink(),
              ElevatedButton(onPressed: () {
                if(isLogin){
                  signIn();
                }
                else{
                  createUser();
                }
                if (errorMessage == null) {
                  print("İşlem Başarılı");
                }
              }, child: isLogin ? const Text("Login"): const Text("Register")
              ),
              GestureDetector(
                  onTap: (){
                    setState(() {
                      isLogin = !isLogin;
                    });
                  },
                  child: Text("Henüz hesabın yok mu? Tıkla")
              )
            ],
          ),
        ),
      ),
    );
  }
}
