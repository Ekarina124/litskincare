import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'data_tambahan_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum PayMethod { shopee, gopay, dana, bank }

class PaymentBottomSheet extends StatefulWidget {
  const PaymentBottomSheet({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.amount, // 🔥 INT (BUKAN STRING)
    required this.selectedSlot,
    required this.selectedDate,
    this.isExtend = false,
    this.existingRoomId,
  });

  final String doctorId;
  final String doctorName;
  final int amount; // 🔥 harga asli dokter

  final String selectedSlot;
  final DateTime selectedDate;

  final bool isExtend;
  final String? existingRoomId;

  @override
  State<PaymentBottomSheet> createState() =>
      _PaymentBottomSheetState();
}

class _PaymentBottomSheetState
    extends State<PaymentBottomSheet> {
  PayMethod? selected;
  String? selectedBank;
  final TextEditingController _accountCtrl =
      TextEditingController();

  final banks = const [
    'Pilih BANK',
    'BCA',
    'BNI',
    'BRI',
    'Mandiri',
    'BTN',
    'CIMB Niaga',
    'Permata',
  ];

  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    selectedBank = banks.first;
  }

  @override
  void dispose() {
    _accountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset =
        MediaQuery.of(context).viewInsets.bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      expand: false,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFE5DAFF),
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding:
              EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              controller: controller,
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius:
                            BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    widget.isExtend
                        ? 'Perpanjang Sesi'
                        : 'Lit-Chat BAYAR',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    'Dokter: ${widget.doctorName} • '
                    'Total: Rp ${_formatRupiah(widget.amount)}',
                    style:
                        const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 8),

                  if (!widget.isExtend) ...[
                    Text(
                      'Slot: ${widget.selectedSlot} • '
                      'Tgl: ${_formatDate(widget.selectedDate)}',
                      style: const TextStyle(
                          color: Colors.black54),
                    ),
                    const SizedBox(height: 8),
                  ],

                  const SizedBox(height: 8),
                  const Text('Metode Pembayaran',
                      style:
                          TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      _methodTile(
                        label: 'SHOPEE',
                        icon: Icons.shopping_bag,
                        selected:
                            selected == PayMethod.shopee,
                        onTap: () =>
                            setState(() => selected =
                                PayMethod.shopee),
                      ),
                      const SizedBox(width: 10),
                      _methodTile(
                        label: 'GOPAY',
                        icon: Icons.account_balance_wallet_outlined,
                        selected:
                            selected == PayMethod.gopay,
                        onTap: () =>
                            setState(() =>
                                selected = PayMethod.gopay),
                      ),
                      const SizedBox(width: 10),
                      _methodTile(
                        label: 'DANA',
                        icon: Icons.payments_outlined,
                        selected:
                            selected == PayMethod.dana,
                        onTap: () =>
                            setState(() =>
                                selected = PayMethod.dana),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  _bankSection(),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed:
                          _isProcessing ? null : _onPay,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(10)),
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child:
                                  CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white),
                            )
                          : const Text(
                              'PAYMENT',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight:
                                      FontWeight.w700),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // =====================================================
  // PAYMENT LOGIC (LOCK SLOT DI SINI)
  // =====================================================
  Future<void> _onPay() async {
    if (selected == null) {
      _toast('Pilih metode pembayaran.');
      return;
    }

    if (selected == PayMethod.bank &&
        (selectedBank == banks.first ||
            _accountCtrl.text.trim().isEmpty)) {
      _toast('Lengkapi data bank.');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final uid =
          FirebaseAuth.instance.currentUser!.uid;
      final db = FirebaseFirestore.instance;

      final startAt =
          _combineDateAndSlot(widget.selectedDate,
              widget.selectedSlot);
      final endAt = Timestamp.fromDate(
          startAt.toDate().add(
              const Duration(minutes: 15)));

      final dateId =
          "${widget.selectedDate.year}-"
          "${_two(widget.selectedDate.month)}-"
          "${_two(widget.selectedDate.day)}";

      final slotRef = db
          .collection("dokterSchedule")
          .doc(widget.doctorId)
          .collection("tanggal")
          .doc(dateId)
          .collection("slots")
          .doc(widget.selectedSlot);

      final bookingRef =
          db.collection("booking_chat").doc();
      final roomRef =
          db.collection("chat_rooms").doc(bookingRef.id);
      final paymentRef =
          db.collection("pembayaran_chat").doc();

      await db.runTransaction((tx) async {
        final slotSnap = await tx.get(slotRef);
        if (slotSnap.exists &&
            slotSnap.data()?['isBooked'] == true) {
          throw Exception('Slot sudah dibooking');
        }

        // 🔒 LOCK SLOT
        tx.set(slotRef, {
          "isBooked": true,
          "bookingId": bookingRef.id,
          "bookedAt": FieldValue.serverTimestamp(),
        });

        // 💰 PAYMENT
        tx.set(paymentRef, {
          "clientId": uid,
          "doctorId": widget.doctorId,
          "doctorName": widget.doctorName,
          "jumlah": widget.amount,
          "metode": _methodName(selected!),
          "bank": selected == PayMethod.bank
              ? selectedBank
              : null,
          "rekening": selected == PayMethod.bank
              ? _accountCtrl.text
              : null,
          "status": "success",
          "createdAt":
              FieldValue.serverTimestamp(),
        });

        // 📌 BOOKING
        tx.set(bookingRef, {
          "bookingId": bookingRef.id,
          "roomId": bookingRef.id,
          "clientId": uid,
          "doctorId": widget.doctorId,
          "doctorName": widget.doctorName,
          "slot": widget.selectedSlot,
          "startAt": startAt,
          "endAt": endAt,
          "status": "booked",
          "createdAt":
              FieldValue.serverTimestamp(),
        });

        // 💬 CHAT ROOM
        tx.set(roomRef, {
          "roomId": bookingRef.id,
          "bookingId": bookingRef.id,
          "clientId": uid,
          "doctorId": widget.doctorId,
          "doctorName": widget.doctorName,
          "startAt": startAt,
          "endAt": endAt,
          "createdAt":
              FieldValue.serverTimestamp(),
        });
      });

      Navigator.of(context, rootNavigator: true)
          .pop();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context, rootNavigator: true)
            .push(MaterialPageRoute(
          builder: (_) => DataTambahanScreen(
            doctorId: widget.doctorId,
            doctorName: widget.doctorName,
            roomId: bookingRef.id,
          ),
        ));
      });
    } catch (e) {
      _toast("Gagal memproses pembayaran");
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  // =====================================================
  // UI HELPERS
  // =====================================================
  Widget _methodTile({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: selected
                ? Colors.white
                : const Color(0xFFF0E8FF),
            borderRadius:
                BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? Colors.deepPurple
                  : Colors.transparent,
              width: 1.4,
            ),
          ),
          padding:
              const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22),
              const SizedBox(height: 6),
              Text(label,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bankSection() {
    return GestureDetector(
      onTap: () =>
          setState(() => selected = PayMethod.bank),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected == PayMethod.bank
              ? Colors.white
              : const Color(0xFFF0E8FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected == PayMethod.bank
                ? Colors.deepPurple
                : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text('Transfer Bank',
                style:
                    TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedBank,
                isExpanded: true,
                items: banks
                    .map((b) => DropdownMenuItem(
                        value: b, child: Text(b)))
                    .toList(),
                onChanged: (val) {
                  setState(() => selectedBank = val);
                  selected = PayMethod.bank;
                },
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _accountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText:
                    'Nomor Rekening / Virtual Account',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _methodName(PayMethod m) {
    switch (m) {
      case PayMethod.shopee:
        return 'ShopeePay';
      case PayMethod.gopay:
        return 'GoPay';
      case PayMethod.dana:
        return 'DANA';
      case PayMethod.bank:
        return 'Transfer $selectedBank';
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  String _formatDate(DateTime d) {
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    return "${d.day} ${m[d.month - 1]} ${d.year}";
  }

  String _formatRupiah(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if ((s.length - i) % 3 == 0 && i != 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }

  Timestamp _combineDateAndSlot(
      DateTime date, String slot) {
    final p = slot.split(':');
    return Timestamp.fromDate(DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(p[0]),
      int.parse(p[1]),
    ));
  }

  String _two(int n) =>
      n.toString().padLeft(2, '0');
}
//ini revisi