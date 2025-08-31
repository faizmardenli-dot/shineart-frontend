import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/features/about_us/models/about_us_model.dart';
import 'package:shineart_user/features/about_us/repos/about_us_repo.dart';
import 'package:shineart_user/common/models/api_response_model.dart';
import 'package:shineart_user/main.dart';
import 'package:shineart_user/provider/localization_provider.dart';

class AboutUsProvider extends ChangeNotifier {
  final AboutUsRepo aboutUsRepo;

  AboutUsProvider({required this.aboutUsRepo}) {
    // Fetch data immediately when provider is created so screens/routes
    // don't rely solely on widget initState to trigger the request.
    // It's safe to call the async method without awaiting here.
    getAboutUsData();
  }

  AboutUsModel? _aboutUsModel;
  AboutUsModel? get aboutUsModel => _aboutUsModel;

  Future<void> getAboutUsData() async {
    ApiResponseModel apiResponse = await aboutUsRepo.getAboutUsData();
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      final languageCode =
          Provider.of<LocalizationProvider>(Get.context!, listen: false)
              .locale
              .languageCode;
      _aboutUsModel = AboutUsModel.fromJson(apiResponse.response!.data, languageCode);
    } else {
      //log error
      print('Error fetching About Us data: ${apiResponse.error}');
    }
    notifyListeners();
  }
}
