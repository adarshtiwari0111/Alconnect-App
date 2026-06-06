import 'package:alconnect/core/services/global_upload_service.dart';
import 'package:alconnect/core/utils/app_snackbar.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/features/posts/data/services/PostServices.dart';
import 'package:alconnect/features/posts/presentation/controllers/post_controller.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class NewPostProvider extends ChangeNotifier {
  NewPostProvider({
    required ImagePicker imagePicker,
    required GlobalUploadService uploadService,
    required NavigationController navigationController,
    required PostController postController,
    required PostServices postServices,
  })  : _imagePicker = imagePicker,
        _uploadService = uploadService,
        _navigationController = navigationController,
        _postController = postController,
        _postServices = postServices {
    _postTabFocusWorker = ever<int>(
      _navigationController.selectedIndex,
      (index) {
        if (index == 2) {
          _postController.refreshPosts();
        }
      },
    );
  }

  final ImagePicker _imagePicker;
  final GlobalUploadService _uploadService;
  final NavigationController _navigationController;
  final PostController _postController;
  final PostServices _postServices;
  late final Worker _postTabFocusWorker;

  final TextEditingController editingController = TextEditingController();

  final List<XFile> _pickedImages = [];
  XFile? _pickedVideo;
  List<String> _uploadedImageUrls = [];
  String? _uploadedVideoUrl;
  bool _isSubmitting = false;

  List<XFile> get pickedImages => List.unmodifiable(_pickedImages);
  XFile? get pickedVideo => _pickedVideo;
  bool get isSubmitting => _isSubmitting;

  /// Allows user to pick images from camera (single) or gallery (multiple).
  Future<void> pickImagesFromSource(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        await _pickImageFromCamera();
      } else {
        await pickImages();
      }
    } catch (error) {
      AppSnackbar.error("Image can't be picked");
      debugPrint('Image pick error: $error');
    }
  }

  /// Pick a single image from the camera.
  Future<void> _pickImageFromCamera() async {
    try {
      final pickedImage = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 20,
      );
      if (pickedImage == null) return;

      final existingPaths = _pickedImages.map((img) => img.path).toSet();
      if (!existingPaths.contains(pickedImage.path)) {
        _pickedImages.add(pickedImage);
        notifyListeners();
      }
    } catch (error) {
      AppSnackbar.error("Camera image can't be picked");
      debugPrint('Camera pick error: $error');
    }
  }

  /// Pick multiple images from the gallery.
  Future<void> pickImages() async {
    try {
      final pickedImages = await _imagePicker.pickMultiImage(imageQuality: 20);
      final existingPaths = _pickedImages.map((img) => img.path).toSet();
      var hasChanges = false;

      for (final image in pickedImages) {
        if (!existingPaths.contains(image.path)) {
          _pickedImages.add(image);
          hasChanges = true;
        }
      }

      if (hasChanges) {
        notifyListeners();
      }
    } catch (error) {
      AppSnackbar.error("Image can't be picked");
      debugPrint('Image pick error: $error');
    }
  }

  /// Pick a video from camera or gallery.
  Future<void> pickVideoFromSource(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickVideo(
        source: source,
        maxDuration: const Duration(minutes: 2),
      );

      if (picked == null) return;

      _pickedVideo = picked;
      notifyListeners();
    } catch (error) {
      AppSnackbar.error("Video can't be picked");
      debugPrint('Video pick error: $error');
    }
  }

  void removeImage(XFile image) {
    _pickedImages.removeWhere((item) => item.path == image.path);
    notifyListeners();
  }

  void removeVideo() {
    _pickedVideo = null;
    notifyListeners();
  }

  Future<void> _uploadImages() async {
    try {
      final imageUrls = await _uploadService.uploadFiles(
        _pickedImages.map((image) => image.path).toList(),
      );

      _uploadedImageUrls = imageUrls;
      notifyListeners();
      AppSnackbar.success('Images uploaded successfully');
    } catch (error) {
      AppSnackbar.error('Error uploading images');
      debugPrint('Upload Error: $error');
      rethrow;
    }
  }

  Future<void> _uploadVideo() async {
    final video = _pickedVideo;
    if (video == null) return;

    try {
      final videoUrl = await _uploadService.uploadVideo(video.path);
      if (videoUrl == null || videoUrl.trim().isEmpty) {
        throw Exception('Video upload did not return a URL');
      }
      _uploadedVideoUrl = videoUrl;
      notifyListeners();
    } catch (error) {
      AppSnackbar.error('Error uploading video. Please try again.');
      debugPrint('Video upload error: $error');
      rethrow;
    }
  }

  Future<void> _addPost() async {
    final UserApp? currentUser = _navigationController.currentUser.value;
    if (currentUser == null) {
      AppSnackbar.error('Please log in to create a post');
      return;
    }

    final description = editingController.text.trim();
    if (description.isEmpty) {
      AppSnackbar.error('Please add a description to your post');
      return;
    }

    final response = await _postServices.addPost(
      userId: currentUser.id,
      description: description,
      postImages: [
        ..._uploadedImageUrls,
        if (_uploadedVideoUrl != null && _uploadedVideoUrl!.isNotEmpty)
          _uploadedVideoUrl!,
      ],
      tags: [],
      headline: currentUser.headline,
    );

    if (response.statusCode == 201) {
      await _postController.refreshPosts();
      AppSnackbar.success('Your post is added successfully');
      _navigationController.selectedIndex.value = 0;
      _clearState();
    } else {
      AppSnackbar.error('Server returned status code: ${response.statusCode}');
    }
  }

  void _clearState() {
    editingController.clear();
    _pickedImages.clear();
    _pickedVideo = null;
    _uploadedImageUrls = [];
    _uploadedVideoUrl = null;
    notifyListeners();
  }

  Future<void> submitPost() async {
    if (editingController.text.trim().isEmpty) {
      AppSnackbar.error('Please add a description to your post');
      return;
    }

    if (_navigationController.currentUser.value == null) {
      AppSnackbar.error('Please log in to create a post');
      return;
    }

    _isSubmitting = true;
    notifyListeners();

    try {
      _uploadedImageUrls = [];
      _uploadedVideoUrl = null;
      if (_pickedImages.isNotEmpty) {
        await _uploadImages();
      }
      if (_pickedVideo != null) {
        await _uploadVideo();
      }
      await _addPost();
    } on DioException catch (error) {
      final serverMessage = error.response?.data is Map<String, dynamic>
          ? (error.response?.data['message']?.toString())
          : null;
      final validationErrors = error.response?.data is Map<String, dynamic>
          ? error.response?.data['errors'] as List<dynamic>?
          : null;
      final detailedValidationMessage = validationErrors
          ?.map((item) {
            if (item is Map<String, dynamic>) {
              final field = item['field']?.toString();
              final message = item['message']?.toString();
              if (field != null && field.isNotEmpty) {
                return '$field: $message';
              }
              return message;
            }
            return item.toString();
          })
          .where((item) => item != null && item.isNotEmpty)
          .join('\n');
      debugPrint(
        'Error in submitPost: status=${error.response?.statusCode}, message=$serverMessage, data=${error.response?.data}',
      );
      AppSnackbar.error(
        detailedValidationMessage != null && detailedValidationMessage.isNotEmpty
            ? detailedValidationMessage
            : serverMessage?.isNotEmpty == true
                ? serverMessage!
            : 'Failed to create post. Please try again.',
      );
    } catch (error) {
      debugPrint('Error in submitPost: $error');
      AppSnackbar.error('Failed to create post. Please try again.');
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _postTabFocusWorker.dispose();
    editingController.dispose();
    super.dispose();
  }
}
