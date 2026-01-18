import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart'; // ⭐ Google Sign-In

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _phoneC = TextEditingController();
  final _addressC = TextEditingController();
  final _passC = TextEditingController();
  final _pass2C = TextEditingController();

  bool loading = false;
  bool obscure1 = true;
  bool obscure2 = true;

  // ===== Warna
  static const Color kBg = Color(0xFFF6F4FC);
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

  // =====================================================================
  // ⭐ EMAIL-PASSWORD SIGN-UP (PUNYA KAMU — TIDAK DIUBAH)
  // =====================================================================
  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    if (_nameC.text.trim().isEmpty ||
        _emailC.text.trim().isEmpty ||
        _passC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama, email, dan password wajib diisi')),
      );
      return;
    }

    if (_passC.text != _pass2C.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password tidak sama')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailC.text.trim(),
        password: _passC.text.trim(),
      );

      final user = cred.user!;
      final uid = user.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'nama': _nameC.text.trim(),
        'email': _emailC.text.trim(),
        'noTelepon': _phoneC.text.trim(),
        'alamat': _addressC.text.trim(),
        'jenisKelamin': '',
        'fotoProfil': '',
        'role': 'user',
        'verified': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await user.updateDisplayName(_nameC.text.trim());
      await user.reload();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pendaftaran berhasil!')),
      );

      Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);

    } on FirebaseAuthException catch (e) {
      var msg = 'Gagal daftar';
      if (e.code == 'email-already-in-use') msg = 'Email sudah terdaftar.';
      if (e.code == 'weak-password') msg = 'Password minimal 6 karakter.';
      if (e.code == 'invalid-email') msg = 'Format email tidak valid.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // =====================================================================
  // ⭐ GOOGLE SIGN-UP — MODE WAJIB PILIH AKUN (SELALU TAMPIL POPUP)
  // =====================================================================
  Future<void> signUpWithGoogle() async {
  setState(() => loading = true);

  try {
    final googleSignIn = GoogleSignIn(scopes: ['email']);

    // ⭐ Trik ANDROID: signOut saja cukup untuk memaksa popup akun muncul.
    await googleSignIn.signOut();

    // ⭐ Popup akun Google PASTI muncul di Android
    final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

    if (googleUser == null) {
      setState(() => loading = false);
      return; // user batal
    }

    final googleAuth = await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCred =
        await FirebaseAuth.instance.signInWithCredential(credential);

    final user = userCred.user!;
    final uid = user.uid;

    final docRef =
        FirebaseFirestore.instance.collection('users').doc(uid);

    final snap = await docRef.get();

    // 🔥 Jika pengguna baru → buat dokumen Firestore
    if (!snap.exists) {
      await docRef.set({
        'nama': user.displayName ?? '',
        'email': user.email ?? '',
        'noTelepon': '',
        'alamat': '',
        'jenisKelamin': '',
        'fotoProfil': user.photoURL ?? '',
        'role': 'user',
        'verified': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);

  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Google Sign-Up gagal: $e")),
    );

  } finally {
    setState(() => loading = false);
  }
}


  // =====================================================================
  // ⭐ UI (TIDAK DIUBAH — TETAP AESTHETIC)
  // =====================================================================
  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        backgroundColor: kBg,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxW = constraints.maxWidth;

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
                child: Column(
                  children: [
                    // LOGO
                    Image.asset(
                      'assets/images/logo.png',
                      width: maxW * 0.45,
                      height: maxW * 0.45,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 28),

                    // CARD
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // TAB MASUK / DAFTAR
                          Container(
                            height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xFFECE4FA),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => Navigator.pushReplacementNamed(
                                        context, '/signin'),
                                    child: Container(
                                      alignment: Alignment.center,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      child: Text(
                                        'Masuk',
                                        style: TextStyle(
                                          color: kInk.withOpacity(.6),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    alignment: Alignment.center,
                                    margin: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Text(
                                      'Daftar',
                                      style: TextStyle(
                                        color: kInk,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // FIELD-FIELD
                          TextField(
                            controller: _nameC,
                            decoration: _underline(
                              label: 'Nama',
                              icon: Icons.person_outline,
                            ),
                          ),
                          const SizedBox(height: 12),

                          TextField(
                            controller: _emailC,
                            keyboardType: TextInputType.emailAddress,
                            decoration: _underline(
                              label: 'E-mail',
                              icon: Icons.email_outlined,
                            ),
                          ),
                          const SizedBox(height: 12),

                          TextField(
                            controller: _phoneC,
                            keyboardType: TextInputType.phone,
                            decoration: _underline(
                              label: 'No Handphone',
                              icon: Icons.phone_outlined,
                            ),
                          ),
                          const SizedBox(height: 12),

                          TextField(
                            controller: _addressC,
                            decoration: _underline(
                              label: 'Alamat',
                              icon: Icons.location_on_outlined,
                            ),
                          ),
                          const SizedBox(height: 12),

                          TextField(
                            controller: _passC,
                            obscureText: obscure1,
                            decoration: _underline(
                              label: 'Password',
                              icon: Icons.vpn_key_outlined,
                              suffix: IconButton(
                                onPressed: () =>
                                    setState(() => obscure1 = !obscure1),
                                icon: Icon(
                                  obscure1
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          TextField(
                            controller: _pass2C,
                            obscureText: obscure2,
                            decoration: _underline(
                              label: 'Konfirmasi password',
                              icon: Icons.vpn_key,
                              suffix: IconButton(
                                onPressed: () =>
                                    setState(() => obscure2 = !obscure2),
                                icon: Icon(
                                  obscure2
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 26),

                          // TOMBOL DAFTAR
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: loading ? null : _register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimary,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26),
                                ),
                                elevation: 0,
                              ),
                              child: loading
                                  ? const CircularProgressIndicator(
                                      strokeWidth: 2.5, color: Colors.black)
                                  : const Text(
                                      'Daftar',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // ⭐ TOMBOL GOOGLE SIGN-UP (WAJIB PILIH AKUN)
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton(
                              onPressed: loading ? null : signUpWithGoogle,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: kLine),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/images/google.png',
                                    width: 22,
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    "Daftar dengan Google",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: kInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
