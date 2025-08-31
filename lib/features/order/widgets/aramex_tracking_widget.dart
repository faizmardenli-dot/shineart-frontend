import 'package:flutter/material.dart';
import 'package:shineart_user/common/models/aramex_track_model.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:shineart_user/localization/language_constrants.dart';

class AramexTrackingWidget extends StatelessWidget {
  final AramexTrackModel aramexTrackModel;

  const AramexTrackingWidget({super.key, required this.aramexTrackModel});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor, spreadRadius: 0.5, blurRadius: 0.5)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getTranslated('aramex_shipment_details', context),
            style: rubikBold.copyWith(fontSize: Dimensions.fontSizeLarge),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Row(
            children: [
              Text(
                '${getTranslated('waybill_number', context)}: ',
                style: rubikRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
              ),
              Text(
                aramexTrackModel.waybill ?? 'N/A',
                style: rubikMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Row(
            children: [
              Text(
                '${getTranslated('status', context)}: ',
                style: rubikRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
              ),
              Text(
                aramexTrackModel.status ?? 'N/A',
                style: rubikMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          if (aramexTrackModel.url != null && aramexTrackModel.url!.isNotEmpty)
            ElevatedButton(
              onPressed: () async {
                if (await canLaunchUrlString(aramexTrackModel.url!)) {
                  await launchUrlString(aramexTrackModel.url!); 
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${getTranslated('could_not_launch', context)} ${aramexTrackModel.url}')),
                  );
                }
              },
              child: Text(getTranslated('download_waybill', context)),
            ),
        ],
      ),
    );
  }
}