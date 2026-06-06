import 'package:alconnect/app/theme/app_text_styles.dart';
import 'dart:convert';

import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/controllers/splash_controller.dart';
import 'package:alconnect/core/constants/api_constants.dart';
import 'package:alconnect/core/utils/mnit_eligibility.dart';
import 'package:alconnect/features/auth/data/services/auth_services.dart';
import 'package:alconnect/models/user/profile_entry_models.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:alconnect/features/auth/presentation/utils/profile_image_crop.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';

import 'profile_creation/steps/academic_details_step.dart';
import 'profile_creation/steps/basic_info_step.dart';
import 'profile_creation/steps/profile_setup_step.dart';
import 'profile_creation/steps/professional_details_step.dart';
import 'profile_creation/steps/skills_step.dart';
import 'profile_creation/widgets/profile_avatar_picker.dart';
import 'profile_creation/widgets/profile_creation_ui.dart';

class ProfileCreationScreen extends StatefulWidget {
  const ProfileCreationScreen({super.key, required this.user});
  final UserApp user;

  @override
  State<ProfileCreationScreen> createState() => _ProfileCreationScreenState();
}

class _ProfileCreationScreenState extends State<ProfileCreationScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  CroppedFile? _pickedImage;
  int _currentStep = 0;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _instituteIdController = TextEditingController();
  final TextEditingController _headlineController = TextEditingController();
  final TextEditingController _linkedinController = TextEditingController();
  final TextEditingController _skillsController = TextEditingController();

  String? selectedCountry;
  String? selectedState;
  String? selectedCity;

  List<String> countries = [];
  List<String> states = [];
  List<String> cities = [];
  List<int> years = [];
  Map<String, List<dynamic>> degreesData = {};
  late Future<void> myData;

  List<ProfileExperience> _experiences = const [];
  List<ProfileEducation> _educations = const [];

  bool _isMeaningful(String? value) {
    if (value == null) return false;
    final normalized = value.trim().toLowerCase();
    return normalized.isNotEmpty &&
        normalized != 'nill' &&
        normalized != 'null';
  }

  bool _isValidRequired(String value) {
    final normalized = value.trim().toLowerCase();
    return normalized.isNotEmpty &&
        normalized != 'nill' &&
        normalized != 'null';
  }

  @override
  void initState() {
    super.initState();
    final firebaseUser = FirebaseAuth.instance.currentUser;

    _nameController.text = _isMeaningful(widget.user.name)
        ? widget.user.name
        : (firebaseUser?.displayName ?? '');
    _emailController.text = _isMeaningful(widget.user.email)
        ? widget.user.email
        : (firebaseUser?.email ?? '');
    _mobileController.text =
        _isMeaningful(widget.user.mobile) ? widget.user.mobile : '';
    _instituteIdController.text =
        _isMeaningful(widget.user.instituteId) ? widget.user.instituteId : '';
    _headlineController.text =
        _isMeaningful(widget.user.headline) ? widget.user.headline : '';
    _linkedinController.text =
        _isMeaningful(widget.user.linkedin) ? widget.user.linkedin : '';
    _skillsController.text =
        _isMeaningful(widget.user.skills) ? widget.user.skills : '';

    selectedCountry =
        _isMeaningful(widget.user.country) ? widget.user.country : null;
    selectedState = _isMeaningful(widget.user.state) ? widget.user.state : null;
    selectedCity = _isMeaningful(widget.user.city) ? widget.user.city : null;

    _experiences = widget.user.resolvedExperiences.isNotEmpty
        ? List<ProfileExperience>.from(widget.user.resolvedExperiences)
        : [const ProfileExperience()];
    _educations = widget.user.resolvedEducations.isNotEmpty
        ? widget.user.resolvedEducations
            .map((education) => education.withNormalizedYears())
            .toList(growable: false)
        : [const ProfileEducation()];

    myData = loadInitialData();
    final currentYear = DateTime.now().year;
    years = List.generate(currentYear + 4 - 1960 + 1, (index) => 1960 + index)
        .reversed
        .toList();
  }

  Future<void> loadInitialData() async {
    await loadDegreesData();
    await fetchCountries();

    if (selectedCountry != null) {
      await fetchStates(selectedCountry!, showLoader: false);
    }
    if (selectedCountry != null && selectedState != null) {
      await fetchCities(selectedState!, selectedCountry!, showLoader: false);
    }
  }

  Future<void> loadDegreesData() async {
    try {
      final data = await rootBundle.loadString('assets/data/degree_branch.json');
      final jsonData = json.decode(data) as Map<String, dynamic>;
      degreesData = Map<String, List<dynamic>>.from(jsonData['degrees']);
    } on Exception {
      Get.snackbar(
        'Error Occurred',
        "Degree can't load",
        duration: const Duration(seconds: 3),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> fetchCountries() async {
    try {
      final dio = Dio();
      final response = await dio.get(ApiConstants.urlGetCountries);
      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>;
        countries = data.map((country) => country['name'].toString()).toList();
      } else {
        throw Exception('Failed to load countries');
      }
    } on Exception {
      // ignore
    }
  }

  Future<void> fetchStates(String country, {bool showLoader = true}) async {
    final dio = Dio();
    try {
      if (showLoader) {
        Get.find<SplashController>().isLoading.value = true;
      }

      final response = await dio.get(
        'https://countriesnow.space/api/v0.1/countries/states/q?country=$country',
      );
      if (response.statusCode == 200) {
        final statesData = response.data['data']['states'] as List<dynamic>;
        setState(() {
          states = statesData.map((state) => state['name'].toString()).toList();
        });
      }
    } on Exception {
      if (showLoader) {
        Get.snackbar(
          'Something went wrong',
          'Failed to load states',
          duration: const Duration(seconds: 1),
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      if (showLoader) {
        Get.find<SplashController>().isLoading.value = false;
      }
    }
  }

  Future<void> fetchCities(
    String state,
    String country, {
    bool showLoader = true,
  }) async {
    final dio = Dio();
    try {
      if (showLoader) {
        Get.find<SplashController>().isLoading.value = true;
      }

      final response = await dio.get(
        'https://countriesnow.space/api/v0.1/countries/state/cities/q?state=$state&country=$country',
      );
      if (response.statusCode == 200) {
        final citiesData = response.data['data'] as List<dynamic>;

        setState(() {
          cities = citiesData.map((state) => state.toString()).toSet().toList();
        });
      }
    } on Exception {
      if (showLoader) {
        Get.snackbar(
          'Something went wrong',
          'Failed to load cities',
          duration: const Duration(seconds: 1),
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      if (showLoader) {
        Get.find<SplashController>().isLoading.value = false;
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final pickedImage = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (pickedImage != null) {
        final croppedImage = await ProfileImageCrop.crop(pickedImage.path);

        if (croppedImage != null) {
          setState(() {
            _pickedImage = croppedImage;
          });
        }
      }
    } catch (e) {
      Get.snackbar(
        'Something went wrong',
        "Image can't be picked",
        duration: const Duration(seconds: 1),
        snackPosition: SnackPosition.BOTTOM,
      );
      debugPrint(e.toString());
    }
  }

  void _updateExperience(int index, ProfileExperience value) {
    setState(() {
      _experiences = List<ProfileExperience>.from(_experiences)
        ..[index] = value;
    });
  }

  void _addExperience() {
    setState(() {
      _experiences = List<ProfileExperience>.from(_experiences)
        ..add(const ProfileExperience());
    });
  }

  void _removeExperience(int index) {
    setState(() {
      final updated = List<ProfileExperience>.from(_experiences)
        ..removeAt(index);
      _experiences = updated.isEmpty
          ? [const ProfileExperience()]
          : List<ProfileExperience>.from(updated);
    });
  }

  void _updateEducation(int index, ProfileEducation value) {
    setState(() {
      _educations = List<ProfileEducation>.from(_educations)..[index] = value;
    });
  }

  void _addEducation() {
    setState(() {
      _educations = List<ProfileEducation>.from(_educations)
        ..add(const ProfileEducation());
    });
  }

  void _removeEducation(int index) {
    setState(() {
      final updated = List<ProfileEducation>.from(_educations)
        ..removeAt(index);
      _educations = updated.isEmpty
          ? [const ProfileEducation()]
          : List<ProfileEducation>.from(updated);
    });
  }

  ProfileExperience? _primaryExperience(List<ProfileExperience> items) {
    for (final item in items) {
      if (item.hasContent) return item;
    }
    return null;
  }

  ProfileEducation? _primaryEducation(List<ProfileEducation> items) {
    for (final item in items) {
      if (item.hasContent) return item;
    }
    return null;
  }

  bool _hasValidEducation(List<ProfileEducation> items) {
    final role = MnitEligibility.normalizeRole(widget.user.role);

    return items.any((item) {
      if (!_isValidRequired(item.school) ||
          !_isValidRequired(item.degree) ||
          !_isValidRequired(item.fieldOfStudy) ||
          !_isValidRequired(item.endYear)) {
        return false;
      }

      if (!MnitEligibility.requiresMnitEducation(role)) return true;

      return MnitEligibility.validateMnitEducationForRole(
            role,
            school: item.school,
            endYear: item.endYear,
            degree: item.degree,
            fieldOfStudy: item.fieldOfStudy,
          ) ==
          null;
    });
  }

  Future<void> handleFinishClick() async {
    final validExperiences =
        _experiences.where((item) => item.hasContent).toList(growable: false);
    final validEducations =
        _educations.where((item) => item.hasContent).toList(growable: false);

    final primaryExperience = _primaryExperience(validExperiences);
    final primaryEducation = _primaryEducation(validEducations);

    try {
      if (_isValidRequired(_nameController.text) &&
          _isValidRequired(_mobileController.text) &&
          _isValidRequired(selectedCity ?? '') &&
          _isValidRequired(selectedState ?? '') &&
          _isValidRequired(selectedCountry ?? '') &&
          _hasValidEducation(validEducations)) {
        Get.find<SplashController>().isLoading.value = true;
        final authService = Get.find<AuthServices>();
        final response = await authService.updateProfile(
          name: _nameController.text,
          photoURL: _effectivePhotoUrl(),
          department: primaryEducation?.fieldOfStudy,
          batch: primaryEducation?.endYear,
          degree: primaryEducation?.degree,
          instituteId: _instituteIdController.text,
          mobile: _mobileController.text,
          designation: primaryExperience?.title,
          company: primaryExperience?.company,
          city: selectedCity,
          state: selectedState,
          country: selectedCountry,
          headline: _headlineController.text,
          skills: _skillsController.text
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList(),
          linkedin: _linkedinController.text,
          experiences: validExperiences,
          educations: validEducations,
          role: 'Alumni',
        );

        if (response.statusCode == 200) {
          Get.snackbar(
            'Profile Updated',
            '',
            duration: const Duration(seconds: 1),
            snackPosition: SnackPosition.BOTTOM,
          );
          Get.offAllNamed(AppRoutes.navigation);
        }
      } else {
        Get.snackbar(
          'Incomplete Profile',
          'Add required location info and at least one education entry.',
          duration: const Duration(seconds: 2),
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error Occurred',
        'Something went wrong',
        duration: const Duration(seconds: 1),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      Get.find<SplashController>().isLoading.value = false;
    }
  }

  String _effectivePhotoUrl() {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (_isMeaningful(firebaseUser?.photoURL)) {
      return firebaseUser!.photoURL!;
    }
    if (_isMeaningful(widget.user.photoURL)) {
      return widget.user.photoURL;
    }
    return 'Nill';
  }

  final User? user = FirebaseAuth.instance.currentUser;
  static const _totalSteps = 5;

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return BasicInfoStep(
          nameController: _nameController,
          emailController: _emailController,
        );
      case 1:
        return ProfileSetupStep(
          headlineController: _headlineController,
          mobileController: _mobileController,
          countries: countries,
          states: states,
          cities: cities,
          selectedCountry: selectedCountry,
          selectedState: selectedState,
          selectedCity: selectedCity,
          onCountryChanged: (country) {
            setState(() {
              selectedCountry = country;
              selectedState = null;
              selectedCity = null;
              states = [];
              cities = [];
            });
            if (country != null) {
              fetchStates(country);
            }
          },
          onStateChanged: (state) {
            setState(() {
              selectedState = state;
              selectedCity = null;
              cities = [];
            });
            if (state != null && selectedCountry != null) {
              fetchCities(state, selectedCountry!);
            }
          },
          onCityChanged: (city) {
            setState(() {
              selectedCity = city;
            });
          },
        );
      case 2:
        return AcademicDetailsStep(
          years: years,
          degreesData: degreesData,
          educations: _educations,
          onEducationChanged: _updateEducation,
          onAddEducation: _addEducation,
          onRemoveEducation: _removeEducation,
          instituteIdController: _instituteIdController,
        );
      case 3:
        return ProfessionalDetailsStep(
          experiences: _experiences,
          onExperienceChanged: _updateExperience,
          onAddExperience: _addExperience,
          onRemoveExperience: _removeExperience,
          linkedinController: _linkedinController,
        );
      case 4:
        return SkillsStep(
          skillsController: _skillsController,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  void _goToNextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      return;
    }
    handleFinishClick();
  }

  void _goToPreviousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ProfileCreationTheme.of(context);
    final photoUrl = _isMeaningful(widget.user.photoURL)
        ? widget.user.photoURL
        : user?.photoURL;
    final splashController = Get.find<SplashController>();
    final loading = ColoredBox(
      color: theme.surfaceMuted,
      child: Center(
        child: Lottie.asset('assets/loader/loader.json', width: 150, height: 150),
      ),
    );

    final profile = ProfileAvatarPicker(
      onTap: _pickImage,
      pickedImage: _pickedImage,
      photoUrl: photoUrl,
    );

    return FutureBuilder<void>(
      future: myData,
      builder: (ctx, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: theme.surfaceMuted,
            body: loading,
          );
        }

        return Stack(
          children: [
            GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Scaffold(
                backgroundColor: theme.surfaceMuted,
                appBar: AppBar(
                  backgroundColor: theme.surface,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back, color: theme.textPrimary),
                    onPressed: Get.back,
                  ),
                  title: Text(
                    'Edit profile',
                    style: AppTextStyles.titleMedium(color: theme.textPrimary),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(1),
                    child: Divider(height: 1, color: theme.border),
                  ),
                ),
                body: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_currentStep == 0) ...[
                              profile,
                              const SizedBox(height: 20),
                              Text(
                                'Tell us about you',
                                style: AppTextStyles.pageTitle(
                                  color: theme.textPrimary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Complete your profile so alumni can discover and connect with you.',
                                style: AppTextStyles.body(color: theme.textSecondary),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                            ],
                            ProfileCreationStepIndicator(
                              theme: theme,
                              currentStep: _currentStep,
                              totalSteps: _totalSteps,
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: theme.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: theme.border),
                                boxShadow: const [
                                  BoxShadow(
                                    color: AppColors.black12,
                                    blurRadius: 10,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: KeyedSubtree(
                                  key: ValueKey<int>(_currentStep),
                                  child: _buildStepContent(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ProfileCreationNavBar(
                      theme: theme,
                      currentStep: _currentStep,
                      totalSteps: _totalSteps,
                      onBack: _currentStep > 0 ? _goToPreviousStep : null,
                      onNext: _goToNextStep,
                    ),
                  ],
                ),
              ),
            ),
            Obx(() => splashController.isLoading.value ? loading : Container()),
          ],
        );
      },
    );
  }
}
