import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mac_store_app/controllers/auth_controller.dart';
import 'package:mac_store_app/provider/cart_provider.dart';
import 'package:mac_store_app/provider/delivered_order_count_provider.dart';
import 'package:mac_store_app/provider/favorite_provider.dart';
import 'package:mac_store_app/provider/user_provider.dart';
import 'package:mac_store_app/views/screens/detail/screens/order_screen.dart';
import 'package:mac_store_app/views/screens/detail/screens/shipping_address_screen.dart';
import 'package:mac_store_app/views/screens/nav_screens/profileScreen.dart';
import 'package:share_plus/share_plus.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({Key? key}) : super(key: key);

  @override
  _AccountScreenState createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  StreamSubscription<Map>? _branchSub;
  final AuthController _authController = AuthController();

  @override
  void initState() {
    super.initState();
    _listenToBranchDeepLinks();
  }

  // Listen to Branch deep links
  void _listenToBranchDeepLinks() {
    _branchSub = FlutterBranchSdk.listSession().listen(
      (data) {
        print('Branch session data: $data');

        if (data.containsKey('+clicked_branch_link') &&
            data['+clicked_branch_link'] == true) {
          String? userId = data['user_id'];
          if (userId != null) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProfileScreen(userId: userId)),
            );
          }
        }
      },
      onError: (error) {
        print('Branch session error: $error');
      },
    );
  }

  // Generate & share Branch link for profile
  Future<void> _shareProfile(String userId) async {
    BranchUniversalObject buo = BranchUniversalObject(
      canonicalIdentifier: 'profile/$userId',
      title: 'Check out my profile!',
      contentDescription: 'View my profile in the app.',
      contentMetadata: BranchContentMetaData()
        ..addCustomMetadata('user_id', userId),
    );

    BranchLinkProperties lp = BranchLinkProperties(
      channel: 'app',
      feature: 'sharing',
    );

    BranchResponse response = await FlutterBranchSdk.getShortUrl(
      buo: buo,
      linkProperties: lp,
    );

    if (response.success) {
      print('Branch link generated: ${response.result}');
      await Share.share(
        "Hey! Check out my VendorStore profile: ${response.result}\nDownload the app to see more.",
      );
    } else {
      print('Error generating link: ${response.errorMessage}');
    }
  }

  // Show logout dialog
  void showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Are you sure',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          content: Text(
            'Do you really want to logout?',
            style: GoogleFonts.montserrat(
              fontSize: 16,
              color: Colors.grey.shade700,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.montserrat(fontSize: 16, color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                _authController.signOutUSer(context: context, ref: ref);
              },
              child: Text(
                "Logout",
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _branchSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.read(userProvider);
    final buyerId = user!.id;
    final cartData = ref.read(cartProvider);
    final favoriteCount = ref.read(favoriteProvider);

    // Fetch delivered order count
    ref
        .read(deliveredOrderCountProvider.notifier)
        .fetchDeliveredOrderCount(buyerId, context);
    final deliveredCount = ref.watch(deliveredOrderCountProvider);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with background and avatar
            Container(
              height: 450,
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: Image.network(
                      "https://firebasestorage.googleapis.com/v0/b/codeless-app.appspot.com/o/FBrbGWQJqIbpA5ZHEpajYAEh1V93%2Fuploads%2Fimages%2F78dbff80_1dfe_1db2_8fe9_13f5839e17c1_bg2.png?alt=media",
                      width: MediaQuery.of(context).size.width,
                      height: 451,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 30,
                    right: 30,
                    child: Image.asset('assets/icons/not.png', width: 20),
                  ),
                  Align(
                    alignment: const Alignment(0, -0.53),
                    child: CircleAvatar(
                      radius: 65,
                      backgroundImage: NetworkImage(
                        "https://cdn.pixabay.com/photo/2014/04/03/10/32/businessman-310819_1280.png",
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.03),
                    child: Text(
                      user.fullName.isNotEmpty ? user.fullName : 'User',
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0.05, 0.17),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ShippingAddressScreen(),
                          ),
                        );
                      },
                      child: Text(
                        user.state.isNotEmpty ? user.state : 'States',
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  // Stats (Delivered, Favorite, Cart)
                  Align(
                    alignment: const Alignment(0.09, 0.81),
                    child: SizedBox(
                      width: 287,
                      height: 117,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Delivered
                          Positioned(
                            left: 240,
                            top: 66,
                            child: Text(
                              deliveredCount.toString(),
                              style: GoogleFonts.roboto(
                                color: Colors.white,
                                fontSize: 22,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 212,
                            top: 99,
                            child: Text(
                              "Completed",
                              style: GoogleFonts.quicksand(
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          // Favorites
                          Positioned(
                            left: 130,
                            top: 66,
                            child: Text(
                              favoriteCount.length.toString(),
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 22,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 108,
                            top: 99,
                            child: Text(
                              'Favorite',
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                              ),
                            ),
                          ),
                          // Cart
                          Positioned(
                            left: 20,
                            top: 66,
                            child: Text(
                              cartData.length.toString(),
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 22,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 13,
                            top: 99,
                            child: Text(
                              'Cart',
                              style: GoogleFonts.montserrat(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ListTiles
            ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrderScreen()),
                );
              },
              leading: Image.asset('assets/icons/orders.png'),
              title: Text(
                'Track your order',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrderScreen()),
                );
              },
              leading: Image.asset('assets/icons/history.png'),
              title: Text(
                'History',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              onTap: () => showSignOutDialog(context),
              leading: Image.asset('assets/icons/logout.png'),
              title: Text(
                'Logout',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              onTap: () async {
                await _authController.deleteAccount(
                  context: context,
                  id: user.id,
                  ref: ref,
                );
              },
              leading: Image.asset('assets/icons/help.png'),
              title: Text(
                'Delete Account',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
              ),
            ),
            // NEW: Share Profile ListTile
            ListTile(
              onTap: () async {
                await _shareProfile(user.id);
              },
              leading: Icon(Icons.share, color: Colors.black),
              title: Text(
                'Share Profile',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
