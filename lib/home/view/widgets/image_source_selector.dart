import 'dart:io';
import 'package:aartisau/core/constants/color.dart';
import 'package:aartisau/utils/image_utils/image_utils.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageSourceSelector {
  static final ImagePicker _picker = ImagePicker();

  /// Shows the image source selection bottom sheet
  static void showImageSourceDialog(
    BuildContext context, {
    required Function(List<String> imagePaths) onImagesSelected,
    required Function(bool isLoading) onLoadingStateChanged,
    Function(String error)? onError,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => ImageSourceBottomSheet(
        onImagesSelected: onImagesSelected,
        onLoadingStateChanged: onLoadingStateChanged,
        onError: onError,
      ),
    );
  }

  /// Picks images from the specified source
  static Future<void> _pickImage(
    BuildContext context,
    ImageSource source, {
    required Function(List<String> imagePaths) onImagesSelected,
    required Function(bool isLoading) onLoadingStateChanged,
    Function(String error)? onError,
  }) async {
    try {
      onLoadingStateChanged(true);

      List<XFile> images = [];

      if (source == ImageSource.gallery) {
        images = await _picker.pickMultiImage();
      } else if (source == ImageSource.camera) {
        final XFile? captured = await _picker.pickImage(source: ImageSource.camera);
        if (captured != null) images.add(captured);
      }

      if (images.isNotEmpty) {
        final List<File> processedFiles = [];
        for (final x in images) {
          final originalFile = File(x.path);
          final File? cropped = await ImageUtils.cropImage(originalFile);
          if (cropped != null) {
            final compressed = await ImageUtils.compressAndConvertToJpeg(cropped);
            processedFiles.add(compressed);
          }
        }

        if (processedFiles.isNotEmpty) {
          final imagePaths = processedFiles.map((f) => f.path).toList();
          onImagesSelected(imagePaths);
        }
      }
    } catch (e) {
      onError?.call('Error picking image(s): $e');
    } finally {
      onLoadingStateChanged(false);
    }
  }
}

class ImageSourceBottomSheet extends StatelessWidget {
  final Function(List<String> imagePaths) onImagesSelected;
  final Function(bool isLoading) onLoadingStateChanged;
  final Function(String error)? onError;

  const ImageSourceBottomSheet({
    Key? key,
    required this.onImagesSelected,
    required this.onLoadingStateChanged,
    this.onError,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AartisauColors.sheetBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AartisauColors.handleColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          
          // Title
          Text(
            'Add Your Custom Product',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AartisauColors.blackText,
            ),
          ),
          const SizedBox(height: 20),
          
          // Image source options
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ImageSourceOption(
                icon: Icons.camera_alt,
                label: 'Camera',
                onTap: () {
                  Navigator.pop(context);
                  ImageSourceSelector._pickImage(
                    context,
                    ImageSource.camera,
                    onImagesSelected: onImagesSelected,
                    onLoadingStateChanged: onLoadingStateChanged,
                    onError: onError,
                  );
                },
              ),
              ImageSourceOption(
                icon: Icons.photo_library,
                label: 'Gallery',
                onTap: () {
                  Navigator.pop(context);
                  ImageSourceSelector._pickImage(
                    context,
                    ImageSource.gallery,
                    onImagesSelected: onImagesSelected,
                    onLoadingStateChanged: onLoadingStateChanged,
                    onError: onError,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class ImageSourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const ImageSourceOption({
    Key? key,
    required this.icon,
    required this.label,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AartisauColors.sheetBackground,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AartisauColors.borderGrey, width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: AartisauColors.brandBlack),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AartisauColors.blackText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}