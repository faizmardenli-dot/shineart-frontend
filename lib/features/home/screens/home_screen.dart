import 'package:shineart_user/common/enums/footer_type_enum.dart';
import 'package:shineart_user/common/enums/product_filter_type_enum.dart';
import 'package:shineart_user/common/widgets/custom_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/footer_web_widget.dart';
import 'package:shineart_user/common/widgets/home_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/product_filter_popup_widget.dart';
import 'package:shineart_user/common/widgets/title_widget.dart';
import 'package:shineart_user/features/auth/providers/auth_provider.dart';
import 'package:shineart_user/features/category/providers/category_provider.dart';
import 'package:shineart_user/features/home/enums/banner_type_enum.dart';
import 'package:shineart_user/features/home/providers/banner_provider.dart';
import 'package:shineart_user/features/flash_sale/providers/flash_sale_provider.dart';
import 'package:shineart_user/features/home/widgets/category_widget.dart';
import 'package:shineart_user/features/home/widgets/feature_category_widget.dart';
import 'package:shineart_user/features/home/widgets/flash_sale_widget.dart';
import 'package:shineart_user/features/home/widgets/main_slider_widget.dart';
import 'package:shineart_user/features/home/widgets/new_arrival_widget.dart';
import 'package:shineart_user/features/home/widgets/offer_product_widget.dart';
import 'package:shineart_user/features/home/widgets/product_list_widget.dart';
import 'package:shineart_user/features/home/widgets/video_banner_widget.dart';
import 'package:shineart_user/features/home/widgets/features_bar_widget.dart';
import 'package:shineart_user/features/menu/widgets/options_widget.dart';
import 'package:shineart_user/features/product/providers/product_provider.dart';
import 'package:shineart_user/features/profile/providers/profile_provider.dart';
import 'package:shineart_user/features/splash/providers/splash_provider.dart';
import 'package:shineart_user/features/wishlist/providers/wishlist_provider.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:web_browser_detect/web_browser_detect.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();

  static Future<void> loadData(BuildContext context, bool reload) async {
    final CategoryProvider categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
    final BannerProvider bannerProvider = Provider.of<BannerProvider>(context, listen: false);
    final ProductProvider productProvider = Provider.of<ProductProvider>(context, listen: false);
    final SplashProvider splashProvider = Provider.of<SplashProvider>(context, listen: false);
    final WishListProvider wishListProvider = Provider.of<WishListProvider>(context, listen: false);
    final FlashSaleProvider flashSaleProvider = Provider.of<FlashSaleProvider>(context, listen: false);
    final ProfileProvider profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    final AuthProvider authProvider = Provider.of<AuthProvider>(context, listen: false);




    if(reload){
      splashProvider.initConfig();
      splashProvider.getDeliveryInfo();
    }

    splashProvider.getPolicyPage(reload: reload);

    if(authProvider.isLoggedIn() && (profileProvider.userInfoModel == null || reload)) {
       profileProvider.getUserInfo();
    }
    if(authProvider.isLoggedIn()){
       wishListProvider.getWishList();
    }



    categoryProvider.getFeatureCategories(reload, isUpdate: reload);
    categoryProvider.getCategoryList(reload);
    bannerProvider.getBannerList(reload);
    productProvider.getOfferProductList(reload);
    productProvider.getLatestProductList(1, isUpdate: reload);
    flashSaleProvider.getFlashSaleProducts(1, reload);
    productProvider.getNewArrivalProducts(1, reload);


  }


}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> drawerGlobalKey = GlobalKey();
  ProductFilterType? filterType;
  final ScrollController scrollController = ScrollController();
  final ScrollController newArrivalScrollController = ScrollController();



  @override
  Widget build(BuildContext context) {

    return SafeArea(
      child: Scaffold(
        key: drawerGlobalKey,
        endDrawerEnableOpenDragGesture: false,
        drawer: ResponsiveHelper.isTab(context) ? const Drawer(child: OptionsWidget(onTap: null)) : const SizedBox(),
        appBar: const CustomAppBarWidget(onlyDesktop: true, space: 0),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            RouteHelper.getDashboardRoute(context, 'cart', action: RouteAction.push); // Navigate to order screen
          },
          backgroundColor: Theme.of(context).primaryColor,
          child: Icon(Icons.shopping_cart, color: Theme.of(context).cardColor),
        ),
        body: RefreshIndicator(
          color: Theme.of(context).secondaryHeaderColor,
          onRefresh: () async {
            filterType = null;
            Provider.of<ProductProvider>(context, listen: false).offset = 1;
            await HomeScreen.loadData(context, true);
          },
          backgroundColor: Theme.of(context).primaryColor,
          child: CustomScrollView(
            controller: scrollController,
            slivers: [
              // App Bar
              ResponsiveHelper.isDesktop(context) ? const SliverToBoxAdapter(child: SizedBox()) : HomeAppBarWidget(drawerGlobalKey: drawerGlobalKey),

              // Welcome Message (New Addition)
              // SliverToBoxAdapter(
              //   child: Consumer<ProfileProvider>(
              //     builder: (context, profileProvider, child) {
              //       if (profileProvider.userInfoModel != null && profileProvider.userInfoModel!.fName != null) {
              //         return Padding(
              //           padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              //           child: Text(
              //             '${getTranslated('hello', context)}, ${profileProvider.userInfoModel!.fName}!',
              //             style: rubikMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
              //           ),
              //         );
              //       }
              //       return const SizedBox();
              //     },
              //   ),
              // ),

              // Search Button
              ResponsiveHelper.isDesktop(context) ? const SliverToBoxAdapter(child: SizedBox()) : SliverPersistentHeader(
                pinned: true,

                delegate: _SliverDelegate(child: Center(
                  child: InkWell(
                    onTap: () => RouteHelper.getSearchRoute(context, action: RouteAction.push),
                    child: Container(
                      height: 60, width: Dimensions.webScreenWidth,
                      color: Theme.of(context).cardColor,
                      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeExtraSmall),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.05)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 3), // changes position of shadow
                            ),
                          ],
                        ),
                        child: Row(children: [
                          Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall), child: Icon(Icons.search, size: 25, color: Theme.of(context).primaryColor,)),
                          Expanded(child: Text(getTranslated('search_for_products', context), style: rubikRegular.copyWith(fontSize: 12))),
                          // Clear button (New Addition)
                          InkWell(
                            onTap: () {
                              // Implement clear search functionality if needed
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                              child: Icon(Icons.clear, size: 20, color: Theme.of(context).hintColor),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
                )),
              ),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    // Top banner: Web & Android -> video. iOS/others -> image slider (Consumer<BannerProvider>)
                    Builder(builder: (context) {
<<<<<<< HEAD
                      // if (kIsWeb) {
                      //   return const VideoBannerWidget();
                      // }
                      // final isAndroid = defaultTargetPlatform == TargetPlatform.android;
                      // if (isAndroid) {
                      //   return const VideoBannerWidget();
                      // }
=======
                      if (kIsWeb) {
                        // Check if the browser is Safari
                        final browser = Browser();
                        if (browser.browserAgent == BrowserAgent.safari) {
                          // Safari: show MainSliderWidget
                          return Consumer<BannerProvider>(builder: (context, bannerProvider, _) {
                            return MainSliderWidget(
                              bannerType: BannerType.primary,
                              bannerList: bannerProvider.bannerList,
                            );
                          });
                        }
                        // Other browsers: show VideoBannerWidget
                        return const VideoBannerWidget();
                      }
                      final isAndroid = defaultTargetPlatform == TargetPlatform.android;
                      if (isAndroid) {
                        return const VideoBannerWidget();
                      }
>>>>>>> e6f0ac0434e6dd10ad035df71bc8353c4501f539
                      // iOS and other platforms (macOS/Windows/Linux): show banner slider
                      return Consumer<BannerProvider>(builder: (context, bannerProvider, _) {
                        return MainSliderWidget(
                          bannerType: BannerType.primary,
                          bannerList: bannerProvider.bannerList,
                        );
                      });
                    }),
                    ResponsiveHelper.isDesktop(context) ? const FeaturesBarWidget() : const SizedBox(),
                    Center(child: SizedBox(
                      width: Dimensions.webScreenWidth,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        // Features Bar
                        const CategoryWidget(),

                        /// Flash Sale
                        const FlashSaleWidget(),

                        /// Banner
                        // ResponsiveHelper.isDesktop(context) ? const SizedBox() : Consumer<BannerProvider>(
                        //   builder: (context, banner, child) {
                        //     return banner.bannerList == null ? const BannerWidget() : banner.bannerList!.isEmpty ? const SizedBox() : const BannerWidget();
                        //   },
                        // ) ,

                        /// Offer Product
                        Consumer<ProductProvider>(
                          builder: (context, offerProduct, child) {
                            return offerProduct.offerProductList == null ? const SizedBox() : offerProduct.offerProductList!.isEmpty
                                ? const SizedBox() : const OfferProductWidget();
                          },
                        ),
                        const SizedBox(height: Dimensions.paddingSizeDefault),

                        /// Campaign
                        if(!ResponsiveHelper.isDesktop(context)) Consumer<BannerProvider>(
                          builder: (context, bannerProvider, _) {
                            return MainSliderWidget(
                              bannerType: BannerType.secondary, bannerList: bannerProvider.secondaryBannerList,
                            );
                          }
                        ),

                        /// New Arrival
                        const NewArrivalWidget(),

                        /// Featured Categories (New Section)
                        Consumer<CategoryProvider>(builder: (context, categoryProvider, _){
                          return categoryProvider.featureCategoryMode != null && (categoryProvider.featureCategoryMode?.featuredData?.isNotEmpty ?? false) ? Column(
                            children: [
                              Padding(
                                padding: ResponsiveHelper.isDesktop(context)
                                    ? const EdgeInsets.only(top: Dimensions.paddingSizeExtraLarge, bottom: Dimensions.paddingSizeLarge)
                                    : const EdgeInsets.fromLTRB(10, 20, 10, 10),
                                child: TitleWidget(
                                  title: getTranslated('featured_categories', context),
                                ),
                              ),
                              SizedBox(
                                height: 540, // Adjust height as needed
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: categoryProvider.featureCategoryMode?.featuredData?.length ?? 0,
                                  itemBuilder: (context, index) => Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
                                    child: FeatureCategoryWidget(
                                      featuredCategory: categoryProvider.featureCategoryMode!.featuredData?[index],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: Dimensions.paddingSizeDefault),
                            ],
                          ) : const SizedBox();
                        }),

                        Consumer<ProductProvider>(builder: (context, productProvider, _) {
                          return Padding(
                              padding: ResponsiveHelper.isDesktop(context)
                                  ? const EdgeInsets.only(top: Dimensions.paddingSizeExtraLarge,bottom: Dimensions.paddingSizeLarge)
                                  : const EdgeInsets.fromLTRB(10, 20, 10, 10),
                            child: TitleWidget(
                              title: getTranslated('all_items', context),
                              leadingButton: ProductFilterPopupWidget(
                                isFilterActive: filterType != null,
                                onSelected: (result){
                                  filterType = result;
                                  productProvider.getLatestProductList(1, filterType: result);
                                },
                              ),
                            ),

                          );
                        }),

                        ProductListWidget(scrollController: scrollController, filterType: filterType),
                        const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                       
                      ]),
                    )),

                  ],
                ),
              ),

              const FooterWebWidget(footerType: FooterType.sliver),

            ],
          ),
        ),
      ),
    );
  }
}


class _SliverDelegate extends SliverPersistentHeaderDelegate {
  Widget child;

  _SliverDelegate({required this.child});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => 50;

  @override
  double get minExtent => 50;

  @override
  bool shouldRebuild(_SliverDelegate oldDelegate) {
    return oldDelegate.maxExtent != 50 || oldDelegate.minExtent != 50 || child != oldDelegate.child;
  }
}
