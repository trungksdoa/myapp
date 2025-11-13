import 'package:flutter/material.dart';
import 'package:myapp/shared/widgets/common/custom_card.dart';
import 'package:myapp/shared/widgets/common/custom_text.dart';
import 'package:myapp/shared/widgets/common/app_spacing.dart';
import 'package:myapp/features/shop/interface/shop-interface.dart';
import 'package:myapp/features/shop/screen/shop_category_screen.dart';

class ShopRoutingScreen extends StatelessWidget {
  final Shop shop;

  const ShopRoutingScreen({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
        ),
        title: Text(
          shop.name,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;
            final isSmallScreen = screenHeight < 600;

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: screenHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.all(isSmallScreen ? 16.0 : 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            SizedBox(height: isSmallScreen ? 20 : 40),
                            // Welcome section
                            CustomText.body(
                              text: 'Chọn loại sản phẩm',
                              color: Colors.grey.shade600,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: isSmallScreen ? 30 : 60),
                          ],
                        ),

                        // Service options section
                        Column(
                          children: [
                            // Product option
                            _buildOptionCard(
                              context: context,
                              title: 'Sản Phẩm',
                              subtitle:
                                  'Thức ăn, đồ chơi, phụ kiện, thuốc cho thú cưng',
                              icon: Icons.shopping_bag,
                              color: Colors.orange,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ShopCategoryScreen(
                                    shopId: shop.id,
                                    shopName: shop.name,
                                    categoryType: 'product',
                                  ),
                                ),
                              ),
                              isSmallScreen: isSmallScreen,
                            ),
                          ],
                        ),

                        // Bottom text
                        Column(
                          children: [
                            SizedBox(height: isSmallScreen ? 20 : 40),
                            CustomText.caption(
                              text:
                                  'Bạn có thể chuyển đổi giữa các loại bất kỳ lúc nào',
                              color: Colors.grey.shade500,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: isSmallScreen ? 15 : 20),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool isSmallScreen = false,
  }) {
    return CustomCard(
      onTap: onTap,
      backgroundColor: Colors.white,
      borderRadius: 16.0,
      elevation: 4,
      child: Container(
        padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
        child: Row(
          children: [
            // Icon container
            Container(
              width: isSmallScreen ? 50 : 60,
              height: isSmallScreen ? 50 : 60,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: isSmallScreen ? 24 : 30, color: color),
            ),
            SizedBox(width: isSmallScreen ? 16 : 20),

            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomText.subtitle(text: title, color: Colors.black87),
                  AppSpacing.verticalXS,
                  CustomText.caption(
                    text: subtitle,
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
            ),

            // Arrow icon
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey.shade400,
              size: isSmallScreen ? 16 : 20,
            ),
          ],
        ),
      ),
    );
  }
}
