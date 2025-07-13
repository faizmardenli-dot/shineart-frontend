import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/data/datasource/remote/dio/dio_client.dart';
import 'package:shineart_user/utill/app_constants.dart';
import 'package:dio/dio.dart';

class ImageUploadProvider extends ChangeNotifier {
  final DioClient dioClient;

  ImageUploadProvider({required this.dioClient});

  bool _isLoading = false;
  String? _uploadedImageUrl;
  XFile? _selectedImage;

  bool get isLoading => _isLoading;
  String? get uploadedImageUrl => _uploadedImageUrl;
  XFile? get selectedImage => _selectedImage;

  void setSelectedImage(XFile? image) {
    _selectedImage = image;
    notifyListeners();
  }

  Future<void> uploadImage(XFile? imageFile) async {
    if (imageFile == null) {
      _uploadedImageUrl = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      Response response = await dioClient.postMultipart(
        AppConstants.uploadImageUri, // You'll need to define this API endpoint
        files: [imageFile],
        fileKey: 'image', // This should match the backend's expected file key
      );

      if (response.statusCode == 200) {
        String fullImageUrl = response.data['image_url'];
        Uri uri = Uri.parse(fullImageUrl);
        _uploadedImageUrl = "/${uri.pathSegments.sublist(uri.pathSegments.indexOf('storage')).join('/')}";
        print('Image uploaded successfully: $_uploadedImageUrl');
      } else {
        _uploadedImageUrl = null;
        print('Failed to upload image: ${response.statusMessage}');
      }
    } catch (e) {
      _uploadedImageUrl = null;
      print('Error uploading image: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearImage() {
    _selectedImage = null;
    _uploadedImageUrl = null;
    notifyListeners();
  }
}
