
import 'package:shineart_user/common/enums/footer_type_enum.dart';
import 'package:shineart_user/common/widgets/home_app_bar_widget.dart';
import 'package:shineart_user/features/category/widgets/sub_category_grid_widget.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/features/category/providers/category_provider.dart';
import 'package:shineart_user/provider/localization_provider.dart';
import 'package:shineart_user/utill/color_resources.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/images.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:shineart_user/common/widgets/custom_image_widget.dart';
import 'package:shineart_user/common/widgets/footer_web_widget.dart';
import 'package:shineart_user/common/widgets/no_data_screen.dart';
import 'package:shineart_user/common/widgets/product_card_widget.dart';
import 'package:shineart_user/common/widgets/product_shimmer_widget.dart';
import 'package:shineart_user/common/widgets/web_app_bar_widget.dart';
import 'package:shineart_user/features/menu/widgets/options_widget.dart';
import 'package:shineart_user/features/home/widgets/side_menu_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class CategoryScreen extends StatefulWidget {
  final int? categoryId;
  final int? subCategoryId;

  const CategoryScreen({super.key, required this.categoryId, this.subCategoryId});


  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> drawerGlobalKey = GlobalKey();

  int _tabIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  List<dynamic>? _filteredProducts;
  String? _currentBanner;


  @override
  void initState() {
    _loadData();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width - Dimensions.webScreenWidth;
    final double marginWidth = width / 2;
    final bool isLtr = Provider.of<LocalizationProvider>(context, listen: false).isLtr;


    return Scaffold(
      key: drawerGlobalKey,
      endDrawerEnableOpenDragGesture: false,
      drawer: ResponsiveHelper.isTab(context) ? const Drawer(child: OptionsWidget(onTap: null)) : const SizedBox(),
      appBar: ResponsiveHelper.isDesktop(context) ? const PreferredSize(preferredSize: Size.fromHeight(130), child: WebAppBarWidget())  : null,
      body: ResponsiveHelper.isDesktop(context)
          ? Row(
              children: [
                const SideMenuWidget(textColor: Colors.black),
                Expanded(
                  child: Consumer<CategoryProvider>(
                    builder: (context, category, child) {
                      return _buildContent(category, isLtr, marginWidth);
                    },
                  ),
                ),
              ],
            )
          : Consumer<CategoryProvider>(
              builder: (context, category, child) {
                return _buildContent(category, isLtr, marginWidth);
              },
            ),
    );
  }

  Widget _buildContent(CategoryProvider category, bool isLtr, double marginWidth) {

      // طباعة معلومات البانر الحالي
    print('=== Current Banner Information ===');
    print('Current Banner URL: $_currentBanner');
    print('Current Banner is null: ${_currentBanner == null}');
    print('Current Banner is empty: ${_currentBanner?.isEmpty ?? true}');
    
    // طباعة معلومات الفئة المحددة
    print('=== Selected Category Information ===');
    print('Selected Category Name: ${category.selectedCategoryModel?.name}');
    print('Selected Category Banner: ${category.selectedCategoryModel?.banner}');
    print('Selected Category is null: ${category.selectedCategoryModel == null}');
    
    // طباعة معلومات الفئات الفرعية
    print('=== Sub Categories Information ===');
    if (category.subCategoryList != null) {
      print('Sub Categories count: ${category.subCategoryList!.length}');
      for (int i = 0; i < category.subCategoryList!.length; i++) {
        print('Sub Category $i: ${category.subCategoryList![i].name}');
        print('Sub Category $i Banner: ${category.subCategoryList![i].banner}');
      }
    } else {
      print('Sub Categories: null');
    }
    
    // طباعة معلومات المنتجات
    print('=== Products Information ===');
    print('Category Products count: ${category.categoryProductList?.length ?? 0}');
    if (category.categoryProductList != null && category.categoryProductList!.isNotEmpty) {
      for (int i = 0; i < category.categoryProductList!.length; i++) {
        print('Product $i: ${category.categoryProductList![i].name}');
        print('Product $i Image: ${category.categoryProductList![i].image}');
      }
    }
    return category.subCategoryList != null && category.categoryList != null
        ? Center(
            child: CustomScrollView(
              physics: ResponsiveHelper.isDesktop(context)
                  ? const AlwaysScrollableScrollPhysics()
                  : const BouncingScrollPhysics(),
              slivers: [
                if (!ResponsiveHelper.isDesktop(context))
                  HomeAppBarWidget(drawerGlobalKey: drawerGlobalKey),
                SliverAppBar(
                  scrolledUnderElevation: 0,
                  backgroundColor: Theme.of(context).canvasColor,
                  expandedHeight: ResponsiveHelper.isDesktop(context) ? 500 : 300,
                  toolbarHeight: 80 + MediaQuery.of(context).padding.top,
                  pinned: true,
                  floating: false,
                  flexibleSpace: Container(
                    color: Theme.of(context).canvasColor,
                    margin: EdgeInsets.zero,
                    width: MediaQuery.of(context).size.width - 5,
                    child: FlexibleSpaceBar(
                      background: Container(
                        width: MediaQuery.of(context).size.width,
                        margin: const EdgeInsets.only(bottom: 175),
                        child: CustomImageWidget(
                          placeholder: Images.placeholder(context),
                          fit: BoxFit.cover,
                          image: _currentBanner ?? '',
                        ),
                      ),
                    ),
                  ),
                  leading: ResponsiveHelper.isDesktop(context)
                      ? const SizedBox()
                      : IconButton(
                                      
                                      icon: const Icon(Icons.chevron_left,
                                      size: 30,
                                        color: Colors.black),
                                      onPressed: () => Navigator.pop(context)),
//                   bottom: PreferredSize(
//                     preferredSize: Size.fromHeight(
//                       (category.subCategoryList != null)
//                           ? (ResponsiveHelper.isDesktop(context) ? 120 : 100)
//                           : 60,
//                     ),
//                     child: Container(
//                       color: Theme.of(context).canvasColor,
//                       width: ResponsiveHelper.isDesktop(context)
//                           ? Dimensions.webScreenWidth
//                           : MediaQuery.of(context).size.width,
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Padding(
//                             padding: EdgeInsets.symmetric(
//                                 vertical: Dimensions.paddingSizeExtraSmall,
//                                 horizontal: ResponsiveHelper.isDesktop(context)
//                                     ? 0
//                                     : Dimensions.paddingSizeDefault),
//                             child: Text(
//                                 category.selectedCategoryModel?.name ?? '',
//                                 style: rubikMedium.copyWith(
//                                   fontSize: Dimensions.fontSizeOverLarge,
//                                 )),
//                           ),
//                           if (category.subCategoryList != null) ...[
//                             Padding(
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: ResponsiveHelper.isDesktop(context)
//                                     ? 0
//                                     : Dimensions.paddingSizeDefault,
//                                 vertical: Dimensions.paddingSizeSmall,
//                               ),
//                               child: Row(
//                                 children: [
//                                   Expanded(
//                                     child: Container(
//                                       height: 40,
//                                       decoration: BoxDecoration(
//                                         borderRadius: BorderRadius.circular(
//                                             Dimensions.radiusSizeDefault),
//                                         border: Border.all(
//                                           color: Theme.of(context)
//                                               .primaryColor
//                                               .withOpacity(0.3),
//                                           width: 1,
//                                         ),
//                                       ),
//                                       child: TextField(
//                                         controller: _searchController,
//                                         onChanged: (value) =>
//                                             _filterProducts(value),
//                                         decoration: InputDecoration(
//                                           hintText: getTranslated(
//                                               'search_for_products', context),
//                                           hintStyle: rubikRegular.copyWith(
//                                             fontSize: Dimensions.fontSizeSmall,
//                                             color: Theme.of(context).hintColor,
//                                           ),
//                                           prefixIcon: Icon(
//                                             Icons.search,
//                                             color:
//                                                 Theme.of(context).primaryColor,
//                                             size: Dimensions.paddingSizeLarge,
//                                           ),
//                                           border: InputBorder.none,
//                                           contentPadding:
//                                               const EdgeInsets.symmetric(
//                                             horizontal:
//                                                 Dimensions.paddingSizeDefault,
//                                             vertical:
//                                                 Dimensions.paddingSizeSmall,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             SizedBox(
//                               height: 20,
//                             ),
//                            SubCategoryGridWidget(
//   selectedIndex: _tabIndex,
//   onSelect: (int index) {
//     setState(() {
//       _tabIndex = index;
//       if (index == 0) {
//         category.getCategoryProductList(widget.categoryId);
//         _currentBanner = category.selectedCategoryModel?.banner;
//       } else {
//         final sub = category.subCategoryList![index - 1];
//         category.getCategoryProductList(sub.id);
//         _currentBanner = sub.banner ?? category.selectedCategoryModel?.banner;
//       }
//       _filterProducts(_searchController.text);
//     });
//   },
// ),

//                             // TabBar(
//                             //   padding: EdgeInsets.symmetric(
//                             //       horizontal:
//                             //           ResponsiveHelper.isDesktop(context)
//                             //               ? 0
//                             //               : Dimensions.paddingSizeDefault),
//                             //   labelPadding: EdgeInsets.only(
//                             //     left: isLtr
//                             //         ? 0
//                             //         : Dimensions.paddingSizeDefault,
//                             //     right: isLtr
//                             //         ? Dimensions.paddingSizeDefault
//                             //         : 0,
//                             //   ),
//                             //   controller: TabController(
//                             //       initialIndex: _tabIndex,
//                             //       length:
//                             //           category.subCategoryList!.length + 1,
//                             //       vsync: this),
//                             //   isScrollable: true,
//                             //   unselectedLabelColor:
//                             //       ColorResources.getGreyColor(context),
//                             //   indicatorWeight: 3,
//                             //   indicatorSize: TabBarIndicatorSize.label,
//                             //   indicatorColor: Theme.of(context).primaryColor,
//                             //   labelColor: Theme.of(context)
//                             //       .textTheme
//                             //       .bodyLarge!
//                             //       .color,
//                             //   tabAlignment: TabAlignment.start,
//                             //   tabs: _tabs(category),
//                             //   onTap: (int index) {
//                             //     _tabIndex = index;
//                             //     if (index == 0) {
//                             //       category.getCategoryProductList(
//                             //           widget.categoryId);
//                             //       _currentBanner = category.selectedCategoryModel?.banner;
//                             //     } else {
//                             //       category.getCategoryProductList(
//                             //           category.subCategoryList![index - 1]
//                             //               .id);
//                             //       _currentBanner = category.subCategoryList![index - 1].banner ?? category.selectedCategoryModel?.banner;
//                             //     }
//                             //     _filterProducts(_searchController.text);
//                             //   },
//                             // ),
                         
//                           ],
//                         ],
//                       ),
//                     ),
//                   ),
              
                ),
                // SliverToBoxAdapter(
                //   child: Column(
                //     children: [
                //       ConstrainedBox(
                //         constraints: BoxConstraints(
                //             minHeight: ResponsiveHelper.isDesktop(context)
                //                 ? MediaQuery.of(context).size.height - 560
                //                 : MediaQuery.of(context).size.height),
                //         child: SizedBox(
                //           width: Dimensions.webScreenWidth,
                //           child: _buildProductDisplay(category),
                //         ),
                //       ),
                //       const FooterWebWidget(footerType: FooterType.nonSliver),
                //     ],
                //   ),
                // ),
             
             SliverToBoxAdapter(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // اسم الفئة
      Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveHelper.isDesktop(context)
              ? 0
              : Dimensions.paddingSizeDefault,
          vertical: Dimensions.paddingSizeSmall,
        ),
        child: Text(
          category.selectedCategoryModel?.name ?? '',
          style: rubikMedium.copyWith(fontSize: Dimensions.fontSizeOverLarge),
        ),
      ),

      // حقل البحث
      if (category.subCategoryList != null && category.subCategoryList!.isNotEmpty)
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveHelper.isDesktop(context)
                ? 0
                : Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeSmall,
          ),
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
              border: Border.all(
                color: Theme.of(context).primaryColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _filterProducts,
              decoration: InputDecoration(
                hintText: getTranslated('search_for_products', context),
                hintStyle: rubikRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: Theme.of(context).hintColor,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Theme.of(context).primaryColor,
                  size: Dimensions.paddingSizeLarge,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeDefault,
                  vertical: Dimensions.paddingSizeSmall,
                ),
              ),
            ),
          ),
        ),

      const SizedBox(height: 16),

      // التصنيفات الفرعية (Grid)
      if (category.subCategoryList != null && category.subCategoryList!.isNotEmpty)
        SubCategoryGridWidget(
  selectedIndex: _tabIndex,
  onSelect: (int index) {
    setState(() {
      _tabIndex = index;
      if (index == 0) {
        // جميع المنتجات
        category.getCategoryProductList(widget.categoryId);
        _currentBanner = category.selectedCategoryModel?.banner;
      } else {
        final sub = category.subCategoryList![index - 1];
        category.getCategoryProductList(sub.id);
        _currentBanner = sub.banner ?? category.selectedCategoryModel?.banner;
      }
      _filterProducts(_searchController.text);
    });
  },
),

      const SizedBox(height: 16),

      // المنتجات
      _buildProductDisplay(category),
    ],
  ),
),
              ],
            ),
          )
        : SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: Dimensions.webScreenWidth,
                child: Column(
                  children: [
                    Shimmer(
                        duration: const Duration(seconds: 2),
                        enabled: true,
                        child: Container(
                        height: 200,
                            width: double.infinity,
                            color: Theme.of(context).shadowColor)),
                    GridView.builder(
                      shrinkWrap: true,
                      itemCount: 10,
                      physics: const NeverScrollableScrollPhysics(),
                      padding:
                          const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisSpacing:
                            ResponsiveHelper.isDesktop(context) ? 13 : 5,
                        mainAxisSpacing:
                            ResponsiveHelper.isDesktop(context) ? 13 : 5,
                        childAspectRatio:
                            ResponsiveHelper.isDesktop(context) ? (1 / 1.4) : 4,
                        crossAxisCount: ResponsiveHelper.isDesktop(context)
                            ? 5
                            : ResponsiveHelper.isTab(context)
                                ? 2
                                : 1,
                      ),
                      itemBuilder: (context, index) {
                        return ProductShimmerWidget(
                            isEnabled: category.categoryProductList == null,
                            isWeb: ResponsiveHelper.isDesktop(context)
                                ? true
                                : false);
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
  }

  List<Tab> _tabs(CategoryProvider category) {
    List<Tab> tabList = [];
    tabList.add(Tab(text: getTranslated('all', context)));
    for (var subCategory in category.subCategoryList!) {
      tabList.add(Tab(text: subCategory.name!.length >= 30 ? '${subCategory.name!.substring(0,30 )}...' : subCategory.name));
    }
    return tabList;
  }

  void _filterProducts(String query) {
    final CategoryProvider categoryProvider = Provider.of<CategoryProvider>(context, listen: false);

    if (query.isEmpty) {
      setState(() {
        _filteredProducts = null;
      });
    } else {
      setState(() {
        _filteredProducts = categoryProvider.categoryProductList?.where((product) {
          final productName = product.name?.toLowerCase() ?? '';
          final searchQuery = query.toLowerCase();
          return productName.contains(searchQuery);
        }).toList();
      });
    }
  }

  Widget _buildProductDisplay(CategoryProvider category) {
    if (category.categoryProductList == null) {
      return GridView.builder(
        shrinkWrap: true,
        itemCount: 10,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisSpacing: ResponsiveHelper.isDesktop(context) ? 13 : 5,
          mainAxisSpacing: ResponsiveHelper.isDesktop(context) ? 13 : 5,
          childAspectRatio: ResponsiveHelper.isDesktop(context) ? (1/1.4) : 4,
          crossAxisCount: ResponsiveHelper.isDesktop(context) ? 5 : ResponsiveHelper.isTab(context) ? 2 : 1,
        ),
        itemBuilder: (context, index) {
          return ProductShimmerWidget(isEnabled: category.categoryProductList == null, isWeb: ResponsiveHelper.isDesktop(context) ? true : false);
        },
      );
    }

    final products = _filteredProducts ?? category.categoryProductList!;
    if (products.isEmpty) {
      return const NoDataScreen(showFooter: false);
    }

    if (ResponsiveHelper.isDesktop(context)) {
      return GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisSpacing: 13,
          mainAxisSpacing: 13,
          childAspectRatio: 1/1.4,
          crossAxisCount: 4,
        ),
        itemCount: products.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
        itemBuilder: (context, index) {
          return ProductCardWidget(product: products[index]);
        },
      );
    } else {
      return StaggeredGrid.count(
        crossAxisCount: 2,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        children: products.map((product) => StaggeredGridTile.fit(
          crossAxisCellCount: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
            child: ProductCardWidget(product: product),
          ),
        )).toList(),
      );
    }
  }

  void _loadData() async {
    final CategoryProvider categoryProvider =  Provider.of<CategoryProvider>(context, listen: false);
    await categoryProvider.getCategoryList(true).then((value){
      categoryProvider.selectCategoryById(widget.categoryId);
    });

    await categoryProvider.getSubCategoryList(
      widget.categoryId!,
      subCategoryId: widget.subCategoryId,
    );


    if (widget.subCategoryId != null && categoryProvider.subCategoryList != null) {
  for (int i = 0; i < categoryProvider.subCategoryList!.length; i++) {
    if (categoryProvider.subCategoryList![i].id == widget.subCategoryId) {
      _tabIndex = i + 1; // +1 لأن 0 لـ "جميع"
      break;
    }
  }
} else {
  _tabIndex = 0; // افتراضي: جميع
}

    // Set initial banner
    if (_tabIndex == 0) {
      _currentBanner = categoryProvider.selectedCategoryModel?.banner;
    } else if (categoryProvider.subCategoryList != null && _tabIndex - 1 < categoryProvider.subCategoryList!.length) {
      _currentBanner = categoryProvider.subCategoryList![_tabIndex - 1].banner ?? categoryProvider.selectedCategoryModel?.banner;
    }
    setState(() {});
  }

}
