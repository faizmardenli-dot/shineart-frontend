import 'package:flutter/material.dart';
import 'package:shineart_user/common/models/api_response_model.dart';
import 'package:shineart_user/features/support/repositories/support_repository.dart';

class SupportProvider extends ChangeNotifier {
  final SupportRepository supportRepository;
  SupportProvider({required this.supportRepository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<ApiResponseModel> sendSupportTicket(String email, String phone, String subject, String message) async {
    _isLoading = true;
    notifyListeners();
  ApiResponseModel apiResponseModel = await supportRepository.sendSupportTicket(email, phone, subject, message);
    _isLoading = false;
    notifyListeners();
    return apiResponseModel;
  }
}
