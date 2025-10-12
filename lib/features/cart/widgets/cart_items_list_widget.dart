import 'package:flutter/material.dart';
import 'package:myapp/features/cart/widgets/product_card.dart';
import 'package:myapp/features/shop/logic/shop_logic.dart';
import 'package:myapp/shared/model/shop.dart';
import 'package:myapp/shared/widgets/common/app_spacing.dart';
import 'package:provider/provider.dart';

// Mock shops data
final List<Shop> mockShops = [
  Shop(
    shopId: 'shop_1',
    owner: 'Nguyễn Văn A',
    shopName: 'Pet Care Center',
    description: 'Trung tâm chăm sóc thú cưng hàng đầu',
    status: true,
    workingDays: 'Thứ 2 - Chủ nhật',
  ),
  Shop(
    shopId: 'shop_2',
    owner: 'Trần Thị B',
    shopName: 'Happy Pet Store',
    description: 'Cửa hàng thú cưng và phụ kiện',
    status: true,
    workingDays: 'Thứ 2 - Thứ 7',
  ),
  Shop(
    shopId: 'shop_3',
    owner: 'Lê Văn C',
    shopName: 'Veterinary Clinic Plus',
    description: 'Phòng khám thú y chuyên nghiệp',
    status: true,
    workingDays: 'Thứ 2 - Chủ nhật',
  ),
  Shop(
    shopId: 'shop_4',
    owner: 'Phạm Thị D',
    shopName: 'Pet Food Paradise',
    description: 'Chuyên cung cấp thức ăn thú cưng cao cấp',
    status: true,
    workingDays: 'Thứ 2 - Thứ 6',
  ),
  Shop(
    shopId: 'shop_5',
    owner: 'Hoàng Văn E',
    shopName: 'Pet Grooming Spa',
    description: 'Dịch vụ spa và làm đẹp cho thú cưng',
    status: true,
    workingDays: 'Thứ 3 - Chủ nhật',
  ),
];

class CartItemsListWidget extends StatefulWidget {
  final CartService cartService;

  const CartItemsListWidget({super.key, required this.cartService});

  @override
  State<CartItemsListWidget> createState() => _CartItemsListWidgetState();
}

class _CartItemsListWidgetState extends State<CartItemsListWidget> {
  // Method to get shop name from shopId
  String _getShopName(String shopId) {
    final shop = mockShops.firstWhere(
      (shop) => shop.shopId == shopId,
      orElse: () => Shop(
        shopId: shopId,
        owner: '',
        shopName: 'Unknown Shop',
        description: '',
        status: true,
        workingDays: '',
      ),
    );
    return shop.shopName;
  }

  // Group cart items by shop
  Map<String, List<dynamic>> _groupItemsByShop(List<dynamic> cartItems) {
    final groupedItems = <String, List<dynamic>>{};

    for (final item in cartItems) {
      final shopId = item.productMeta?['shopId'] ?? 'unknown';
      final shopName = _getShopName(shopId);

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
