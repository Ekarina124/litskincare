import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditPasswordPage extends StatefulWidget {
  const EditPasswordPage({super.key});

  @override
  State<EditPasswordPage> createState() => _EditPasswordPageState();
}

class _EditPasswordPageState extends State<EditPasswordPage> {
  final oldPassC = TextEditingController();
  final newPassC = TextEditingController();
  final confirmPassC = TextEditingController();

  bool loading = false;
  bool hideOld = true;
  bool hideNew = true;
  bool hideConfirm = true;

  Future<void> updatePassword() async {
    if (oldPassC.text.isEmpty || newPassC.text.isEmpty || confirmPassC.text.isEmpty) {
      _show("Semua field wajib diisi");
      return;
    }
    if (newPassC.text.length < 6) {
      _show("Password baru minimal 6 karakter");
      return;
    }
    if (newPassC.text != confirmPassC.text) {
      _show("Konfirmasi password tidak sama!");
      return;
    }

    setState(() => loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: oldPassC.text.trim(),
      );

      await user.reauthenticateWithCredential(cred); // wajib demi keamanan
      await user.updatePassword(newPassC.text.trim());

      _show("Password berhasil diperbarui 🎉");
      Navigator.pop(context);

    } catch (e) {
      _show("Gagal memperbarui password: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Password"),
        backgroundColor: const Color.fromARGB(255, 191, 180, 211),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [

            // Password Lama
            TextField(
              controller: oldPassC,
              obscureText: hideOld,
              decoration: InputDecoration(
                labelText: "Password Lama",
                suffixIcon: IconButton(
                  icon: Icon(hideOld ? Icons.visibility_off : Icons.visibility),
                  onPressed: ()=>setState(()=>hideOld = !hideOld),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Password Baru
            TextField(
              controller: newPassC,
              obscureText: hideNew,
              decoration: InputDecoration(
                labelText: "Password Baru",
                suffixIcon: IconButton(
                  icon: Icon(hideNew ? Icons.visibility_off : Icons.visibility),
                  onPressed: ()=>setState(()=>hideNew = !hideNew),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Konfirmasi Password
            TextField(
              controller: confirmPassC,
              obscureText: hideConfirm,
              decoration: InputDecoration(
                labelText: "Konfirmasi Password Baru",
                suffixIcon: IconButton(
                  icon: Icon(hideConfirm ? Icons.visibility_off : Icons.visibility),
                  onPressed: ()=>setState(()=>hideConfirm = !hideConfirm),
                ),
              ),
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : updatePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 191, 180, 211),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Simpan Password", style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
