import 'package:shineart_user/common/models/api_response_model.dart';
import 'package:shineart_user/data/datasource/remote/dio/dio_client.dart';
import 'package:shineart_user/data/datasource/remote/exception/api_error_handler.dart';
import 'package:shineart_user/utill/app_constants.dart';

class AboutUsRepo {
  final DioClient dioClient;
  AboutUsRepo({required this.dioClient});

  Future<ApiResponseModel> getAboutUsData() async {
    try {
      final response = await dioClient.get(AppConstants.aboutUsUri);
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
