import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/enums/popup_menu_type_enum.dart';
import 'package:shineart_user/common/widgets/cart_count_widget.dart';
import 'package:shineart_user/helper/cart_helper.dart';
import 'package:shineart_user/features/profile/providers/profile_provider.dart';
import 'package:shineart_user/features/wishlist/providers/wishlist_provider.dart';
import 'package:shineart_user/common/widgets/custom_image_widget.dart';
import 'package:shineart_user/common/widgets/on_hover.dart';
import 'package:shineart_user/common/widgets/profile_hover_widget.dart';
import 'package:shineart_user/features/auth/providers/auth_provider.dart';
import 'package:shineart_user/features/cart/providers/cart_provider.dart';
import 'package:shineart_user/features/splash/providers/splash_provider.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/images.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:shineart_user/common/widgets/text_hover_widget.dart';
import 'package:shineart_user/features/home/widgets/side_menu_widget.dart';
import 'package:shineart_user/common/widgets/custom_text_field_widget.dart';
import 'package:shineart_user/features/search/providers/search_provider.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/helper/responsive_helper.dart';

class VideoBannerWidget extends StatefulWidget {
  const VideoBannerWidget({super.key});

  @override
  State<VideoBannerWidget> createState() => _VideoBannerWidgetState();
}

class _VideoBannerWidgetState extends State<VideoBannerWidget> {
  late final VideoPlayerController _controller;
  late final Future<void> _initFuture;
  bool _isSearchExpanded = false;

  @override
  void initState() {
    super.initState();
    const assetPath = 'assets/videos/video.mp4';
    _controller = VideoPlayerController.asset(assetPath);
    _initFuture = _initialize();
  }

  Future<void> _initialize() async {
    try {
      await _controller.initialize();
      if (!mounted) return;
      // Mute first to allow autoplay on web without user gesture, then you can set volume later if desired.
      _controller.setVolume(0);
      await _controller.setLooping(true);
      await _controller.play();
      // Add error/debug listener
      _controller.addListener(() {
        final v = _controller.value;
        if (v.hasError) {
          debugPrint('Video player error: ${v.errorDescription}');
        }
      });
    } on UnimplementedError catch (e) {
      debugPrint('Video initialization error: $e');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<PopupMenuEntry<Object>> _profilePopUpMenuList(BuildContext context) {
    List<PopupMenuEntry<Object>> profilePopupMenuEntryList = <PopupMenuEntry<Object>>[];
    profilePopupMenuEntryList.add(const PopupMenuItem(
      padding: EdgeInsets.zero,
      child: MouseRegion(
        child: ProfileHoverWidget(),
      ),
    ));
    return profilePopupMenuEntryList;
  }

  List<PopupMenuEntry<Object>> _getPopupItems(PopupMenuType type) {
    switch (type) {
      case PopupMenuType.profile:
        return _profilePopUpMenuList(context);
      default:
        return [];
    }
  }

  void _showPopupMenu(Offset offset, BuildContext context, PopupMenuType type) async {
    double left = offset.dx;
    double top = offset.dy;
    final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    await showMenu(
      context: context,
      position: RelativeRect.fromLTRB(left, top, overlay.size.width, overlay.size.height),
      items: _getPopupItems(type),
      elevation: 8.0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isRTL = Directionality.of(context) == TextDirection.rtl ||
        Localizations.localeOf(context).languageCode.toLowerCase().startsWith('ar');
    final SplashProvider splashProvider = Provider.of<SplashProvider>(context, listen: false);
    return SizedBox(
      height: ResponsiveHelper.isDesktop(context) ? 980 : 400,
      width: double.infinity,
      child: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done || !_controller.value.isInitialized) {
            // Show error if present while waiting
            if (_controller.value.hasError) {
              return Center(
                child: Text(
                  'Video load error:\n${_controller.value.errorDescription}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              );
            }
            // If we hit an UnimplementedError, show a static fallback instead of spinner forever
            if (snapshot.connectionState == ConnectionState.done && !_controller.value.isInitialized) {
              return const Center(child: CircularProgressIndicator());
            }
            return const Center(child: CircularProgressIndicator());
          }
          return ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: _controller,
            builder: (context, value, child) {
              if (!value.isInitialized) {
                if (value.hasError) {
                  return Center(
                    child: Text(
                      'Video error: ${value.errorDescription}',
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                return const Center(child: CircularProgressIndicator());
              }
              return Stack(
                fit: StackFit.expand,
                children: [
                  ResponsiveHelper.isDesktop(context) ? const SizedBox() : const SizedBox(height: 50,),
                  FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: value.size.width,
                      height: value.size.height,
                      child: VideoPlayer(_controller),
                    ),
                  ),
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.7,
                      child: Container(
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/image/pattern.png'),
                            repeat: ImageRepeat.repeat,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withOpacity(0.3),
                    ),
                  ),
                  ResponsiveHelper.isDesktop(context) ?Positioned(
                    left: isRTL ? null : 0,
                    right: isRTL ? 0 : null,
                    top: 0,
                    bottom: 0,
                    child: const SideMenuWidget(textColor: Colors.white),
                  ): const SizedBox(),
                  ResponsiveHelper.isDesktop(context) ?
                  Positioned(
                    top: 20,
                    left: isRTL ? 20 : null,
                    right: isRTL ? null : 20,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_isSearchExpanded)
                          TextHoverWidget(
                            builder: (isHover) => Container(
                              width: 400,
                              height: 41,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(Dimensions.paddingSizeLarge),
                              ),
                              child: Consumer<SearchProvider>(
                                builder: (context, search, _) => Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Theme.of(context).primaryColor.withValues(alpha: 0.07),
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(Dimensions.paddingSizeLarge),
                                  ),
                                  child: CustomTextFieldWidget(
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: Dimensions.paddingSizeSmall,
                                      horizontal: Dimensions.paddingSizeSmall,
                                    ),
                                    hintText: getTranslated('search_items_here', context),
                                    hintFontSize: Dimensions.fontSizeSmall,
                                    fillColor: Colors.transparent,
                                    isShowSuffixIcon: true,
                                    isIcon: true,
                                    suffixAssetUrl: search.isSearch ? Images.search : Images.close,
                                    onChanged: (str) {
                                      search.getSearchText(str);
                                    },
                                    onSuffixTap: () {
                                      if (search.searchController.text.isNotEmpty && search.isSearch == true) {
                                        Provider.of<SearchProvider>(context, listen: false).saveSearchAddress(search.searchController.text);
                                        RouteHelper.getSearchResultRoute(context, text: search.searchController.text);
                                        search.changeSearchStatus();
                                      } else if (search.searchController.text.isNotEmpty && search.isSearch == false) {
                                        search.searchController.clear();
                                        search.getSearchText('');
                                        search.changeSearchStatus();
                                      } else {
                                        setState(() {
                                          _isSearchExpanded = false;
                                        });
                                      }
                                    },
                                    controller: search.searchController,
                                    inputAction: TextInputAction.search,
                                    onSubmit: (text) {
                                      if (search.searchController.text.isNotEmpty) {
                                        Provider.of<SearchProvider>(context, listen: false).saveSearchAddress(search.searchController.text);
                                        RouteHelper.getSearchResultRoute(context, text: search.searchController.text);
                                        search.changeSearchStatus();
                                      }
                                      setState(() {
                                        _isSearchExpanded = false;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          OnHover(
                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  _isSearchExpanded = true;
                                });
                              },
                              icon: Icon(
                                Icons.search,
                                size: Dimensions.paddingSizeExtraLarge,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        const SizedBox(width: Dimensions.paddingSizeLarge),
                        OnHover(
                          child: InkWell(
                            onTap: () => RouteHelper.getDashboardRoute(context, 'favourite'),
                            child: Consumer<WishListProvider>(
                              builder: (context, wishListProvider, _) => CartCountWidget(
                                count: wishListProvider.wishList?.length ?? 0,
                                icon: Icons.favorite,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: Dimensions.paddingSizeLarge),
                        OnHover(
                          child: InkWell(
                            onTap: () => RouteHelper.getDashboardRoute(context, 'cart', action: RouteAction.push),
                            child: Consumer<CartProvider>(
                              builder: (context, cartProvider, _) => CartCountWidget(
                                count: CartHelper.getCartItemCount(cartProvider.cartList),
                                icon: Icons.shopping_cart,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: Dimensions.paddingSizeLarge),
                        Consumer<AuthProvider>(
                          builder: (context, authProvider, _) => InkWell(
                            onTap: () => !authProvider.isLoggedIn() ? RouteHelper.getLoginRoute(context) : () {},
                            child: TextHoverWidget(
                              builder: (isHover) => OnHover(
                                child: MouseRegion(
                                  onHover: (details) {
                                    if (authProvider.isLoggedIn()) {
                                      _showPopupMenu(details.position, context, PopupMenuType.profile);
                                    }
                                  },
                                  child: authProvider.isLoggedIn()
                                    ? Consumer<ProfileProvider>(
                                      builder: (context, profileProvider, child) {
                                        return ClipRRect(
                                          borderRadius: BorderRadius.circular(Dimensions.radiusSizeFifty),
                                          child: CustomImageWidget(
                                            image: '${splashProvider.baseUrls!.customerImageUrl}/${profileProvider.userInfoModel != null ? profileProvider.userInfoModel!.image : ''}',
                                            placeholder: Images.profile,
                                            height: 24,
                                            width: 24,
                                          ),
                                        );
                                      },
                                    )
                                    : Image.asset(
                                      Images.profile,
                                      height: 24,
                                      width: 24,
                                      color: isHover ? Theme.of(context).primaryColor : Theme.of(context).focusColor,
                                    ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: Dimensions.paddingSizeLarge),
                        OnHover(
                          child: IconButton(
                            onPressed: () => RouteHelper.getDashboardRoute(context, 'menu', action: RouteAction.push),
                            icon: Icon(
                              Icons.menu,
                              size: Dimensions.paddingSizeExtraLarge,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                  : const SizedBox(),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text(
                          'I Don’t Follow the Rules , I Make them',
                          style: TextStyle(
                            fontFamily: 'Sweet Candy DEMO',
                            fontSize: 35,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Thank You For Choosing Shineart',
                          style: TextStyle(
                            fontFamily: 'Sweet Candy DEMO',
                            fontSize: 35,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
