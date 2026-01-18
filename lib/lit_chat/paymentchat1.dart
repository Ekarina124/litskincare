import 'dart:async';
import 'package:flutter/material.dart';

/// =======================================
/// CHAT ROOM + PAYMENT (1 file)
/// - Timer 1 menit
/// - "Bayar & Lanjut" -> buka halaman Payment
/// - "Nanti saja" -> keluar dari room
/// - Payment: ringkasan + pilih metode + tombol bayar
/// =======================================

class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({
    super.key,
    required this.doctorId,      // UID dokter
    required this.clientId,      // UID user
    required this.doctorName,    // nama dokter
    this.isOnline = true,
  });

  final String doctorId;
  final String clientId;
  final String doctorName;
  final bool isOnline;

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}


class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _controller = TextEditingController();
  final _scrollCtrl = ScrollController();

  // ===== Countdown Timer (testing: 1 menit) =====
  int _remainingSeconds = 60; // 1 menit
  Timer? _timer;

  // ===== Status sesi =====
  bool _sessionActive = true;           // true = bisa chat
  bool _showPostSessionOverlay = false; // overlay “ingin chat lagi?”

  // ===== Data pesan (dummy) =====
  final List<_Msg> msgs = <_Msg>[
    _Msg(text: "Halo dok", time: "09:58 pm", isMe: false),
    _Msg(text: "Baik, ada keluhan apa?", time: "10:00 pm", isMe: true),
    _Msg(text: "Kulit kemerahan 2 hari", time: "10:01 pm", isMe: false),
    _Msg(text: "Oke, saya jelaskan ya", time: "10:02 pm", isMe: true),
  ];

  @override
  void initState() {
    super.initState();
    _startCountdown(); // mulai timer saat screen dibuka
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const chatBg = Color(0xFFEDE6F4);
    const headerColor = Color(0xFFC9A8F4);

    final isCritical = _remainingSeconds <= 10 && _remainingSeconds > 0;
    final headerTimeColor =
    !_sessionActive ? Colors.redAccent : (isCritical ? Colors.redAccent : Colors.black87);

    return Scaffold(
      backgroundColor: chatBg,
      body: SafeArea(
        child: Column(
          children: [
            // ===== Header =====
            Container(
              height: 48,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              color: headerColor,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 22, color: Colors.black87),
                    onPressed: () => Navigator.pop(context),
                  ),
                  // Avatar + online status
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFD9D9D9),
                        ),
                      ),
                      Positioned(
                        right: -1,
                        bottom: -1,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: widget.isOnline ? const Color(0xFF7CF07C) : Colors.grey,
                            shape: BoxShape.circle,
                            border: Border.all(color: headerColor, width: 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  // Nama dokter
                  Expanded(
                    child: Text(
                      "Dr. ${widget.doctorName}",
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  // Timer di header
                  Text(
                    _formatCountdown(_remainingSeconds),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: headerTimeColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 6),
            const Text("Hari ini", style: TextStyle(color: Colors.black54, fontSize: 12)),
            const SizedBox(height: 4),

            // ===== BODY: Chat + Overlay =====
            Expanded(
              child: Stack(
                children: [
                  // List pesan
                  ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    itemCount: msgs.length,
                    itemBuilder: (_, i) {
                      final m = msgs[i];
                      return _Bubble(text: m.text, time: m.time, isMe: m.isMe);
                    },
                  ),

                  // ==== OVERLAY: Sesi berakhir - Ingin chat lagi? ====
                  if (_showPostSessionOverlay)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black.withOpacity(0.45),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 340),
                            child: Card(
                              elevation: 10,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.lock_clock, size: 40, color: Colors.redAccent),
                                    const SizedBox(height: 10),
                                    const Text(
                                      "Sesi selesai",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      "Ingin chat lagi dengan dokter?",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.black.withOpacity(0.75),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: () => Navigator.pop(context), // KELUAR ROOM
                                            style: OutlinedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(vertical: 12),
                                              side: const BorderSide(color: Colors.black54),
                                            ),
                                            child: const Text("Nanti saja"),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: _goToPayment, // BUKA PAYMENT
                                            icon: const Icon(Icons.payment),
                                            label: const Text("Bayar & Lanjut"),
                                            style: ElevatedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(vertical: 12),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      "Biaya akan membuka sesi 1 menit (testing).",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 12, color: Colors.black54),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ===== Input Bar =====
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9CFF7),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextField(
                        controller: _controller,
                        enabled: _sessionActive && !_showPostSessionOverlay, // kunci saat overlay
                        minLines: 1,
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: _sessionActive && !_showPostSessionOverlay
                              ? "Ketik Pesan"
                              : "Sesi berakhir — bayar untuk chat lagi",
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => (_sessionActive && !_showPostSessionOverlay)
                            ? _send()
                            : _goToPayment(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: (_sessionActive && !_showPostSessionOverlay) ? () {} : _goToPayment,
                    borderRadius: BorderRadius.circular(12),
                    child: Opacity(
                      opacity: (_sessionActive && !_showPostSessionOverlay) ? 1 : 0.5,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    onPressed:
                    (_sessionActive && !_showPostSessionOverlay) ? _send : _goToPayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (_sessionActive && !_showPostSessionOverlay)
                          ? const Color(0xFF4E9BFF)
                          : Colors.grey,
                      minimumSize: const Size(40, 36),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Icon(
                      (_sessionActive && !_showPostSessionOverlay) ? Icons.send : Icons.lock,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== Countdown Logic =====
  void _startCountdown() {
    _timer?.cancel();
    setState(() {
      _sessionActive = true;              // buka akses chat
      _showPostSessionOverlay = false;    // sembunyikan overlay
      _remainingSeconds = 60;             // reset 1 menit
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0) {
        _timer?.cancel();
        if (mounted) {
          setState(() {
            _sessionActive = false;       // kunci chat
            _remainingSeconds = 0;
            _showPostSessionOverlay = true; // tampilkan “ingin chat lagi?”
          });
        }
        return;
      }
      if (mounted) setState(() => _remainingSeconds--);
    });
  }

  // ===== Payment Navigation =====
  Future<void> _goToPayment() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentChatPage(
          doctorName: widget.doctorName,
          amount: 20000,        // Rp 20.000 (contoh)
          durationMinutes: 1,   // perpanjang 1 menit (testing)
        ),
      ),
    ) ?? false;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pembayaran berhasil. Sesi baru dimulai 1 menit.')),
      );
      _startCountdown(); // buka sesi baru + restart timer
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pembayaran dibatalkan.')),
      );
    }
  }

  // ===== Helpers =====
  String _formatCountdown(int sec) {
    if (sec <= 0) return "00:00";
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  void _send() {
    if (!(_sessionActive && !_showPostSessionOverlay)) {
      _goToPayment();
      return;
    }
    final txt = _controller.text.trim();
    if (txt.isEmpty) return;

    setState(() {
      msgs.add(_Msg(text: txt, isMe: true, time: _nowString()));
      _controller.clear();
    });

    // auto-scroll ke bawah
    Future.delayed(const Duration(milliseconds: 50), () {
      if (!_scrollCtrl.hasClients) return;
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  String _nowString() {
    final now = TimeOfDay.now();
    final h = now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod;
    final m = now.minute.toString().padLeft(2, '0');
    final suffix = now.period == DayPeriod.am ? "am" : "pm";
    return "$h:$m$suffix";
  }
}

// ===== Bubble Widget =====
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.text,
    required this.time,
    required this.isMe,
  });

  final String text;
  final String time;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final bubbleColor = isMe ? const Color(0xFF2F8CFF) : const Color(0xFFAEC9FF);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(12),
                    topRight: const Radius.circular(12),
                    bottomLeft: Radius.circular(isMe ? 12 : 2),
                    bottomRight: Radius.circular(isMe ? 2 : 12),
                  ),
                ),
                child: Text(
                  text,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                time,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== Model =====
class _Msg {
  _Msg({required this.text, required this.isMe, required this.time});
  final String text;
  final bool isMe;
  final String time;
}

/// ===================== FRAME PAYMENT =====================
enum PaymentMethod { gopay, shopeePay, bankTransfer, card }

class PaymentChatPage extends StatefulWidget {
  final String doctorName;
  final int amount;           // rupiah
  final int durationMinutes;  // durasi sesi dibuka

  const PaymentChatPage({
    super.key,
    required this.doctorName,
    required this.amount,
    required this.durationMinutes,
  });

  @override
  State<PaymentChatPage> createState() => _PaymentChatPageState();
}

class _PaymentChatPageState extends State<PaymentChatPage> {
  PaymentMethod _selected = PaymentMethod.gopay;
  bool _agree = true;
  bool _processing = false;

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF8A63FF);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F2FF),
      appBar: AppBar(
        title: const Text('Pembayaran'),
        centerTitle: true,
        backgroundColor: const Color(0xFFC9A8F4),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Ringkasan Order
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: const BoxDecoration(
                          color: Color(0xFFD9D9D9), shape: BoxShape.circle),
                      child: const Icon(Icons.medical_information),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Dr. ${widget.doctorName}',
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text('Sesi konsultasi ${widget.durationMinutes} menit',
                              style: const TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ),
                    Text(_formatRupiah(widget.amount),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Metode Pembayaran
            const Text('Pilih metode pembayaran',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            _payTile(
              title: 'GoPay',
              subtitle: 'Dompet digital Gojek',
              icon: Icons.account_balance_wallet,
              value: PaymentMethod.gopay,
            ),
            _payTile(
              title: 'ShopeePay',
              subtitle: 'Dompet digital Shopee',
              icon: Icons.qr_code_scanner,
              value: PaymentMethod.shopeePay,
            ),
            _payTile(
              title: 'Transfer Bank',
              subtitle: 'VA BCA/BNI/BRI/Mandiri',
              icon: Icons.account_balance,
              value: PaymentMethod.bankTransfer,
            ),
            _payTile(
              title: 'Kartu Debit/Kredit',
              subtitle: 'Visa / Mastercard / JCB',
              icon: Icons.credit_card,
              value: PaymentMethod.card,
            ),

            const SizedBox(height: 8),
            Row(
              children: [
                Checkbox(
                  value: _agree,
                  onChanged: (v) => setState(() => _agree = v ?? false),
                ),
                const Expanded(
                  child: Text(
                    'Saya setuju dengan Syarat & Ketentuan layanan.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),
            _totalsCard(widget.amount),

            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _processing ? null : () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (!_agree || _processing) ? null : _payNow,
                    icon: _processing
                        ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.lock),
                    label: const Text('Bayar sekarang'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Pembayaran aman terenkripsi. Setelah berhasil, sesi chat akan terbuka otomatis.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // ====== Widgets bantu ======
  Widget _payTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required PaymentMethod value,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: RadioListTile<PaymentMethod>(
        value: value,
        groupValue: _selected,
        onChanged: (v) => setState(() => _selected = v ?? _selected),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        secondary: Icon(icon),
      ),
    );
  }

  Widget _totalsCard(int amount) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            _rowKV('Subtotal', _formatRupiah(amount)),
            const SizedBox(height: 6),
            _rowKV('Biaya layanan', _formatRupiah(0)),
            const Divider(),
            _rowKV('Total', _formatRupiah(amount), bold: true),
          ],
        ),
      ),
    );
  }

  Widget _rowKV(String k, String v, {bool bold = false}) {
    final style = TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500);
    return Row(
      children: [
        Expanded(child: Text(k, style: style)),
        Text(v, style: style),
      ],
    );
  }

  // ====== Aksi bayar ======
  Future<void> _payNow() async {
    setState(() => _processing = true);

    // TODO: Integrasi gateway (Midtrans/Xendit/Flip/dll) berdasarkan _selected
    // Simulasi proses bayar
    await Future.delayed(const Duration(seconds: 1));

    setState(() => _processing = false);

    // Sukses bayar -> kembali ke chat dengan nilai true
    Navigator.pop(context, true);
  }
}

// Helper rupiah
String _formatRupiah(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    b.write(s[i]);
    final left = s.length - i - 1;
    if (left % 3 == 0 && left != 0) b.write('.');
  }
  return 'Rp $b';
}