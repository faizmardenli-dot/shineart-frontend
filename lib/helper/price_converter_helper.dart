import 'package:shineart_user/common/models/config_model.dart';
import 'package:shineart_user/common/models/product_model.dart';
import 'package:shineart_user/main.dart';
import 'package:flutter/material.dart';
import 'package:shineart_user/features/splash/providers/splash_provider.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:provider/provider.dart';

class PriceConverterHelper {
  /// Routes where prices are allowed to be visible to the user.
  ///
  /// Prices are intentionally hidden across the rest of the website
  /// (product list, product details, cart, checkout, order details,
  /// wallet, etc.) and only shown on the parent's sub-account
  /// approval flows where the price is needed to make a decision:
  ///   * `/orders-pending-approval` — list of sub-account orders
  ///     awaiting parent approval.
  ///   * `/edit-order-quantities`   — parent edits quantities for a
  ///     sub-account order and needs to see the running total.
  ///
  /// Add a new path here only if a new screen requires the parent to
  /// see price information to complete a sub-account workflow.
  static const List<String> _priceVisibleRoutes = [
    '/orders-pending-approval',
    '/edit-order-quantities',
  ];

  /// Returns the current route path (without query string), or `null`
  /// if it cannot be determined.
  ///
  /// We must read from `routeInformationProvider.value.uri` (and not
  /// `routerDelegate.currentConfiguration.uri`) because the app
  /// navigates imperatively via `context.push(...)`. In go_router
  /// 14.x, `currentConfiguration.uri` only reflects declarative
  /// matches — it stays pinned to the last declared route even after
  /// an imperative push. `routeInformationProvider` is kept in sync
  /// for every navigation (push/go/replace) by the router delegate,
  /// so it's the correct source of truth.
  static String? _currentPath() {
    try {
      final router = RouteHelper.goRoutes;
      // Primary: routeInformationProvider tracks the browser URL,
      // which is updated for both declarative and imperative
      // navigations as long as GoRouter.optionURLReflectsImperativeAPIs
      // is true (it is, in main.dart).
      final String fromInfoProvider =
          router.routeInformationProvider.value.uri.path;
      if (fromInfoProvider.isNotEmpty) {
        return fromInfoProvider;
      }
      // Fallback: walk the current match list. The last entry may be
      // an ImperativeRouteMatch — its `matchedLocation` is the full
      // path that was pushed.
      final matches = router.routerDelegate.currentConfiguration.matches;
      if (matches.isNotEmpty) {
        return Uri.parse(matches.last.matchedLocation).path;
      }
    } catch (_) {
      // Router not yet initialised — fail closed (hide prices).
    }
    return null;
  }

  /// Returns true when the current GoRouter path is one of the routes
  /// where prices are allowed to be shown. Safe to call before the
  /// router is fully initialised — it returns `false` (hide prices)
  /// in that case so we never accidentally leak a price.
  static bool get _isPriceVisible {
    final String? path = _currentPath();
    if (path == null) return false;
    return _priceVisibleRoutes.contains(path);
  }

  static String convertPrice(double? price, {double? discount, String? discountType, int asFixed = 2}) {
    // Hide prices on every route except the parent-approval flows
    // listed in [_priceVisibleRoutes]. Returning an empty string
    // keeps the surrounding layout (icon, label, dash) intact while
    // removing the numeric value.
    if (!_isPriceVisible) {
      return '';
    }
    final ConfigModel configModel =  Provider.of<SplashProvider>(Get.context!, listen: false).configModel!;
    if(discount != null && discountType != null){
      if(discountType == 'amount') {
        price = price! - discount;
      }else if(discountType == 'percent') {
        price = price! - ((discount / 100) * price);
      }
    }
    return configModel.currencySymbolPosition == 'left' ? '${configModel.currencySymbol} '
        '${price!.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}':

    '${price!.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}''${configModel.currencySymbol} ';
  }

  static double? convertWithDiscount(double? price, double? discount, String? discountType) {
    if(discountType == 'amount') {
      price = price! - discount!;
    }else if(discountType == 'percent') {
      price = price! - ((discount! / 100) * price);
    }
    return price;
  }

  static double calculation(double amount, double discount, String type, int quantity) {
    double calculatedAmount = 0;
    if(type == 'amount') {
      calculatedAmount = discount * quantity;
    }else if(type == 'percent') {
      calculatedAmount = (discount / 100) * (amount * quantity);
    }
    return calculatedAmount;
  }

  static String percentageCalculation(BuildContext context, double price, double discount, String discountType) {
    return '$discount${discountType == 'percent' ? '%' : Provider.of<SplashProvider>(context, listen: false).configModel!.currencySymbol} OFF';
  }

  static PriceRange getPriceRange(Product product) {
    double? startingPrice;
    double? endingPrice;
    if(product.variations!.isNotEmpty) {
      List<double?> priceList = [];
      for (var variation in product.variations!) {
        priceList.add(variation.price);
      }
      priceList.sort((a, b) => a!.compareTo(b!));
      startingPrice = priceList[0];
      if(priceList[0]! < priceList[priceList.length-1]!) {
        endingPrice = priceList[priceList.length-1];
      }
    }else {
      startingPrice = product.price;

    }
    return PriceRange(startPrice: startingPrice, endPrice: endingPrice);
  }

}