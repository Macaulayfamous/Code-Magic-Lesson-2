import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mac_store_app/models/product.dart';
import 'package:mac_store_app/provider/cart_provider.dart';
import 'package:mac_store_app/provider/favorite_provider.dart';
import 'package:mac_store_app/services/manage_http_response.dart';
import 'package:mac_store_app/views/screens/detail/screens/product_detail_screen.dart';
import 'package:share_plus/share_plus.dart';

class ProductItemWidget extends ConsumerStatefulWidget {
  final Product product;

  const ProductItemWidget({super.key, required this.product});

  @override
  ConsumerState<ProductItemWidget> createState() => _ProductItemWidgetState();
}

class _ProductItemWidgetState extends ConsumerState<ProductItemWidget> {
  StreamSubscription<Map>? _branchSub;

  @override
  void initState() {
    super.initState();
    _listenToBranchDeepLinks();
  }

  /// Listen to Branch links clicked from outside (same as profile example)
  void _listenToBranchDeepLinks() {
    _branchSub = FlutterBranchSdk.listSession().listen(
      (data) {
        print('Branch session data: $data');

        if (data.containsKey('+clicked_branch_link') &&
            data['+clicked_branch_link'] == true) {
          String? productId = data['product_id'];

          if (productId != null && productId == widget.product.id) {
            // ✅ Navigate to ProductDetailScreen using the existing Product object
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: widget.product),
              ),
            );
          }
        }
      },
      onError: (error) {
        print('Branch session error: $error');
      },
    );
  }

  /// Generate and share Branch link for product (same pattern as profile)
  Future<void> _shareProduct(Product product) async {
    try {
      // 1️⃣ Minimal Branch object — only product_id
      final BranchUniversalObject buo = BranchUniversalObject(
        canonicalIdentifier: 'product/${product.id}',
        title: product.productName,
        contentMetadata: BranchContentMetaData()
          ..addCustomMetadata('product_id', product.id), // only essential info
      );

      // 2️⃣ Lightweight link properties
      final BranchLinkProperties lp = BranchLinkProperties(
        channel: 'flutter_app',
        feature: 'product_share',
        stage: 'new_user',
      );

      // 3️⃣ Generate short link
      final BranchResponse response = await FlutterBranchSdk.getShortUrl(
        buo: buo,
        linkProperties: lp,
      );

      if (response.success && response.result.isNotEmpty) {
        print('✅ Branch link generated: ${response.result}');
        await Share.share('Check out this product: ${response.result}');
      } else {
        print('❌ Failed to generate link: ${response.errorMessage}');
        showSnackBar(context, 'Failed to generate share link');
      }
    } catch (e) {
      print('❌ Branch share exception: $e');
      showSnackBar(context, 'Error generating Branch link');
    }
  }

  @override
  void dispose() {
    _branchSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartProviderData = ref.read(cartProvider.notifier);
    final cartData = ref.watch(cartProvider);
    final isInCart = cartData.containsKey(widget.product.id);
    final favoriteProviderData = ref.read(favoriteProvider.notifier);
    ref.watch(favoriteProvider);
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return ProductDetailScreen(product: widget.product);
            },
          ),
        );
      },
      child: Container(
        width: 170,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 170,
              decoration: BoxDecoration(
                color: const Color(0xffF2F2F2),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Stack(
                children: [
                  Image.network(
                    widget.product.images[0],
                    height: 170,
                    width: 170,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    top: 5,
                    right: 0,
                    child: InkWell(
                      onTap: () {
                        favoriteProviderData.addProductToFavorite(
                          productName: widget.product.productName,
                          productPrice: widget.product.productPrice,
                          category: widget.product.category,
                          image: widget.product.images,
                          vendorId: widget.product.vendorId,
                          productQuantity: widget.product.quantity,
                          quantity: 1,
                          productId: widget.product.id,
                          description: widget.product.description,
                          fullName: widget.product.fullName,
                        );

                        showSnackBar(
                          context,
                          'added ${widget.product.productName}',
                        );
                      },
                      child:
                          favoriteProviderData.getFavoriteItems.containsKey(
                            widget.product.id,
                          )
                          ? Icon(Icons.favorite, color: Colors.red)
                          : const Icon(Icons.favorite_border),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 50,
                    child: InkWell(
                      onTap: () => _shareProduct(widget.product),
                      child: const Icon(
                        Icons.share,
                        color: Colors.blue,
                        size: 28,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: isInCart
                          ? null
                          : () {
                              cartProviderData.addProductToCart(
                                productName: widget.product.productName,
                                productPrice: widget.product.productPrice,
                                category: widget.product.category,
                                image: widget.product.images,
                                vendorId: widget.product.vendorId,
                                productQuantity: widget.product.quantity,
                                quantity: 1,
                                productId: widget.product.id,
                                description: widget.product.description,
                                fullName: widget.product.fullName,
                              );

                              showSnackBar(context, widget.product.productName);
                            },
                      child: Image.asset(
                        'assets/icons/cart.png',
                        height: 26,
                        width: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              widget.product.productName,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.montserrat(
                fontSize: 14,
                color: const Color(0xFF212121),
                fontWeight: FontWeight.bold,
              ),
            ),
            widget.product.averageRating == 0
                ? const SizedBox()
                : Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        widget.product.averageRating.toStringAsFixed(1),
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
            Text(
              widget.product.category,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: const Color(0xff868D94),
              ),
            ),
            Text(
              '\$${widget.product.productPrice.toStringAsFixed(2)}',
              style: GoogleFonts.montserrat(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
