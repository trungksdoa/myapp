import 'package:flutter/material.dart';
import 'package:myapp/features/cart/widgets/product_card.dart';
import 'package:myapp/features/shop/logic/shop_logic.dart';
import 'package:myapp/shared/widgets/common/app_spacing.dart';
import 'package:provider/provider.dart';

class CartItemsListWidget extends StatefulWidget {
  final CartService cartService;

  const CartItemsListWidget({super.key, required this.cartService});

  @override
  State<CartItemsListWidget> createState() => _CartItemsListWidgetState();
}

class _CartItemsListWidgetState extends State<CartItemsListWidget> {
  // Group cart items by shop
  Map<String, List<dynamic>> _groupItemsByShop(List<dynamic> cartItems) {
    final groupedItems = <String, List<dynamic>>{};

    for (final item in cartItems) {
      final shopName = item.productMeta?["shopName"] ?? 'Unknown Shop';

      if (!groupedItems.containsKey(shopName)) {
        groupedItems[shopName] = [];
      }
      groupedItems[shopName]!.add(item);
    }

    return groupedItems;
  }

  @override
  Widget build(BuildContext context) {
    return Selector<CartService, int>(
      selector: (context, cartService) => cartService.getCartCount(),
      builder: (context, cartCount, child) {
        final cartItems = widget.cartService.getCartItems();
        final groupedItems = _groupItemsByShop(cartItems);

        return SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            // Shop sections
            final shopNames = groupedItems.keys.toList();
            final currentShopName = shopNames[index];
            final shopItems = groupedItems[currentShopName]!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Shop header
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  color: Colors.grey[100],
                  child: Row(
                    children: [
                      Icon(Icons.store, size: 20, color: Colors.grey[700]),
                      AppSpacing.horizontal(8),
                      Text(
                        currentShopName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                // Shop items - only product cards
                ...shopItems.map((cartItem) {
                  return ProductCard(
                    cartItem: cartItem,
                    cartService: widget.cartService,
                  );
                }),
              ],
            );
          }, childCount: groupedItems.length),
        );
      },
    );
  }
}
