import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/styles.dart';

class ImageUploadWidget extends StatefulWidget {
  final Function(XFile? imageFile) onImageSelected;

  const ImageUploadWidget({super.key, required this.onImageSelected});

  @override
  State<ImageUploadWidget> createState() => _ImageUploadWidgetState();
}

class _ImageUploadWidgetState extends State<ImageUploadWidget> {
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    setState(() {
      _imageFile = pickedFile;
    });
    widget.onImageSelected(_imageFile);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(getTranslated('upload_image', context), style: rubikMedium.copyWith(fontSize: Dimensions.fontSizeLarge)),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            height: 100,
            width: 100,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(Dimensions.radiusSizeSmall),
              border: Border.all(color: Theme.of(context).hintColor.withOpacity(0.5)),
            ),
            child: _imageFile != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(Dimensions.radiusSizeSmall),
                    child: kIsWeb
                        ? Image.network(
                            _imageFile!.path,
                            fit: BoxFit.cover,
                            width: 100,
                            height: 100,
                          )
                        : Image.file(
                            File(_imageFile!.path),
                            fit: BoxFit.cover,
                            width: 100,
                            height: 100,
                          ),
                  )
                : Center(
                    child: Icon(
                      Icons.camera_alt,
                      color: Theme.of(context).hintColor,
                      size: 40,
                    ),
                  ),
          ),
        ),
        _imageFile != null
            ? Padding(
                padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
                child: Text(
                  getTranslated('image_selected', context),
                  style: rubikRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.green),
                ),
              )
            : const SizedBox(),
      ],
    );
  }
}
