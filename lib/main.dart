// ignore_for_file: empty_catches
// نسيان حط نجمة جنب المربعات المطلوبة واذا مربع فاضي لازم يضوي أحمر
// بحث بالخريطة بالاضافة لجيوكودينج
// اضافة خيار ارامكس مع مبلغ ثابت للزبائن الغير مميزة
// ارامكس نسبة مئوية عالطلب
// طريقة الدفع للعميل المميز يجب ان تكون مثلا مدفوع
import 'dart:async';
import 'dart:io' as io;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
// import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/models/notification_body.dart';
import 'package:shineart_user/common/widgets/cookies_widget.dart';
import 'package:shineart_user/common/widgets/third_party_chat_widget.dart';
import 'package:shineart_user/common/widgets/web_app_bar_widget.dart';
import 'package:shineart_user/features/about_us/providers/about_us_provider.dart';
import 'package:shineart_user/features/address/providers/address_provider.dart';
import 'package:shineart_user/features/address/providers/location_provider.dart';
import 'package:shineart_user/features/auth/providers/auth_provider.dart';
import 'package:shineart_user/features/auth/providers/registration_provider.dart';
import 'package:shineart_user/features/auth/providers/verification_provider.dart';
import 'package:shineart_user/features/cart/providers/cart_provider.dart';
import 'package:shineart_user/features/category/providers/category_provider.dart';
import 'package:shineart_user/features/chat/providers/chat_provider.dart';
import 'package:shineart_user/features/checkout/providers/checkout_provider.dart';
import 'package:shineart_user/features/coupon/providers/coupon_provider.dart';
import 'package:shineart_user/features/flash_sale/providers/flash_sale_provider.dart';
import 'package:shineart_user/features/home/providers/banner_provider.dart';
import 'package:shineart_user/features/notification/providers/notification_provider.dart';
import 'package:shineart_user/features/onboarding/providers/onboarding_provider.dart';
import 'package:shineart_user/features/order/providers/image_upload_provider.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/features/product/providers/product_provider.dart';
import 'package:shineart_user/features/profile/providers/profile_provider.dart';
import 'package:shineart_user/features/rate_review/providers/rate_review_provider.dart';
import 'package:shineart_user/features/search/providers/search_provider.dart';
import 'package:shineart_user/features/splash/providers/splash_provider.dart';
import 'package:shineart_user/features/support/providers/support_provider.dart';
import 'package:shineart_user/features/track/providers/order_map_provider.dart';
import 'package:shineart_user/features/wallet/controllers/wallet_controller.dart';
import 'package:shineart_user/features/wishlist/providers/wishlist_provider.dart';
import 'package:shineart_user/helper/notification_helper.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/app_localization.dart';
import 'package:shineart_user/provider/language_provider.dart';
import 'package:shineart_user/provider/localization_provider.dart';
import 'package:shineart_user/provider/theme_provider.dart';
import 'package:shineart_user/theme/dark_theme.dart';
import 'package:shineart_user/theme/light_theme.dart';
import 'package:shineart_user/utill/app_constants.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:universal_html/html.dart' as html;
import 'package:url_strategy/url_strategy.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import 'di_container.dart' as di;
import 'provider/news_provider.dart';


late AndroidNotificationChannel channel;
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  GoRouter.optionURLReflectsImperativeAPIs = true;
  if(ResponsiveHelper.isMobilePhone()) {
    io.HttpOverrides.global = MyHttpOverrides();
  }
  setPathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) { // التأكد إنه مو ويب
    if (io.Platform.isAndroid) {
      WebViewPlatform.instance = AndroidWebViewPlatform();
    } 
    else if (io.Platform.isIOS) {
      WebViewPlatform.instance = WebKitWebViewPlatform();
    }
  }
try{

  if(kIsWeb) {
    await Firebase.initializeApp(options: const FirebaseOptions(
        apiKey: "AIzaSyAy2OTVaDo3ePXj8g_qQ3EUwMxH4wA5LS0",
        authDomain: "shineart-97d39.firebaseapp.com",
        projectId: "shineart-97d39",
        storageBucket: "shineart-97d39.firebasestorage.app",
        messagingSenderId: "574397319751",
        appId: "1:574397319751:web:2ed422c45611df4a0f3f62",
        measurementId: "G-1QSJTWW6SF"
    ));

    // await FacebookAuth.instance.webAndDesktopInitialize(
    //   appId: "YOUR_APP_ID",
    //   cookie: true,
    //   xfbml: true,
    //   version: "v13.0",
    // );

  }else{
    await Firebase.initializeApp();
    await FirebaseMessaging.instance.requestPermission();
  }
  }catch(e) {
    debugPrint(e.toString());
  }
  await di.init();
  try {
    await NotificationHelper.initialize(flutterLocalNotificationsPlugin);
    FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);

    if (!kIsWeb) {
      channel = const AndroidNotificationChannel(
        'ShineArt',
        'High Importance Notifications',
        importance: Importance.high,
      );
    }
    await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);
  }catch(e) {
    debugPrint(e.toString());
  }

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (context) => di.sl<ThemeProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<SplashProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<LanguageProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<OnBoardingProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<CategoryProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<BannerProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<ProductProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<LocalizationProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<AuthProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<RegistrationProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<VerificationProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<AddressProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<LocationProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<CartProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<OrderProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<OrderMapProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<CheckoutProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<ChatProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<ProfileProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<NotificationProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<CouponProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<WishListProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<NewsLetterProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<SearchProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<FlashSaleProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<RateReviewProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<ImageUploadProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<WalletProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<AboutUsProvider>()),
      ChangeNotifierProvider(create: (context) => di.sl<SupportProvider>()),
    ],
    child: const MyApp( isWeb: !kIsWeb),
  ));
}

class MyApp extends StatefulWidget {
  final NotificationBody? body;
  final bool isWeb;
  const MyApp({super.key, this.body, required this.isWeb});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  @override
  void initState() {
    super.initState();
    Provider.of<SplashProvider>(context, listen: false).initSharedData();

    if(kIsWeb) {
      Provider.of<CartProvider>(context, listen: false).getCartData();
      Provider.of<SplashProvider>(context, listen: false).getPolicyPage();
      Provider.of<SplashProvider>(context, listen: false).getDeliveryInfo();
      _route();
    }

  }
  Future<void> _route() async {
   await Provider.of<SplashProvider>(context, listen: false).initConfig();
   Provider.of<AuthProvider>(context, listen: false).updateToken();

   _onRemoveLoader();

  }

  void _onRemoveLoader() {
    final preloader = html.document.querySelector('.preloader');
    if (preloader != null) {
      Future.delayed(const Duration(seconds: 10)).then((_){
        preloader.remove();
      });

    }
  }
  @override
  Widget build(BuildContext context) {
    List<Locale> locals = [];
    for (var language in AppConstants.languages) {
      locals.add(Locale(language.languageCode!, language.countryCode));
    }
    return Consumer<SplashProvider>(
      builder: (context, splashProvider, child){
        return (kIsWeb && splashProvider.configModel == null) ? const SizedBox() : MaterialApp.router(
          //routerConfig: RouteHelper.goRoutes,
          routerDelegate: RouteHelper.goRoutes.routerDelegate,
          routeInformationParser: RouteHelper.goRoutes.routeInformationParser,
          routeInformationProvider: RouteHelper.goRoutes.routeInformationProvider,
          title: splashProvider.configModel != null ? splashProvider.configModel!.ecommerceName ?? '' : AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: Provider.of<ThemeProvider>(context).darkTheme ? dark : light,
          locale: Provider.of<LocalizationProvider>(context).locale,
          localizationsDelegates: const [
            AppLocalization.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: locals,
          scrollBehavior: const MaterialScrollBehavior().copyWith(dragDevices: {
            PointerDeviceKind.mouse, PointerDeviceKind.touch, PointerDeviceKind.stylus, PointerDeviceKind.unknown
          }),
          builder: (context, widget)=> Directionality(
            // App-level Directionality override: when Arabic is active, force
            // RTL so Flutter Web's underlying HTML <input> elements receive
            // dir="rtl". This is a belt-and-suspenders fallback for the
            // per-field Directionality wrap inside CustomTextFieldWidget —
            // ensures Arabic characters are inserted in correct order on web.
            textDirection: Provider.of<LocalizationProvider>(context).isLtr
                ? TextDirection.ltr
                : TextDirection.rtl,
            child: MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1)),
            child: Material(child: SafeArea(
              top: false,
              child: Stack(children: [
                // Global scroll detection: once the user scrolls down, the web
                // header reveals the search / favorite / cart / profile icons.
                NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification.metrics.axis == Axis.vertical) {
                      WebAppBarWidget.isScrolled.value =
                          notification.metrics.pixels > 50;
                    }
                    return false;
                  },
                  child: widget!,
                ),

                if(ResponsiveHelper.isDesktop(context))  const Positioned.fill(
                  child: Align(alignment: Alignment.bottomRight, child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 50, horizontal: 20),
                    child: ThirdPartyChatWidget(),
                  )),
                ),

                if(kIsWeb && splashProvider.configModel!.cookiesManagement != null &&
                    splashProvider.configModel!.cookiesManagement!.status!
                    && !splashProvider.getAcceptCookiesStatus(splashProvider.configModel!.cookiesManagement!.content)
                    && splashProvider.cookiesShow)
                  const Positioned.fill(child: Align(alignment: Alignment.bottomCenter, child: CookiesWidget())),

              ]),
            )),
            ),
          ),
        );
      },

    );
  }
}
class MyHttpOverrides extends io.HttpOverrides {
  @override
  io.HttpClient createHttpClient(io.SecurityContext? context) {
    return super.createHttpClient(context)..badCertificateCallback = (io.X509Certificate cert, String host, int port) => true;
  }
}

class Get {
  static BuildContext? get context => navigatorKey.currentContext;
  static NavigatorState? get navigator => navigatorKey.currentState;
}