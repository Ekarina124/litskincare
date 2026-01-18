// lib/screens/owner/penjualan/penjualan_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/store_profile_provider.dart';
import '../../../providers/order_provider.dart';

class PenjualanScreen extends StatefulWidget {
  final String? storeId;
  const PenjualanScreen({Key? key, this.storeId}) : super(key: key);

  @override
  State<PenjualanScreen> createState() => _PenjualanScreenState();
}

class _PenjualanScreenState extends State<PenjualanScreen>
    with TickerProviderStateMixin {
  static const Color bg = Color(0xFFF4EDFF);
  static const Color purple = Color(0xFF8E5BE8);

  late TabController _tabController;
  String periodMode = 'monthly';
  int selectedMonthIndex = DateTime.now().month - 1;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 120) {
      final providerStore =
          widget.storeId ?? context.read<StoreProfileProvider>().id;
      if (providerStore.isNotEmpty) {
        context.read<OrderProvider>().fetchMore(providerStore);
      }
    }
  }

  Widget _orderCard(
      BuildContext ctx, QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    //final status = (data['status'] ?? 'unpaid').toString();
    final subtotal = data['subtotal'] ?? data['total'] ?? 0;
    final totalStr = subtotal.toString();
    final customer = (data['customerName'] ?? 'Customer').toString();
    final items = (data['items'] as List<dynamic>?) ?? [];
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                  radius: 20,
                  child: Text(customer.isNotEmpty
                      ? customer[0].toUpperCase()
                      : 'C')),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(customer,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(
                        items.isNotEmpty
                            ? (items[0]['title']?.toString() ?? '-')
                            : '-',
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ]),
              ),
              Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Rp ${int.tryParse(totalStr) ?? 0}',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (createdAt != null)
                      Text(
                          '${createdAt.day}/${createdAt.month}/${createdAt.year}',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.black45)),
                  ])
            ],
          ),
          const SizedBox(height: 10),
          Row(children: [
            Text('${items.length} produk',
                style: const TextStyle(color: Colors.black54)),
            const SizedBox(width: 12),
            DropdownButton<String>(
                underline: const SizedBox(),
                value: 'show',
                items: const [
                  DropdownMenuItem(
                      value: 'show', child: Text('Tampilkan Semua'))
                ],
                onChanged: (_) {}),
            const Spacer(),
            Text("Total = Rp ${int.tryParse(totalStr) ?? 0}",
                style: const TextStyle(fontWeight: FontWeight.w600))
          ]),
          const SizedBox(height: 8),
          const Divider(height: 12),
          Row(children: [
            Expanded(
                child: Text("No. Pesanan : ${doc.id}",
                    style: const TextStyle(
                        fontSize: 12, color: Colors.black54),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis)),
            OutlinedButton(
                onPressed: () => Navigator.pushNamed(
                    ctx, '/owner-penjualan/detail',
                    arguments: {'orderId': doc.id}),
                child: const Text("Atur Pesanan"))
          ])
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final storeProvider = context.watch<StoreProfileProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final effectiveStoreId = widget.storeId ?? storeProvider.id;

    if (effectiveStoreId.isNotEmpty &&
        orderProvider.orders.isEmpty &&
        !orderProvider.loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<OrderProvider>().reset(effectiveStoreId);
      });
    }

    if (effectiveStoreId.isEmpty) {
      return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
            backgroundColor: bg,
            elevation: 0,
            title: const Text('Penjualan',
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: Colors.black87))),
        body: const Center(
            child: Text('Store ID belum tersedia. Pastikan profile toko sudah diisi.')),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: const Text('Penjualan',
            style: TextStyle(
                fontWeight: FontWeight.w700, color: Colors.black87)),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () => Navigator.pop(context)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          // ============================================================
          //                   TAB BAR rapi fixed tidak scroll
          // ============================================================
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: false, // FIX — tab tidak akan geser
              indicator: BoxDecoration(
                color: purple,
                borderRadius: BorderRadius.circular(6),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.black87,
              labelPadding: EdgeInsets.zero,
              labelStyle:
              const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              unselectedLabelStyle:
              const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              tabs: const [
                Tab(
                    child: Text("Belum Dibayar",
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                Tab(
                    child: Text("Perlu Dikirim",
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                Tab(child: Text("Dikirim", maxLines: 1)),
                Tab(
                    child: Text("Pembatalan",
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ============================================================
          //                    BULANAN / TAHUNAN
          // ============================================================
          Row(children: [
            GestureDetector(
              onTap: () => setState(() => periodMode = 'monthly'),
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color:
                  periodMode == 'monthly' ? purple : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Bulanan',
                  style: TextStyle(
                    color: periodMode == 'monthly'
                        ? Colors.white
                        : Colors.black87,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => setState(() => periodMode = 'yearly'),
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color:
                  periodMode == 'yearly' ? purple : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Tahunan',
                  style: TextStyle(
                    color: periodMode == 'yearly'
                        ? Colors.white
                        : Colors.black87,
                  ),
                ),
              ),
            ),
            const Spacer(),

            if (periodMode == 'monthly')
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 12,
                    separatorBuilder: (_, __) =>
                    const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final sel = i == selectedMonthIndex;
                      return GestureDetector(
                        onTap: () => setState(() => selectedMonthIndex = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: sel ? purple : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: Text(
                            [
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
                            ][i],
                            style: TextStyle(
                                color:
                                sel ? Colors.white : Colors.black87),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ]),

          const SizedBox(height: 12),

          // ============================================================
          //                    LIST ORDER
          // ============================================================
          Expanded(
            child: orderProvider.orders.isEmpty
                ? Center(
                child: orderProvider.loading
                    ? const CircularProgressIndicator()
                    : const Text("Tidak ada data pesanan."))
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(top: 6),
              itemCount: orderProvider.orders.length + 1,
              itemBuilder: (c, i) {
                if (i < orderProvider.orders.length) {
                  final doc = orderProvider.orders[i];
                  final currentTab = _tabController.index;
                  final statusKey = [
                    'unpaid',
                    'need_ship',
                    'shipped',
                    'canceled'
                  ][currentTab];

                  final matches = (doc.data()['status'] ?? 'unpaid')
                      .toString() ==
                      statusKey;

                  if (!matches) return const SizedBox.shrink();
                  return _orderCard(context, doc);
                } else {
                  if (orderProvider.hasMore) {
                    WidgetsBinding.instance
                        .addPostFrameCallback((_) {
                      context
                          .read<OrderProvider>()
                          .fetchMore(effectiveStoreId);
                    });
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                          child: CircularProgressIndicator()),
                    );
                  } else {
                    return const SizedBox(
                      height: 60,
                      child: Center(
                          child: Text("Tidak ada lagi pesanan.")),
                    );
                  }
                }
              },
            ),
          ),
        ]),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: purple,
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Tambah order (demo)")));
        },
        child: const Icon(Icons.shopping_cart_checkout),
      ),
    );
  }
}
