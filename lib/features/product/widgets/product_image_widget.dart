import 'package:shineart_user/common/models/product_model.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/features/cart/providers/cart_provider.dart';
import 'package:shineart_user/features/product/providers/product_provider.dart';
import 'package:shineart_user/features/splash/providers/splash_provider.dart';
import 'package:shineart_user/common/widgets/custom_image_widget.dart';
import 'package:shineart_user/common/widgets/custom_zoom_widget.dart';
import 'package:shineart_user/common/widgets/wish_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProductImageWidget extends StatelessWidget {
  final Product? productModel;
  const ProductImageWidget({super.key, required this.productModel});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, product, child) {
        return Stack(
          children: [
            SizedBox(
              height: ResponsiveHelper.isDesktop(context) ? MediaQuery.of(context).size.height * 0.5 : MediaQuery.of(context).size.height * 0.4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: CustomZoomWidget(
                  child: CustomImageWidget(
                    image: '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.productImageUrl}/${product.product!.image![Provider.of<CartProvider>(context, listen: false).productSelect]}',
                    fit: ResponsiveHelper.isTab(context) ? BoxFit.fitHeight : BoxFit.cover,
                    width: MediaQuery.of(context).size.width,
                  ),
                ),
              ),
            ),
            // Positioned(
            //   top: 10, // Position from the top
            //   left: 10, // Position from the left
            //   child: SizedBox(
            //     width: 50, // Small width for the logo
            //     height: 50, // Small height for the logo
            //     child: Image.asset(
            //       'assets/image/logo.jpg',
            //       fit: BoxFit.contain, // Ensure the logo fits within the SizedBox
            //     ),
            //   ),
            // ),

            Positioned.fill(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, // Number of columns for watermarks
                  childAspectRatio: 1.0, // Aspect ratio of each watermark cell
                  crossAxisSpacing: 10.0, // Spacing between watermarks horizontally
                  mainAxisSpacing: 10.0, // Spacing between watermarks vertically
                ),
                itemCount: 9, // Total number of watermarks (3x3 grid)
                itemBuilder: (BuildContext context, int index) {
                  return Opacity(
                    opacity: 0.2, // Watermark opacity
                    child: Transform.rotate(
                      angle: -0.785398, // -45 degrees in radians (clockwise rotation)
                      child: Text(
                        "Shine Art", // Watermark text (can be customized)
                        style: TextStyle(
                          fontSize: 20, // Font size of the watermark
                          color: Colors.black.withOpacity(0.5), // Color of the watermark with transparency
                          fontWeight: FontWeight.bold, // Font weight of the watermark
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Positioned(
              right: 15, bottom: 15,
              child: WishButtonWidget(product: productModel, countVisible: true),
            ),

          ],
        );
      }
    );
  }
}
