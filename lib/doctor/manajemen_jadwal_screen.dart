import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ManajemenJadwalScreen extends StatefulWidget {
  const ManajemenJadwalScreen({super.key});

  @override
  State<ManajemenJadwalScreen> createState() => _ManajemenJadwalScreenState();
}

class _ManajemenJadwalScreenState extends State<ManajemenJadwalScreen> {
  DateTime? selectedDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  final dateC = TextEditingController();

  @override
  void dispose() {
    dateC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF2ECF8),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF2ECF8),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            "Manajemen Jadwal Praktik",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Date:", style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: dateC,
                      readOnly: true,
                      decoration: InputDecoration(
                        hintText: "MM / DD / YYYY",
                        filled: true,
                        fillColor: Colors.white,
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.calendar_month_rounded),
                          onPressed: _pickDate,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    _buildJadwalBox(),
                    const SizedBox(height: 28),
                    const Text(
                      "Jadwal Anda:",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    _buildJadwalList(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
          child: SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _saveSchedule,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                "Simpan",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // INPUT BOX
  // ============================================================
  Widget _buildJadwalBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.shade100, width: 1.5),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: Text(
              selectedDate != null
                  ? _formatTanggal(selectedDate!)
                  : "Pilih tanggal",
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 14),
          _timeTile(label: "Jam Mulai", time: startTime, onTap: _pickStartTime),
          const SizedBox(height: 16),
          _timeTile(label: "Jam Selesai", time: endTime, onTap: _pickEndTime),
          const SizedBox(height: 12),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Slots akan dibuat otomatis per 15 menit berdasarkan rentang jam.",
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeTile({
    required String label,
    required TimeOfDay? time,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.blue.shade700,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 4),
            Text(
              time != null ? time.format(context) : "00:00",
              style: const TextStyle(
                fontSize: 22,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // LIST JADWAL
  // ============================================================
  Widget _buildJadwalList() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Text("User belum login.");
    final uid = user.uid;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastAllowed = today.add(const Duration(days: 7));

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("praktik")
          .doc(uid)
          .collection("jadwal")
          .orderBy("tanggal")
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snap.data!.docs;
        final filtered = docs.where((d) {
          final ts = d["tanggal"] as Timestamp?;
          if (ts == null) return false;
          final date = ts.toDate();
          final only = DateTime(date.year, date.month, date.day);
          return only.isAtSameMomentAs(today) ||
              (only.isAfter(today) &&
                  only.isBefore(lastAllowed.add(const Duration(days: 1))));
        }).toList();

        if (filtered.isEmpty) {
          return const Text("Tidak ada jadwal 7 hari ke depan.");
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filtered.length,
          itemBuilder: (_, i) {
            final snap = filtered[i];
            final data = snap.data() as Map<String, dynamic>;
            final id = snap.id;

            final date = (data["tanggal"] as Timestamp).toDate();
            final mulai = data["jamMulai"];
            final selesai = data["jamSelesai"];

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.purple.shade200),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatTanggal(date),
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "$mulai - $selesai",
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _hapusJadwal(id, date),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ============================================================
  // DELETE JADWAL
  // ============================================================
  Future<void> _hapusJadwal(String id, DateTime date) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance
        .collection("praktik")
        .doc(uid)
        .collection("jadwal")
        .doc(id)
        .delete();

    final dateId = _dateId(date);
    final slotRef = FirebaseFirestore.instance
        .collection("dokterSchedule")
        .doc(uid)
        .collection("tanggal")
        .doc(dateId)
        .collection("slots");

    final snap = await slotRef.get();
    final batch = FirebaseFirestore.instance.batch();
    for (final d in snap.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }

  // ============================================================
  // SAVE JADWAL BARU
  // ============================================================
  Future<void> _saveSchedule() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    if (selectedDate == null || startTime == null || endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua kolom harus diisi.")),
      );
      return;
    }

    // 🔥 REVISI: validasi jam
    if (startTime!.hour * 60 + startTime!.minute >=
        endTime!.hour * 60 + endTime!.minute) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Jam selesai harus setelah jam mulai.")),
      );
      return;
    }

    final only = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
    );

    await FirebaseFirestore.instance
        .collection("praktik")
        .doc(uid)
        .collection("jadwal")
        .add({
      "tanggal": Timestamp.fromDate(only),
      "jamMulai": "${_two(startTime!.hour)}:${_two(startTime!.minute)}",
      "jamSelesai": "${_two(endTime!.hour)}:${_two(endTime!.minute)}",
      "createdAt": Timestamp.now(),
    });

    await _saveSlotsForDate(uid, only, startTime!, endTime!);

    selectedDate = null;
    startTime = null;
    endTime = null;
    dateC.clear();

    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Jadwal berhasil ditambahkan.")),
    );
  }

  // ============================================================
  // SLOT (FINAL – SINGLE SOURCE OF TRUTH)
  // ============================================================
  String _dateId(DateTime d) =>
      "${d.year}-${_two(d.month)}-${_two(d.day)}";

  Future<void> _saveSlotsForDate(
    String uid,
    DateTime date,
    TimeOfDay start,
    TimeOfDay end,
  ) async {
    final dateId = _dateId(date);
    final slotRef = FirebaseFirestore.instance
        .collection("dokterSchedule")
        .doc(uid)
        .collection("tanggal")
        .doc(dateId)
        .collection("slots");

    final batch = FirebaseFirestore.instance.batch();

    // 🔥 REVISI: bersihkan slot lama
    final oldSlots = await slotRef.get();
    for (final d in oldSlots.docs) {
      batch.delete(d.reference);
    }

    DateTime cur =
        DateTime(date.year, date.month, date.day, start.hour, start.minute);
    final endT =
        DateTime(date.year, date.month, date.day, end.hour, end.minute);

    while (cur.isBefore(endT)) {
      final slotId = "${_two(cur.hour)}:${_two(cur.minute)}";
      batch.set(slotRef.doc(slotId), {
        "time": slotId,
        "isBooked": false,
        "createdAt": FieldValue.serverTimestamp(),
      });
      cur = cur.add(const Duration(minutes: 15));
    }

    await batch.commit();
  }

  // ============================================================
  // PICKER + UTIL
  // ============================================================
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 7)),
    );

    if (picked != null) {
      selectedDate = picked;
      dateC.text = _formatTanggal(picked);
      setState(() {});
    }
  }

  Future<void> _pickStartTime() async {
    final pick =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (pick != null) {
      startTime = pick;
      setState(() {});
    }
  }

  Future<void> _pickEndTime() async {
    final pick =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (pick != null) {
      endTime = pick;
      setState(() {});
    }
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String _formatTanggal(DateTime d) {
    const bulan = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "Mei",
      "Jun",
      "Jul",
      "Agu",
      "Sep",
      "Okt",
      "Nov",
      "Des"
    ];
    final hari = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"];
    return "${hari[d.weekday - 1]}, ${d.day} ${bulan[d.month - 1]} ${d.year}";
  }
}
//ini revisi baru