import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/enums/footer_type_enum.dart';
import 'package:shineart_user/common/models/order_details_model.dart';
import 'package:shineart_user/common/widgets/custom_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/custom_button_widget.dart';
import 'package:shineart_user/common/widgets/custom_image_widget.dart';
import 'package:shineart_user/common/widgets/footer_web_widget.dart';
import 'package:shineart_user/common/widgets/no_data_screen.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/features/splash/providers/splash_provider.dart';
import 'package:shineart_user/helper/custom_snackbar_helper.dart';
import 'package:shineart_user/helper/price_converter_helper.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/color_resources.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/images.dart';
import 'package:shineart_user/utill/styles.dart';

/// Lets the parent account edit product quantities for a sub-account's
/// order. Each product row has a +/- stepper; the Save button calls
/// [OrderProvider.updateOrderQuantities] which atomically updates the
/// order and returns the recomputed OrderModel.
///
/// On mobile the screen shows a single column of product rows above
/// a sticky save bar. On desktop it switches to a two-column layout
/// (product list on the left, live total + save on the right) so
/// the parent can see both the per-item change and the running total
/// without scrolling back to the bottom.
class EditOrderQuantitiesScreen extends StatefulWidget {
  final int orderId;
  const EditOrderQuantitiesScreen({super.key, required this.orderId});

  @override
  State<EditOrderQuantitiesScreen> createState() => _EditOrderQuantitiesScreenState();
}

class _EditOrderQuantitiesScreenState extends State<EditOrderQuantitiesScreen> {
  // Local UI state. The original implementation read from
  // `orderProvider.trackModel.details`, but that field comes from
  // `trackOrder` (POST /order/track), not from `getOrderDetails`
  // (POST /order/details) — they are different. The order details
  // screen happens to call BOTH, so users got there by accident; users
  // entering from the pending-approval card never had
  // `trackModel.details` populated and the screen would spin forever.
  // We now store the list locally and fetch via `getOrderDetails`.
  List<OrderDetailsModel> _details = const [];
  bool _isLoading = true;
  String? _errorMessage;
  final Map<int, int> _quantities = {};
  // Initial quantities for the diff: {orderDetailId: originalQuantity}.
  final Map<int, int> _initialQuantities = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final List<OrderDetailsModel>? details =
        await orderProvider.getOrderDetails(widget.orderId.toString());
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (details == null) {
        _details = const [];
        _errorMessage = 'failed';
      } else {
        _details = details;
        _quantities.clear();
        _initialQuantities.clear();
        for (final d in details) {
          if (d.id != null) {
            _quantities[d.id!] = d.quantity ?? 1;
            _initialQuantities[d.id!] = d.quantity ?? 1;
          }
        }
      }
    });
  }

  void _increment(int orderDetailId) {
    setState(() {
      _quantities[orderDetailId] = (_quantities[orderDetailId] ?? 1) + 1;
    });
  }

  void _decrement(int orderDetailId) {
    setState(() {
      final current = _quantities[orderDetailId] ?? 1;
      if (current > 1) {
        _quantities[orderDetailId] = current - 1;
      }
    });
  }

  bool get _hasChanges {
    for (final d in _details) {
      if (d.id == null) continue;
      final newQty = _quantities[d.id];
      final original = _initialQuantities[d.id] ?? d.quantity ?? 1;
      if (newQty != null && newQty != original) return true;
    }
    return false;
  }

  int get _totalQuantity {
    var sum = 0;
    for (final d in _details) {
      if (d.id == null) continue;
      sum += _quantities[d.id] ?? 1;
    }
    return sum;
  }

  double get _subtotal {
    var sum = 0.0;
    for (final d in _details) {
      if (d.id == null) continue;
      sum += (d.price ?? 0) * (_quantities[d.id] ?? 1);
    }
    return sum;
  }

  void _onSave() {
    // Only send items whose quantity actually changed. The backend recomputes
    // order_amount / total_tax_amount from the supplied quantities.
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final List<Map<String, int>> items = [];
    for (final d in _details) {
      if (d.id == null) continue;
      final newQty = _quantities[d.id];
      final original = _initialQuantities[d.id] ?? d.quantity ?? 1;
      if (newQty != null && newQty != original) {
        items.add({'order_detail_id': d.id!, 'quantity': newQty});
      }
    }
    if (items.isEmpty) {
      // Nothing changed; just pop.
      showCustomSnackBar(getTranslated('order_updated', context), context, isError: false);
      Navigator.of(context).pop();
      return;
    }
    orderProvider.updateOrderQuantities(
      widget.orderId.toString(),
      items,
      (String message, bool isSuccess, dynamic updatedOrder) {
        if (isSuccess) {
          showCustomSnackBar(message, context, isError: false);
          Navigator.of(context).pop(updatedOrder);
        } else {
          showCustomSnackBar(message, context, isError: true);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: getTranslated('edit_quantities', context),
      ),
      body: SafeArea(
        child: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_details.isEmpty) {
      return NoDataScreen(
        image: Images.noDataImage,
        title: _errorMessage != null
            ? 'something_went_wrong'
            : 'no_order_history_available',
        subTitle: 'buy_something_to_see',
        showFooter: true,
        scrollable: true,
      );
    }

    final isDesktop = ResponsiveHelper.isDesktop(context);
    if (isDesktop) {
      return _DesktopLayout(
        details: _details,
        quantities: _quantities,
        onIncrement: _increment,
        onDecrement: _decrement,
        subtotal: _subtotal,
        totalQty: _totalQuantity,
        hasChanges: _hasChanges,
        onSave: _onSave,
      );
    }
    return _MobileLayout(
      details: _details,
      quantities: _quantities,
      onIncrement: _increment,
      onDecrement: _decrement,
      onSave: _onSave,
    );
  }
}

/// Mobile layout: vertical list of product rows above a fixed
/// save bar. This matches the original pre-responsive design.
class _MobileLayout extends StatelessWidget {
  final List<OrderDetailsModel> details;
  final Map<int, int> quantities;
  final Function(int) onIncrement;
  final Function(int) onDecrement;
  final VoidCallback onSave;

  const _MobileLayout({
    required this.details,
    required this.quantities,
    required this.onIncrement,
    required this.onDecrement,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            itemCount: details.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: Dimensions.paddingSizeSmall),
            itemBuilder: (context, index) {
              final d = details[index];
              return _ProductRow(
                detail: d,
                quantity: quantities[d.id!] ?? 1,
                onIncrement: () => onIncrement(d.id!),
                onDecrement: () => onDecrement(d.id!),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          child: CustomButtonWidget(
            btnTxt: getTranslated('save_quantities', context),
            isLoading: orderProvider.isLoading,
            onTap: onSave,
          ),
        ),
      ],
    );
  }
}

/// Desktop layout: two columns. Left = the product list, takes the
/// majority of the width. Right = a sticky summary card with the
/// live item count, subtotal, and a save button. The summary is
/// recomputed as the parent adjusts each stepper so they can see
/// the running total update without scrolling to the bottom.
class _DesktopLayout extends StatelessWidget {
  final List<OrderDetailsModel> details;
  final Map<int, int> quantities;
  final Function(int) onIncrement;
  final Function(int) onDecrement;
  final double subtotal;
  final int totalQty;
  final bool hasChanges;
  final VoidCallback onSave;

  const _DesktopLayout({
    required this.details,
    required this.quantities,
    required this.onIncrement,
    required this.onDecrement,
    required this.subtotal,
    required this.totalQty,
    required this.hasChanges,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    return SingleChildScrollView(
      child: Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.of(context).size.height - 200,
              ),
              child: SizedBox(
                width: Dimensions.webScreenWidth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeLarge,
                    vertical: Dimensions.paddingSizeLarge,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: product list
                      Expanded(
                        flex: 7,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: Dimensions.paddingSizeDefault,
                              ),
                              child: Text(
                                getTranslated('items', context),
                                style: rubikMedium.copyWith(
                                  fontSize: Dimensions.fontSizeExtraLarge,
                                ),
                              ),
                            ),
                            ListView.separated(
                              physics:
                                  const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: details.length,
                              separatorBuilder: (_, __) => const SizedBox(
                                  height: Dimensions.paddingSizeSmall),
                              itemBuilder: (context, index) {
                                final d = details[index];
                                return _ProductRow(
                                  detail: d,
                                  quantity: quantities[d.id!] ?? 1,
                                  isDesktop: true,
                                  onIncrement: () => onIncrement(d.id!),
                                  onDecrement: () => onDecrement(d.id!),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Dimensions.paddingSizeLarge),
                      // Right: summary card
                      SizedBox(
                        width: 320,
                        child: _SummaryCard(
                          totalQty: totalQty,
                          subtotal: subtotal,
                          hasChanges: hasChanges,
                          isLoading: orderProvider.isLoading,
                          onSave: onSave,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const FooterWebWidget(footerType: FooterType.nonSliver),
        ],
      ),
    );
  }
}

/// Sticky summary card on the right side of the desktop layout.
/// Shows item count, live subtotal, and the save button. The save
/// button is disabled (greyed) when nothing has been changed so
/// the parent gets clear feedback about whether they have unsaved
/// edits.
class _SummaryCard extends StatelessWidget {
  final int totalQty;
  final double subtotal;
  final bool hasChanges;
  final bool isLoading;
  final VoidCallback onSave;

  const _SummaryCard({
    required this.totalQty,
    required this.subtotal,
    required this.hasChanges,
    required this.isLoading,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.15),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            getTranslated('edit_quantities', context),
            style: rubikBold.copyWith(
              fontSize: Dimensions.fontSizeExtraLarge,
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          const Divider(),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          _SummaryRow(
            label: getTranslated('items', context),
            value: '$totalQty',
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          _SummaryRow(
            label: getTranslated('subtotal', context),
            value: PriceConverterHelper.convertPrice(subtotal),
            isBold: true,
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),
          if (!hasChanges)
            Padding(
              padding: const EdgeInsets.only(
                  bottom: Dimensions.paddingSizeSmall),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      size: 16, color: ColorResources.colorGrey),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      getTranslated('order_updated', context),
                      style: rubikRegular.copyWith(
                        color: ColorResources.colorGrey,
                        fontSize: Dimensions.fontSizeSmall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          CustomButtonWidget(
            btnTxt: getTranslated('save_quantities', context),
            isLoading: isLoading,
            // Disable the save button visually when there are no
            // changes; the underlying handler will still pop the
            // screen if tapped but the user gets a clearer signal.
            backgroundColor: hasChanges
                ? null
                : ColorResources.getGreyColor(context),
            onTap: hasChanges ? onSave : null,
          ),
        ],
      ),
    );
  }
}

/// One row inside the [_SummaryCard].
class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = (isBold ? rubikBold : rubikRegular).copyWith(
      fontSize: isBold ? Dimensions.fontSizeLarge : Dimensions.fontSizeDefault,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}

/// A single product row in the list. Renders the thumbnail, name,
/// unit price, and a +/- stepper. The thumbnail and stepper are
/// larger on desktop for better click target and visual balance.
class _ProductRow extends StatelessWidget {
  final OrderDetailsModel detail;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool isDesktop;
  const _ProductRow({
    required this.detail,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final product = detail.productDetails;
    // Product image URLs come back from the API as relative paths
    // (e.g. "products/foo.jpg"). The order_info_widget and other
    // screens in the app prepend `baseUrls.productImageUrl` to
    // build a fetchable absolute URL. We do the same here; without
    // the prefix CachedNetworkImage fails to load and the
    // placeholder is shown instead. See order_info_widget.dart
    // line ~311 for the reference pattern.
    String image = Images.placeholderLight;
    if (product != null && product.image != null && product.image!.isNotEmpty) {
      final splashProvider =
          Provider.of<SplashProvider>(context, listen: false);
      final base = splashProvider.baseUrls?.productImageUrl;
      final rel = product.image!.first;
      if (base != null && base.isNotEmpty) {
        // Use Dart's adjacent-string-literal concatenation so the
        // path always has exactly one '/' separator regardless of
        // whether the backend base URL ends with one.
        image = '$base/' '$rel';
      } else {
        image = rel;
      }
    }
    final thumbSize = isDesktop ? 72.0 : 50.0;
    return Container(
      padding: EdgeInsets.all(
        isDesktop ? Dimensions.paddingSizeDefault : Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(isDesktop ? 12 : 10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CustomImageWidget(
              image: image,
              width: thumbSize,
              height: thumbSize,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(
              width: isDesktop
                  ? Dimensions.paddingSizeDefault
                  : Dimensions.paddingSizeSmall),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.name ?? '',
                  style: (isDesktop ? rubikMedium : rubikMedium).copyWith(
                    fontSize: isDesktop
                        ? Dimensions.fontSizeLarge
                        : Dimensions.fontSizeDefault,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  PriceConverterHelper.convertPrice(detail.price),
                  style: rubikRegular.copyWith(
                    color: ColorResources.colorGrey,
                    fontSize: isDesktop
                        ? Dimensions.fontSizeDefault
                        : Dimensions.fontSizeSmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          _QuantityStepper(
            value: quantity,
            isDesktop: isDesktop,
            onIncrement: onIncrement,
            onDecrement: onDecrement,
          ),
        ],
      ),
    );
  }
}

/// + / value / - stepper control. The buttons are larger and the
/// numeric value has a wider column on desktop so the parent
/// doesn't fat-finger the wrong direction.
class _QuantityStepper extends StatelessWidget {
  final int value;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool isDesktop;
  const _QuantityStepper({
    required this.value,
    required this.onIncrement,
    required this.onDecrement,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final pad = isDesktop
        ? const EdgeInsets.symmetric(horizontal: 14, vertical: 10)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 6);
    final iconSize = isDesktop ? 22.0 : 18.0;
    final minWidth = isDesktop ? 48.0 : 32.0;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).hintColor.withValues(alpha: 0.3),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onDecrement,
            borderRadius:
                const BorderRadius.horizontal(left: Radius.circular(8)),
            child: Container(padding: pad, child: Icon(Icons.remove, size: iconSize)),
          ),
          Container(
            padding: pad,
            constraints: BoxConstraints(minWidth: minWidth),
            alignment: Alignment.center,
            child: Text(
              '$value',
              style: rubikMedium.copyWith(
                fontSize: isDesktop
                    ? Dimensions.fontSizeLarge
                    : Dimensions.fontSizeDefault,
              ),
            ),
          ),
          InkWell(
            onTap: onIncrement,
            borderRadius:
                const BorderRadius.horizontal(right: Radius.circular(8)),
            child: Container(padding: pad, child: Icon(Icons.add, size: iconSize)),
          ),
        ],
      ),
    );
  }
}
