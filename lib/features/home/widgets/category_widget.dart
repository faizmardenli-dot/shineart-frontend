import 'package:shineart_user/common/widgets/title_widget.dart';
import 'package:shineart_user/features/category/providers/category_provider.dart';
import 'package:shineart_user/features/home/widgets/categories_web_widget.dart';
import 'package:shineart_user/features/home/widgets/category_shimmer_widget.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/app_localization.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/images.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CategoryWidget extends StatelessWidget {
  const CategoryWidget({super.key});

  @override
  Widget build(BuildContext context) {

    return Consumer<CategoryProvider>(
      builder: (context, category, child) {
        return (category.categoryList == null || (category.categoryList != null && category.categoryList!.isNotEmpty)) ? Column(
          children: [

            ResponsiveHelper.isDesktop(context) ?
            Padding(
              padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraLarge,bottom: Dimensions.paddingSizeLarge),
              child: Align(
                alignment: AppLocalization.of(context)!.locale.languageCode == 'ar' ? Alignment.centerRight : Alignment.centerLeft,
                child: Text(getTranslated('all_categories', context), style: rubikMedium.copyWith(fontSize: Dimensions.fontSizeOverLarge)),
              ),
            ) : Padding(
              padding: const EdgeInsets.fromLTRB(10, 20, 10, 10),
              child: TitleWidget(
                title: getTranslated('all_categories', context),
                onTap: () {
                  RouteHelper.getCategoryAllRoute(context, action: RouteAction.push);
                },
              ),
            ),
            ResponsiveHelper.isDesktop(context) ? const CategoriesWebWidget() : (category.categoryList != null
                ? category.categoryList!.isNotEmpty
                    ? GridView.builder(
                        // Let the grid take only needed height (no fixed 400 so items can be larger)
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4, // four columns
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 18,
                          childAspectRatio: 1, // square cells
                        ),
                        // Show max 8 (2 rows)
                        itemCount: category.categoryList!.length > 8 ? 8 : category.categoryList!.length,
                        itemBuilder: (context, index) {
                          final item = category.categoryList![index];
                          return InkWell(
                            onTap: () => RouteHelper.getCategoryRoute(context, item, action: RouteAction.push),
                            child: Column(
                              children: [
                                // Square image fills available width of grid cell
                                Expanded(
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: ClipRRect(
                                      // Fully square (no rounding). Change radius if tiny rounding desired.
                                      borderRadius: BorderRadius.zero,
                                      child: FadeInImage.assetNetwork(
                                        placeholder: Images.placeholder(context),
                                        image: '${item.image}',
                                        fit: BoxFit.cover,
                                        imageErrorBuilder: (c, o, t) => Image.asset(Images.placeholder(context), fit: BoxFit.cover),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 32, // reserve space for up to 2 lines
                                  child: Center(
                                    child: Text(
                                      item.name ?? '',
                                      style: rubikMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    : Center(child: Text(getTranslated('no_category_available', context)))
                : const CategoryShimmerWidget()),
          ],
        ) : const SizedBox();
      },
    );
  }
}

