// lib/main.dart
import 'dart:async'; // <<--- tambahkan ini
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';

// providers
import 'providers/order_provider.dart';
import 'providers/store_profile_provider.dart';
import 'providers/product_provider.dart';
import 'providers/product_firestore_provider.dart';
import 'providers/admin_provider.dart'; // <- pastikan file ini ada

// screens
import 'screens/splash_screen.dart';
import 'screens/sign_in.dart';
import 'screens/sign_up.dart';
import 'screens/home_screen.dart';
import 'screens/profile_edit_screen.dart' as profile;
import 'lit_learn/lit_learn.dart';
import 'screens/address_list_screen.dart';
import 'screens/add_address_screen.dart';
import 'screens/edit_password_page.dart';
import 'screens/explore_page.dart' as explore;
import 'screens/more_page.dart' as more;
import 'screens/main_navigation_screen.dart';

// owner screens
import 'screens/owner_data_diri_screen.dart';
import 'screens/owner_instruksi_ktp_screen.dart';
import 'screens/owner/owner_info_toko_screen.dart';

// owner product flow
import 'screens/owner/products/owner_products_screen.dart';
import 'screens/owner/products/owner_product_add_screen.dart';
import 'screens/owner/products/add_variation_screen.dart';
import 'screens/owner/products/set_price_stock_screen.dart';
import 'screens/owner/products/product_edit_screen.dart';
import 'screens/owner/products/product_preview_screen.dart';
import 'screens/owner/products/product_list_screen.dart';

// lit-chat
import 'lit_chat/litchat_screen.dart';

// admin (punya KAMU)
import 'admin/admin_panel_screen.dart';
import 'admin/admin_verifikasi_dokter_screen.dart';
import 'admin/verifikasi_owner_list_screen.dart';

// dokter
import 'doctor/verifikasi_dokter_screen.dart';
import 'doctor/perjanjian_dokter_screen.dart';
import 'doctor/home_dokter_screen.dart';
import 'doctor/profile_dokter_screen.dart';
import 'doctor/manajemen_jadwal_screen.dart';
import 'doctor/finansial_dokter_screen.dart';
import 'doctor/chat_doctor_screen.dart';

// toko detail (dipakai sebagai pengganti product_detail_screen.dart)
import 'screens/toko/toko_product_detail.dart';

// owner kunjungi toko & performa
import 'screens/owner/kunjungitoko/kunjungi_toko_screen.dart';
import 'screens/owner/performatoko/performa_toko_screen.dart';
import 'screens/owner/profile_toko.dart';

// keuangan
import 'screens/owner/keuangan/keuangan_screen.dart';

// penjualan
import 'screens/owner/penjualan/penjualan_screen.dart';
import 'screens/owner/penjualan/order_detail_screen.dart';

// owner chat list (untuk admin/owner)
import 'screens/owner/chat_list_screen.dart';
import 'screens/owner/chat_room_screen.dart';

// fitur lain (menu dari homescreen)
//import 'screens/lit_learn.dart';    // pastikan file ada dan mendefinisikan class LitLearnScreen
//import 'screens/lit_chat.dart';     // pastikan file ada dan mendefinisikan class LitChatScreen
import 'screens/LitMart/lit_mart_screen.dart';
import 'screens/LitMart/chat_di_litmart_list.dart';
import 'screens/checkout_screen.dart';

// cart screen
import 'screens/cart_screen.dart';

// pengiriman user (opsional)
//import 'screens/pengirimanuser/pengiriman_user.dart'; // jika ada

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e, st) {
    debugPrint("🔥 Firebase Init Error: $e");
    debugPrintStack(stackTrace: st);
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => ProductFirestoreProvider()),
        ChangeNotifierProvider(create: (_) => StoreProfileProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(
          create: (_) => AdminProvider(),
        ), // <- AdminProvider ditambahkan
      ],
      child: const MyApp(),
    ),
  );
}

/// Widget pembungkus MyApp yang mendengarkan perubahan auth
/// Agar AdminProvider dapat otomatis menerima status admin ketika user login/logout.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthStateListener(
      child: MaterialApp(
        title: 'LitSkincare',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: const Color(0xFFF4EDFF),
          fontFamily: 'Poppins',
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8E5BE8)),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/signin': (context) => const SignInScreen(),
          '/signup': (context) => const SignUpScreen(),
          '/main': (context) => const MainNavigationScreen(),

          '/home': (context) => const HomeScreen(),
          '/explore': (context) => const explore.ExplorePage(),
          '/morepage': (context) => const more.MorePage(),

          '/profilEdit': (context) => const profile.ProfileEditScreen(),
          '/editPassword': (context) => const EditPasswordPage(),
          '/addressList': (context) => const AddressListScreen(),
          '/addAddress': (context) => const AddAddressScreen(),

          // Menu utama
          '/learn': (context) => const LitLearnScreen(),
          '/litchat': (context) => const LitChatScreen(),

          '/verifikasiDokter': (context) => const VerifikasiDokterScreen(),
          '/perjanjianDokter': (context) => const PerjanjianDokterScreen(),

          // dokter
          '/homeDokter': (context) => const HomeDokterScreen(),
          '/profileDokter': (context) => const ProfileDokterScreen(),
          '/manajemenJadwal': (context) => const ManajemenJadwalScreen(),
          '/finansial': (context) => const FinansialDokterScreen(),

          // admin versi KAMU
          '/adminpanel': (_) => const AdminPanelScreen(),
          '/adminVerifikasiDokter': (_) => const AdminVerifikasiDokterScreen(),
          '/adminVerifikasiOwner': (_) => const VerifikasiOwnerListScreen(),

          // owner profile setup
          '/owner-data-diri': (context) => const OwnerDataDiriScreen(),
          '/owner-instruksi-ktp': (context) => const OwnerInstruksiKtpScreen(),
          '/owner-info-toko': (context) => const OwnerInfoTokoScreen(),
          '/owner-home': (context) => const ProfileToko(),

          // owner product list
          '/owner-products': (context) => const OwnerProductsScreen(),
          '/owner-products/add': (context) => const OwnerProductAddScreen(),
          '/owner-products/add-variation': (context) =>
              const AddVariationScreen(),
          '/owner-products/set-price-stock': (context) =>
              const SetPriceStockScreen(),
          '/owner-product-preview': (context) => const ProductPreviewScreen(),
          '/owner-products/list': (context) => const ProductListScreen(),

          // toko kunjungi
          //'/owner-kunjungi-toko': (context) => const KunjungiTokoScreen(),
          '/owner-performa-toko': (context) => const PerformaTokoScreen(),

          // keuangan
          '/owner-keuangan': (context) => const KeuanganScreen(),

          // owner chat (admins)
          '/owner-chat-list': (context) => const ChatListScreen(),

          // menu dari homescreen: LitLearn, LitChat, LitMart
          //'/learn': (context) => const LitLearnScreen(), // pastikan class LitLearnScreen ada
          //'/lit-chat': (context) => const LitChatScreen(), // pastikan class LitChatScreen ada
          '/mart': (context) =>
              const LitMartScreen1(), // ganti jika class nama lain
          '/chat-litmart': (context) => const ChatDiLitmartList(),

          // cart
          '/cart': (context) => const CartScreen(),

          // checkout
          '/checkout': (context) => const CheckoutScreen(),

          // chat dokter
          '/chatDoctor': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>;

            return ChatDoctorScreen(
              roomId: args['roomId'],
              clientId: args['clientId'],
              clientName: args['clientName'],
              clientPhoto: args['clientPhoto'],
            );
          },
        },

        onGenerateRoute: (settings) {
          // PENJUALAN
          if (settings.name == '/owner-penjualan') {
            final args = settings.arguments as Map<String, dynamic>?;
            final storeId = args?['storeId']?.toString();
            return MaterialPageRoute(
              builder: (_) => PenjualanScreen(storeId: storeId),
            );
          }

          // PRODUCT DETAIL (toko product detail)
          if (settings.name == '/owner-products/detail') {
            final args = settings.arguments;
            final String? id = (args is String)
                ? args
                : (args is Map ? args['id']?.toString() : null);

            if (id == null) {
              return MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(child: Text("❌ Product ID tidak ditemukan")),
                ),
              );
            }

            return MaterialPageRoute(
              builder: (_) => TokoProductDetail(productId: id),
            );
          }

          // EDIT PRODUCT (existing owner edit)
          if (settings.name == '/owner-products/edit') {
            final args = settings.arguments;
            final String? id = (args is String)
                ? args
                : (args is Map ? args['id']?.toString() : null);

            if (id == null) {
              return MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(child: Text("❌ Product ID tidak ditemukan")),
                ),
              );
            }

            return MaterialPageRoute(
              builder: (_) => ProductEditScreen(productId: id),
            );
          }

          // ORDER DETAIL
          if (settings.name == '/owner-penjualan/detail') {
            final args = settings.arguments as Map<String, dynamic>?;
            final orderId = args?['orderId']?.toString();

            if (orderId == null) {
              return MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(child: Text("❌ Order ID tidak ditemukan")),
                ),
              );
            }

            return MaterialPageRoute(
              builder: (_) => OrderDetailScreen(orderId: orderId),
            );
          }

          // CHAT ROOM (owner)
          if (settings.name == '/chat/room') {
            final args = settings.arguments as Map<String, dynamic>?;
            final chatId = args?['chatId']?.toString();
            final peerName = args?['peerName']?.toString() ?? '';
            final storeId = args?['storeId']?.toString() ?? '';

            if (chatId == null) {
              return MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(child: Text("❌ Chat ID tidak ditemukan")),
                ),
              );
            }

            return MaterialPageRoute(
              builder: (_) => ChatRoomScreen(
                chatId: chatId,
                peerName: peerName,
                storeId: storeId,
              ),
            );
          }

          if (settings.name == '/owner-kunjungi-toko') {
            final args = settings.arguments as Map<String, dynamic>?;
            final storeId = args?['storeId'];

            if (storeId == null) {
              return MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(child: Text("❌ storeId tidak ditemukan")),
                ),
              );
            }

            return MaterialPageRoute(
              builder: (_) => KunjungiTokoScreen(storeId: storeId),
            );
          }

          return null;
        },

        onUnknownRoute: (settings) => MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text("Halaman tidak ditemukan (404)")),
          ),
        ),
      ),
    );
  }
}

/// Stateful widget yang mendengarkan perubahan auth dan memberi tahu AdminProvider.
/// Ini memastikan status admin di-set segera setelah user login (atau logout).
class AuthStateListener extends StatefulWidget {
  final Widget child;
  const AuthStateListener({required this.child, super.key});

  @override
  State<AuthStateListener> createState() => _AuthStateListenerState();
}

class _AuthStateListenerState extends State<AuthStateListener> {
  late final Stream<User?> _authStream;
  StreamSubscription<User?>? _sub;

  @override
  void initState() {
    super.initState();
    _authStream = FirebaseAuth.instance.userChanges();
    // delay subscribe sampai after build agar context provider sudah tersedia
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final adminProv = Provider.of<AdminProvider>(context, listen: false);
      _sub = _authStream.listen((user) async {
        adminProv.checkAndSetAdmin(user);

        if (user != null) {
          await context.read<StoreProfileProvider>().loadFromPrefsIfExists();
        }
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
