import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'payment_chat.dart';

class ScheduleFrame extends StatefulWidget {
  const ScheduleFrame({
    super.key,
    required this.doctorName,
    required this.doctorId,
    required this.price,
  });

  final String doctorName;
  final String doctorId;
  final int price;

  @override
  State<ScheduleFrame> createState() => _ScheduleFrameState();
}

class _ScheduleFrameState extends State<ScheduleFrame> {
  int _selectedDayIndex = 0;
  String? _selectedSlot;

  late final List<DateTime> _days;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day).add(
        Duration(days: i),
      ),
    );
  }

  // =====================================================
  // STREAM SLOT PRAKTIK (SINGLE SOURCE OF TRUTH)
  // =====================================================
  Stream<QuerySnapshot> getSlotsStream() {
    final date = _days[_selectedDayIndex];
    final dateId =
        "${date.year}-${_two(date.month)}-${_two(date.day)}";

    return FirebaseFirestore.instance
        .collection("dokterSchedule")
        .doc(widget.doctorId)
        .collection("tanggal")
        .doc(dateId)
        .collection("slots")
        .orderBy("time")
        .snapshots();
  }

  // =====================================================
  // SLOT LEWAT
  // =====================================================
  bool _isPast(DateTime date, String slot) {
    final now = DateTime.now();
    final p = slot.split(":");
    final slotTime = DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(p[0]),
      int.parse(p[1]),
    );
    return slotTime.isBefore(now);
  }

  // =====================================================
  // LANJUT KE PAYMENT
  // =====================================================
  void _goPay() {
    final date = _days[_selectedDayIndex];
    final slot = _selectedSlot!;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => PaymentBottomSheet(
        doctorId: widget.doctorId,
        doctorName: widget.doctorName,
        amount: widget.price,
        selectedSlot: slot,
        selectedDate: date,
        isExtend: false,
        existingRoomId: null,
      ),
    );
  }

  // =====================================================
  // UI
  // =====================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDE6F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEDE6F4),
        elevation: 0,
        title: const Text("Lit-Chat Jadwal"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Pilih Jadwal",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _buildDayPicker(),
              const SizedBox(height: 20),

              StreamBuilder<QuerySnapshot>(
                stream: getSlotsStream(),
                builder: (_, snap) {
                  if (!snap.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final docs = snap.data!.docs;
                  if (docs.isEmpty) {
                    return const Text(
                      "Dokter tidak memiliki jadwal hari ini.",
                    );
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      childAspectRatio: 2.5,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      final d = docs[i];
                      final slot = d["time"];
                      final isBooked = d["isBooked"] == true;
                      final isPast =
                          _isPast(_days[_selectedDayIndex], slot);

                      final disabled = isBooked || isPast;

                      return GestureDetector(
                        onTap: disabled
                            ? null
                            : () => setState(() {
                                  _selectedSlot = slot;
                                }),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: disabled
                                ? Colors.grey.shade300
                                : _selectedSlot == slot
                                    ? Colors.white
                                    : const Color(0xFFF1E7FF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _selectedSlot == slot
                                  ? Colors.deepPurple
                                  : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            isBooked
                                ? "X"
                                : isPast
                                    ? "-"
                                    : slot,
                            style: TextStyle(
                              color: disabled
                                  ? Colors.grey
                                  : Colors.black,
                              fontWeight: _selectedSlot == slot
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _selectedSlot == null ? null : _goPay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Buat Jadwal",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // UTIL
  // =====================================================
  String _two(int n) => n.toString().padLeft(2, '0');

  Widget _buildDayPicker() {
    return SizedBox(
      height: 70,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _days.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final date = _days[i];
          final selected = _selectedDayIndex == i;

          return GestureDetector(
            onTap: () => setState(() {
              _selectedDayIndex = i;
              _selectedSlot = null;
            }),
            child: Container(
              width: 60,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white
                    : const Color(0xFFD9CFF7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected
                      ? Colors.deepPurple
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _dayName(date),
                    style: TextStyle(
                      fontSize: 12,
                      color: selected ? Colors.black : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${date.day}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _dayName(DateTime d) {
    const hari = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"];
    return hari[d.weekday - 1];
  }
}
//revisi 3