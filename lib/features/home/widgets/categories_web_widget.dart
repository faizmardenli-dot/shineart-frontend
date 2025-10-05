import 'package:shineart_user/features/home/widgets/category_shimmer_widget.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/features/category/providers/category_provider.dart';
import 'package:shineart_user/features/splash/providers/splash_provider.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:shineart_user/common/widgets/custom_image_widget.dart';
import 'package:shineart_user/common/widgets/text_hover_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CategoriesWebWidget extends StatefulWidget {
  const CategoriesWebWidget({super.key});

  @override
  State<CategoriesWebWidget> createState() => _CategoriesWebWidgetState();
}

class _CategoriesWebWidgetState extends State<CategoriesWebWidget> {

  ScrollController scrollController = ScrollController();


  @override
  Widget build(BuildContext context) {

    return Consumer<CategoryProvider>(builder: (context,category,child){

      return category.categoryList != null
          ? category.categoryList!.isNotEmpty
              ? GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
                  // Four columns, two rows (max 8 items)
                  itemCount: category.categoryList!.length > 8 ? 8 : category.categoryList!.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 24,
                    childAspectRatio: 1, // square cell
                  ),
                  itemBuilder: (context, index) {
                    final item = category.categoryList![index];
                    return InkWell(
                      hoverColor: Colors.transparent,
                      onTap: () => RouteHelper.getCategoryRoute(context, item, action: RouteAction.push),
                      child: Column(
                        children: [
                          // Square image filling available space
                          Expanded(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: ClipRRect(
                                borderRadius: BorderRadius.zero, // make fully square
                                child: CustomImageWidget(
                                  image: Provider.of<SplashProvider>(context, listen: false).baseUrls != null ? '${item.image}' : '',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 36,
                            child: TextHoverWidget(
                              builder: (hovered) => Text(
                                item.name ?? '',
                                style: rubikRegular.copyWith(
                                  color: hovered ? Theme.of(context).primaryColor : null,
                                  fontSize: Dimensions.fontSizeLarge,
                                ),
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
          : const CategoryShimmerWidget();
    });
  }
}
