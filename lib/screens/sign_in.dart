import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailC = TextEditingController();
  final _passC = TextEditingController();

  bool loading = false;
  bool obscure = true;

  // 🔥 DITAMBAHKAN UNTUK WARNA LUPA PASSWORD
  bool _pressed = false;

  // Warna
  static const Color kBg = Color(0xFFF5EFFF);
  static const Color kPrimary = Color(0xFFD0B3F3);
  static const Color kInk = Color(0xFF2C2C2C);
  static const Color kLine = Color(0xFFBDBDBD);

  InputDecoration _underline({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: kInk.withOpacity(.7)),
      suffixIcon: suffix,
      labelStyle: TextStyle(color: kInk.withOpacity(.7)),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: kLine, width: 1),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: kInk, width: 1.2),
      ),
      border: const UnderlineInputBorder(
        borderSide: BorderSide(color: kLine),
      ),
    );
  }

  // ========================= LOGIN EMAIL =========================
  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    if (_emailC.text.trim().isEmpty || _passC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan password wajib diisi')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailC.text.trim(),
        password: _passC.text.trim(),
      );

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/main', (_) => false);

    } on FirebaseAuthException catch (e) {
      var msg = 'Gagal masuk';
      if (e.code == 'wrong-password') msg = 'Password salah.';
      if (e.code == 'user-not-found') msg = 'Email belum terdaftar.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // ========================= RESET PASSWORD =========================
  Future<void> _resetPassword() async {
    String email = "";

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text("Reset Password"),
          content: TextField(
            onChanged: (value) => email = value.trim(),
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: "Masukkan email akun kamu...",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            TextButton(
              onPressed: () async {
                if (email.isEmpty) return;

                try {
                  await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Link reset password sudah dikirim!")),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Gagal mengirim reset: $e")),
                  );
                }
              },
              child: const Text("Kirim"),
            ),
          ],
        );
      },
    );
  }

  // ======================= GOOGLE LOGIN ==========================
  Future<void> signInWithGoogle() async {
    setState(() => loading = true);

    try {
      final googleSignIn = GoogleSignIn(scopes: ['email']);
      await googleSignIn.signOut();

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        setState(() => loading = false);
        return;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Google Sign-In gagal: $e")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  // ========================== UI ==========================
  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.of(context).size.width;

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        backgroundColor: kBg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
            child: Column(
              children: [
                Image.asset('assets/images/logo.png',width: maxW * 0.45,height: maxW * 0.45),

                const SizedBox(height: 28),

                Container(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08),blurRadius: 18,offset: Offset(0, 8))],
                  ),
                  child: Column(
                    children: [

                      // 🔥 TAB TETAP — TIDAK DIUBAH
                      Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: Color(0xFFECE4FA),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                alignment: Alignment.center,
                                margin: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text('Masuk',style: TextStyle(color: kInk,fontWeight: FontWeight.w700)),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: ()=>Navigator.pushReplacementNamed(context,'/signup'),
                                child: Container(
                                  alignment: Alignment.center,
                                  margin: EdgeInsets.symmetric(horizontal: 4),
                                  child: Text('Daftar',style: TextStyle(color: kInk.withOpacity(.6),fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      TextField(
                        controller: _emailC,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _underline(label:'E-mail',icon:Icons.email_outlined),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: _passC,
                        obscureText: obscure,
                        decoration: _underline(
                          label:'Password',
                          icon:Icons.vpn_key_outlined,
                          suffix: IconButton(
                            onPressed: ()=>setState(()=>obscure=!obscure),
                            icon: Icon(obscure?Icons.visibility_outlined:Icons.visibility_off_outlined),
                          ),
                        ),
                      ),

                      // 🔥 HANYA BAGIAN INI YANG DIMODIF SESUAI PERMINTAANMU
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTapDown: (_)=>setState(()=>_pressed=true),
                        onTapCancel: ()=>setState(()=>_pressed=false),
                        onTapUp: (_){
                          setState(()=>_pressed=false);
                          _resetPassword();
                        },
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: AnimatedDefaultTextStyle(
                            duration: Duration(milliseconds:160),
                            style: TextStyle(
                              fontSize:13,
                              decoration:TextDecoration.underline,
                              color:_pressed ? Colors.deepPurple : Colors.deepPurple.shade200,
                              fontWeight:FontWeight.w600,
                            ),
                            child: Text("Lupa password?"),
                          ),
                        ),
                      ),

                      const SizedBox(height: 26),

                      SizedBox(
                        width:double.infinity,height:52,
                        child:ElevatedButton(
                          onPressed:loading?null:_login,
                          style:ElevatedButton.styleFrom(backgroundColor:kPrimary,foregroundColor:Colors.black,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(26)),elevation:0),
                          child:loading?CircularProgressIndicator(strokeWidth:2.5,color:Colors.black):Text("Masuk",style:TextStyle(fontSize:18,fontWeight:FontWeight.w700)),
                        ),
                      ),

                      const SizedBox(height: 14),

                      SizedBox(
                        width:double.infinity,height:50,
                        child:OutlinedButton(
                          onPressed:loading?null:signInWithGoogle,
                          style:OutlinedButton.styleFrom(side:BorderSide(color:kLine),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(26))),
                          child:Row(
                            mainAxisAlignment:MainAxisAlignment.center,
                            children:[
                              Image.asset('assets/images/google.png',width:22),
                              SizedBox(width:12),
                              Text("Masuk dengan Google",style:TextStyle(fontWeight:FontWeight.w600,color:kInk)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
