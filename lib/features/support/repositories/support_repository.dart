import 'package:shineart_user/data/datasource/remote/dio/dio_client.dart';
import 'package:shineart_user/data/datasource/remote/exception/api_error_handler.dart';
import 'package:shineart_user/common/models/api_response_model.dart';
import 'package:shineart_user/utill/app_constants.dart';

class SupportRepository {
  final DioClient dioClient;
  SupportRepository({required this.dioClient});

  Future<ApiResponseModel> sendSupportTicket(String email, String phone, String subject, String message) async {
    try {
      final response = await dioClient.post(AppConstants.supportTicketUri, data: {
        'email': email,
        'phone': phone,
        'subject': subject,
        'message': message,
      });
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
