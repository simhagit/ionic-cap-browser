import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/app/theme/app_text_styles.dart';
import 'package:vivahbandhan/core/constants/app_constants.dart';
import 'package:vivahbandhan/core/constants/indian_states.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/core/utils/validators.dart';
import 'package:vivahbandhan/core/widgets/custom_text_field.dart';
import 'package:vivahbandhan/features/profile/presentation/providers/profile_provider.dart';

/// Multi-step profile creation screen with 8 steps using a vertical [Stepper].
///
/// Each step validates its fields before allowing the user to proceed.
/// Progress is saved to Firestore on each step completion so the user
/// can resume later. The final step submits the complete profile.
class CreateProfileScreen extends ConsumerStatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  ConsumerState<CreateProfileScreen> createState() =>
      _CreateProfileScreenState();
}

class _CreateProfileScreenState extends ConsumerState<CreateProfileScreen> {
  // ---------------------------------------------------------------------------
  // Form keys for each step
  // ---------------------------------------------------------------------------
  final _formKeys = List.generate(8, (_) => GlobalKey<FormState>());

  // ---------------------------------------------------------------------------
  // Step 1: Basic Info controllers / state
  // ---------------------------------------------------------------------------
  final _nameController = TextEditingController();
  DateTime? _dateOfBirth;
  Gender? _gender;
  double _heightCm = 165;
  final _weightController = TextEditingController();
  MaritalStatus? _maritalStatus;
  BodyType? _bodyType;
  Complexion? _complexion;
  PhysicalStatus _physicalStatus = PhysicalStatus.normal;

  // ---------------------------------------------------------------------------
  // Step 2: Religious & Community
  // ---------------------------------------------------------------------------
  Religion? _religion;
  String? _caste;
  final _subCasteController = TextEditingController();
  String? _gothram;
  String? _motherTongue;
  String? _manglik;
  bool _casteNoBar = false;

  // ---------------------------------------------------------------------------
  // Step 3: Education & Career
  // ---------------------------------------------------------------------------
  Education? _education;
  final _educationDetailController = TextEditingController();
  final _collegeController = TextEditingController();
  String? _occupation;
  final _employerController = TextEditingController();
  AnnualIncome? _annualIncome;
  final _workingLocationController = TextEditingController();

  // ---------------------------------------------------------------------------
  // Step 4: Family Details
  // ---------------------------------------------------------------------------
  FamilyType? _familyType;
  FamilyStatus? _familyStatus;
  FamilyValues? _familyValues;
  final _fatherOccupationController = TextEditingController();
  final _motherOccupationController = TextEditingController();
  int _brothers = 0;
  int _brothersMarried = 0;
  int _sisters = 0;
  int _sistersMarried = 0;
  final _familyDescriptionController = TextEditingController();

  // ---------------------------------------------------------------------------
  // Step 5: Location
  // ---------------------------------------------------------------------------
  String _country = 'India';
  String? _state;
  String? _city;
  final _nativePlaceController = TextEditingController();
  Citizenship _citizenship = Citizenship.indian;
  ResidencyStatus? _residencyStatus;

  // ---------------------------------------------------------------------------
  // Step 6: Horoscope
  // ---------------------------------------------------------------------------
  bool _horoscopeAvailable = false;
  String? _rashi;
  String? _nakshatra;
  final _padaController = TextEditingController();
  TimeOfDay? _birthTime;
  final _birthPlaceController = TextEditingController();
  String? _horoscopeManglik;

  // ---------------------------------------------------------------------------
  // Step 7: Partner Preferences
  // ---------------------------------------------------------------------------
  RangeValues _preferredAgeRange = const RangeValues(21, 35);
  RangeValues _preferredHeightRange = const RangeValues(150, 185);
  final List<String> _preferredReligions = [];
  final List<String> _preferredCastes = [];
  Education? _preferredEducation;
  AnnualIncome? _preferredMinIncome;
  final _locationPreferenceController = TextEditingController();
  DietPreference? _preferredDiet;
  SmokingHabit? _preferredSmoking;
  DrinkingHabit? _preferredDrinking;

  // ---------------------------------------------------------------------------
  // Step 8: Photos & Review
  // ---------------------------------------------------------------------------
  final List<File> _selectedPhotos = [];
  int _profilePhotoIndex = 0;
  final _aboutMeController = TextEditingController();
  final _partnerExpectationsController = TextEditingController();

  // ---------------------------------------------------------------------------
  // General
  // ---------------------------------------------------------------------------
  CreatedBy _createdBy = CreatedBy.self_;
  DietPreference _diet = DietPreference.vegetarian;
  SmokingHabit _smoking = SmokingHabit.no;
  DrinkingHabit _drinking = DrinkingHabit.no;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _subCasteController.dispose();
    _educationDetailController.dispose();
    _collegeController.dispose();
    _employerController.dispose();
    _workingLocationController.dispose();
    _fatherOccupationController.dispose();
    _motherOccupationController.dispose();
    _familyDescriptionController.dispose();
    _nativePlaceController.dispose();
    _padaController.dispose();
    _birthPlaceController.dispose();
    _locationPreferenceController.dispose();
    _aboutMeController.dispose();
    _partnerExpectationsController.dispose();
    super.dispose();
  }

  Future<void> _loadDraft() async {
    final controller = ref.read(profileControllerProvider.notifier);
    final draft = await controller.loadDraft();
    if (draft == null) return;

    final step = draft['currentStep'] as int? ?? 0;
    if (mounted) {
      ref.read(profileCreationStepProvider.notifier).state = step;
      // Restore fields from draft data per step
      _restoreDraftFields(draft);
    }
  }

  void _restoreDraftFields(Map<String, dynamic> draft) {
    // Step 0 data
    final step0 = draft['stepData_0'] as Map<String, dynamic>?;
    if (step0 != null) {
      _nameController.text = step0['fullName'] as String? ?? '';
      if (step0['dateOfBirth'] != null) {
        _dateOfBirth = DateTime.tryParse(step0['dateOfBirth'] as String);
      }
      _gender = Gender.fromJsonValue(step0['gender'] as String?);
      _heightCm = (step0['heightInCm'] as num?)?.toDouble() ?? 165;
      _weightController.text =
          (step0['weightInKg'] as num?)?.toString() ?? '';
      _maritalStatus =
          MaritalStatus.fromJsonValue(step0['maritalStatus'] as String?);
      _bodyType = BodyType.fromJsonValue(step0['bodyType'] as String?);
      _complexion =
          Complexion.fromJsonValue(step0['complexion'] as String?);
    }
    // Additional step restoration can be added similarly
    if (mounted) setState(() {});
  }

  int get _currentStep => ref.read(profileCreationStepProvider);

  void _goToStep(int step) {
    ref.read(profileCreationStepProvider.notifier).state = step;
    setState(() {});
  }

  // ---------------------------------------------------------------------------
  // Step validation + save
  // ---------------------------------------------------------------------------

  bool _validateCurrentStep() {
    return _formKeys[_currentStep].currentState?.validate() ?? false;
  }

  Future<void> _onStepContinue() async {
    if (!_validateCurrentStep()) return;

    // Extra validations for steps with non-form-field state
    if (_currentStep == 0 && (_gender == null || _maritalStatus == null ||
        _bodyType == null || _complexion == null || _dateOfBirth == null)) {
      _showSnackBar('Please fill all required fields');
      return;
    }
    if (_currentStep == 1 && (_religion == null || _motherTongue == null)) {
      _showSnackBar('Please select religion and mother tongue');
      return;
    }
    if (_currentStep == 2 &&
        (_education == null || _occupation == null || _annualIncome == null)) {
      _showSnackBar('Please fill education, occupation and income');
      return;
    }
    if (_currentStep == 3 &&
        (_familyType == null || _familyStatus == null ||
            _familyValues == null)) {
      _showSnackBar('Please fill all family details');
      return;
    }
    if (_currentStep == 4 && (_state == null || _city == null)) {
      _showSnackBar('Please select state and city');
      return;
    }

    // Save draft for this step
    await _saveDraftForCurrentStep();

    if (_currentStep < 7) {
      _goToStep(_currentStep + 1);
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      _goToStep(_currentStep - 1);
    }
  }

  Future<void> _saveDraftForCurrentStep() async {
    final controller = ref.read(profileControllerProvider.notifier);
    final stepData = _getStepData(_currentStep);
    await controller.saveDraftStep(_currentStep, stepData);
  }

  Map<String, dynamic> _getStepData(int step) {
    switch (step) {
      case 0:
        return {
          'fullName': _nameController.text.trim(),
          'dateOfBirth': _dateOfBirth?.toIso8601String(),
          'gender': _gender?.jsonValue,
          'heightInCm': _heightCm,
          'weightInKg': double.tryParse(_weightController.text.trim()),
          'maritalStatus': _maritalStatus?.jsonValue,
          'bodyType': _bodyType?.jsonValue,
          'complexion': _complexion?.jsonValue,
          'physicalStatus': _physicalStatus.jsonValue,
        };
      case 1:
        return {
          'religion': _religion?.jsonValue,
          'caste': _caste ?? '',
          'subCaste': _subCasteController.text.trim(),
          'gothram': _gothram,
          'motherTongue': _motherTongue ?? '',
          'dosham': _manglik,
          'casteNoBar': _casteNoBar,
        };
      case 2:
        return {
          'education': _education?.jsonValue,
          'educationDetail': _educationDetailController.text.trim(),
          'college': _collegeController.text.trim(),
          'occupation': _occupation ?? '',
          'employerName': _employerController.text.trim(),
          'annualIncome': _annualIncome?.jsonValue,
          'workingLocation': _workingLocationController.text.trim(),
        };
      case 3:
        return {
          'familyType': _familyType?.jsonValue,
          'familyStatus': _familyStatus?.jsonValue,
          'familyValues': _familyValues?.jsonValue,
          'fatherOccupation': _fatherOccupationController.text.trim(),
          'motherOccupation': _motherOccupationController.text.trim(),
          'brothers': _brothers,
          'brothersMarried': _brothersMarried,
          'sisters': _sisters,
          'sistersMarried': _sistersMarried,
          'familyDescription': _familyDescriptionController.text.trim(),
        };
      case 4:
        return {
          'country': _country,
          'state': _state ?? '',
          'city': _city ?? '',
          'nativePlace': _nativePlaceController.text.trim(),
          'citizenship': _citizenship.jsonValue,
          'residencyStatus': _residencyStatus?.jsonValue,
        };
      case 5:
        return {
          'horoscopeAvailable': _horoscopeAvailable,
          'rashi': _rashi,
          'nakshatra': _nakshatra,
          'pada': _padaController.text.trim(),
          'manglik': _horoscopeManglik,
          'birthTime': _birthTime != null
              ? '${_birthTime!.hour}:${_birthTime!.minute.toString().padLeft(2, '0')}'
              : null,
          'birthPlace': _birthPlaceController.text.trim(),
        };
      case 6:
        return {
          'partnerPreference': {
            'ageMin': _preferredAgeRange.start,
            'ageMax': _preferredAgeRange.end,
            'heightMin': _preferredHeightRange.start,
            'heightMax': _preferredHeightRange.end,
            'religions': _preferredReligions,
            'castes': _preferredCastes,
            'education': _preferredEducation != null
                ? [_preferredEducation!.jsonValue]
                : [],
            'minIncome': _preferredMinIncome?.jsonValue,
            'diet': _preferredDiet?.jsonValue,
            'smoking': _preferredSmoking?.jsonValue,
            'drinking': _preferredDrinking?.jsonValue,
          },
        };
      case 7:
        return {
          'aboutMe': _aboutMeController.text.trim(),
          'partnerExpectations': _partnerExpectationsController.text.trim(),
          'photoCount': _selectedPhotos.length,
          'createdBy': _createdBy.jsonValue,
          'diet': _diet.jsonValue,
          'smoking': _smoking.jsonValue,
          'drinking': _drinking.jsonValue,
        };
      default:
        return {};
    }
  }

  // ---------------------------------------------------------------------------
  // Submit Profile
  // ---------------------------------------------------------------------------

  Future<void> _submitProfile() async {
    if (!_validateCurrentStep()) return;
    if (_selectedPhotos.isEmpty) {
      _showSnackBar('Please upload at least 1 photo');
      return;
    }
    if (_aboutMeController.text.trim().isEmpty) {
      _showSnackBar('Please write something about yourself');
      return;
    }

    setState(() => _isSubmitting = true);

    // Collect all step data into one map
    final allData = <String, dynamic>{};
    for (int i = 0; i <= 7; i++) {
      allData.addAll(_getStepData(i));
    }

    // Calculate age
    if (_dateOfBirth != null) {
      final now = DateTime.now();
      int age = now.year - _dateOfBirth!.year;
      if (now.month < _dateOfBirth!.month ||
          (now.month == _dateOfBirth!.month && now.day < _dateOfBirth!.day)) {
        age--;
      }
      allData['age'] = age;
    }

    allData['createdBy'] = _createdBy.jsonValue;
    allData['diet'] = _diet.jsonValue;
    allData['smoking'] = _smoking.jsonValue;
    allData['drinking'] = _drinking.jsonValue;
    allData['photoUrls'] = <String>[];
    allData['profilePhotoUrl'] = null;

    final controller = ref.read(profileControllerProvider.notifier);

    // Create profile first
    await controller.createProfile(allData);

    final state = ref.read(profileControllerProvider);

    if (state.error != null) {
      if (mounted) {
        _showSnackBar(state.error!);
        setState(() => _isSubmitting = false);
      }
      return;
    }

    // Upload photos
    final profileId = state.profileId;
    if (profileId != null) {
      for (int i = 0; i < _selectedPhotos.length; i++) {
        final url =
            await controller.uploadPhoto(profileId, _selectedPhotos[i]);
        if (i == _profilePhotoIndex && url != null) {
          await controller.setProfilePhoto(profileId, url);
        }
      }
    }

    if (mounted) {
      setState(() => _isSubmitting = false);
      _showSnackBar('Profile created successfully!');
      context.go('/home');
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  int _calculateAge(DateTime dob) {
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }

  String _heightDisplayString(double cm) {
    final totalInches = cm / 2.54;
    final feet = totalInches ~/ 12;
    final inches = (totalInches % 12).round();
    return "$feet' $inches\" (${cm.round()} cm)";
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - AppConstants.maxAge),
      lastDate: DateTime(now.year - AppConstants.minAge),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimaryLight,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _dateOfBirth = picked);
    }
  }

  Future<void> _pickBirthTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _birthTime ?? const TimeOfDay(hour: 6, minute: 0),
    );
    if (picked != null) {
      setState(() => _birthTime = picked);
    }
  }

  Future<void> _pickPhoto() async {
    if (_selectedPhotos.length >= 10) {
      _showSnackBar('Maximum 10 photos allowed');
      return;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.primary),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );

    if (picked != null) {
      setState(() {
        _selectedPhotos.add(File(picked.path));
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final currentStep = ref.watch(profileCreationStepProvider);
    final controllerState = ref.watch(profileControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (currentStep > 0) {
              _onStepCancel();
            } else {
              context.pop();
            }
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Step ${currentStep + 1} / 8',
                style: AppTextStyles.bodySmall.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: _isSubmitting
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  SizedBox(height: 16),
                  Text('Creating your profile...'),
                ],
              ),
            )
          : Stepper(
              type: StepperType.vertical,
              currentStep: currentStep,
              onStepContinue: _onStepContinue,
              onStepCancel: _onStepCancel,
              onStepTapped: (step) {
                // Only allow going back to completed steps
                if (step < currentStep) {
                  _goToStep(step);
                }
              },
              controlsBuilder: _buildStepControls,
              steps: [
                _buildBasicInfoStep(currentStep),
                _buildReligiousStep(currentStep),
                _buildEducationStep(currentStep),
                _buildFamilyStep(currentStep),
                _buildLocationStep(currentStep),
                _buildHoroscopeStep(currentStep),
                _buildPartnerPreferencesStep(currentStep),
                _buildPhotoReviewStep(currentStep),
              ],
            ),
    );
  }

  // ---------------------------------------------------------------------------
  // Step Controls Builder
  // ---------------------------------------------------------------------------

  Widget _buildStepControls(BuildContext context, ControlsDetails details) {
    final isLastStep = _currentStep == 7;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: isLastStep ? _submitProfile : details.onStepContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(isLastStep ? 'Submit Profile' : 'Continue'),
            ),
          ),
          if (_currentStep > 0) ...[
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: details.onStepCancel,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Back'),
            ),
          ],
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 1: Basic Info
  // ═══════════════════════════════════════════════════════════════════════════

  Step _buildBasicInfoStep(int currentStep) {
    return Step(
      title: const Text('Basic Info'),
      subtitle: const Text('Personal details'),
      isActive: currentStep >= 0,
      state: currentStep > 0 ? StepState.complete : StepState.indexed,
      content: Form(
        key: _formKeys[0],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Created By
            Text('Profile Created By', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: CreatedBy.values.map((cb) {
                return ChoiceChip(
                  label: Text(cb.displayName),
                  selected: _createdBy == cb,
                  selectedColor: AppColors.primary.withAlpha(30),
                  onSelected: (sel) {
                    if (sel) setState(() => _createdBy = cb);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Full Name
            CustomTextField(
              controller: _nameController,
              label: 'Full Name *',
              hint: 'Enter full name',
              prefixIcon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              validator: Validators.validateName,
            ),
            const SizedBox(height: 16),

            // Date of Birth
            Text('Date of Birth *', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDateOfBirth,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.dividerLight),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 20, color: AppColors.textSecondaryLight),
                    const SizedBox(width: 12),
                    Text(
                      _dateOfBirth != null
                          ? '${DateFormat('dd MMM yyyy').format(_dateOfBirth!)} (Age: ${_calculateAge(_dateOfBirth!)})'
                          : 'Select date of birth',
                      style: _dateOfBirth != null
                          ? AppTextStyles.bodyMedium
                          : AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondaryLight),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Gender
            Text('Gender *', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: Gender.values.map((g) {
                return ChoiceChip(
                  label: Text(g.displayName),
                  selected: _gender == g,
                  selectedColor: AppColors.primary.withAlpha(30),
                  onSelected: (sel) {
                    if (sel) setState(() => _gender = g);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Height slider
            Text(
              'Height *: ${_heightDisplayString(_heightCm)}',
              style: AppTextStyles.labelLarge,
            ),
            Slider(
              value: _heightCm,
              min: AppConstants.minHeightCm.toDouble(),
              max: AppConstants.maxHeightCm.toDouble(),
              divisions: AppConstants.maxHeightCm - AppConstants.minHeightCm,
              activeColor: AppColors.primary,
              label: _heightDisplayString(_heightCm),
              onChanged: (v) => setState(() => _heightCm = v),
            ),
            const SizedBox(height: 8),

            // Weight
            CustomTextField(
              controller: _weightController,
              label: 'Weight (kg)',
              hint: 'e.g. 65',
              prefixIcon: Icons.fitness_center,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Marital Status
            _buildDropdown<MaritalStatus>(
              label: 'Marital Status *',
              value: _maritalStatus,
              items: MaritalStatus.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _maritalStatus = v),
            ),
            const SizedBox(height: 16),

            // Body Type
            _buildDropdown<BodyType>(
              label: 'Body Type *',
              value: _bodyType,
              items: BodyType.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _bodyType = v),
            ),
            const SizedBox(height: 16),

            // Complexion
            _buildDropdown<Complexion>(
              label: 'Complexion *',
              value: _complexion,
              items: Complexion.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _complexion = v),
            ),
            const SizedBox(height: 16),

            // Physical Status
            Text('Physical Status', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: PhysicalStatus.values.map((ps) {
                return ChoiceChip(
                  label: Text(ps.displayName),
                  selected: _physicalStatus == ps,
                  selectedColor: AppColors.primary.withAlpha(30),
                  onSelected: (sel) {
                    if (sel) setState(() => _physicalStatus = ps);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 2: Religious & Community
  // ═══════════════════════════════════════════════════════════════════════════

  Step _buildReligiousStep(int currentStep) {
    final castesForReligion = _religion != null
        ? (AppConstants.castesByReligion[_religion!] ?? [])
        : <String>[];

    return Step(
      title: const Text('Religious & Community'),
      subtitle: const Text('Religion, caste, language'),
      isActive: currentStep >= 1,
      state: currentStep > 1 ? StepState.complete : StepState.indexed,
      content: Form(
        key: _formKeys[1],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Religion
            _buildDropdown<Religion>(
              label: 'Religion *',
              value: _religion,
              items: Religion.values,
              displayName: (e) => e.displayName,
              onChanged: (v) {
                setState(() {
                  _religion = v;
                  _caste = null; // Reset caste when religion changes
                });
              },
            ),
            const SizedBox(height: 16),

            // Caste (filtered by religion)
            if (castesForReligion.isNotEmpty) ...[
              _buildStringDropdown(
                label: 'Caste *',
                value: _caste,
                items: castesForReligion,
                onChanged: (v) => setState(() => _caste = v),
              ),
              const SizedBox(height: 16),
            ],

            // Sub-caste
            CustomTextField(
              controller: _subCasteController,
              label: 'Sub-Caste',
              hint: 'Enter sub-caste (optional)',
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // Gothram (for Hindu)
            if (_religion == Religion.hindu) ...[
              _buildStringDropdown(
                label: 'Gothram',
                value: _gothram,
                items: AppConstants.gotras,
                onChanged: (v) => setState(() => _gothram = v),
              ),
              const SizedBox(height: 16),
            ],

            // Mother Tongue
            _buildStringDropdown(
              label: 'Mother Tongue *',
              value: _motherTongue,
              items: AppConstants.motherTongues,
              onChanged: (v) => setState(() => _motherTongue = v),
            ),
            const SizedBox(height: 16),

            // Manglik / Dosham
            _buildStringDropdown(
              label: 'Manglik / Dosham',
              value: _manglik,
              items: AppConstants.manglikOptions,
              onChanged: (v) => setState(() => _manglik = v),
            ),
            const SizedBox(height: 16),

            // Caste No Bar
            CheckboxListTile(
              value: _casteNoBar,
              onChanged: (v) => setState(() => _casteNoBar = v ?? false),
              title: const Text('Caste No Bar'),
              subtitle: const Text('Open to all castes'),
              activeColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 3: Education & Career
  // ═══════════════════════════════════════════════════════════════════════════

  Step _buildEducationStep(int currentStep) {
    return Step(
      title: const Text('Education & Career'),
      subtitle: const Text('Qualifications and work'),
      isActive: currentStep >= 2,
      state: currentStep > 2 ? StepState.complete : StepState.indexed,
      content: Form(
        key: _formKeys[2],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDropdown<Education>(
              label: 'Education Level *',
              value: _education,
              items: Education.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _education = v),
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _educationDetailController,
              label: 'Education Detail',
              hint: 'e.g. B.Tech in Computer Science',
              prefixIcon: Icons.school_outlined,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _collegeController,
              label: 'College / University',
              hint: 'Enter institution name',
              prefixIcon: Icons.account_balance_outlined,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            _buildStringDropdown(
              label: 'Occupation *',
              value: _occupation,
              items: AppConstants.occupations,
              onChanged: (v) => setState(() => _occupation = v),
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _employerController,
              label: 'Employer / Company',
              hint: 'Enter company name',
              prefixIcon: Icons.business_outlined,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            _buildDropdown<AnnualIncome>(
              label: 'Annual Income *',
              value: _annualIncome,
              items: AnnualIncome.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _annualIncome = v),
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _workingLocationController,
              label: 'Working Location',
              hint: 'City where you work',
              prefixIcon: Icons.location_on_outlined,
              textCapitalization: TextCapitalization.words,
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 4: Family Details
  // ═══════════════════════════════════════════════════════════════════════════

  Step _buildFamilyStep(int currentStep) {
    return Step(
      title: const Text('Family Details'),
      subtitle: const Text('Family background'),
      isActive: currentStep >= 3,
      state: currentStep > 3 ? StepState.complete : StepState.indexed,
      content: Form(
        key: _formKeys[3],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDropdown<FamilyType>(
              label: 'Family Type *',
              value: _familyType,
              items: FamilyType.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _familyType = v),
            ),
            const SizedBox(height: 16),

            _buildDropdown<FamilyStatus>(
              label: 'Family Status *',
              value: _familyStatus,
              items: FamilyStatus.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _familyStatus = v),
            ),
            const SizedBox(height: 16),

            _buildDropdown<FamilyValues>(
              label: 'Family Values *',
              value: _familyValues,
              items: FamilyValues.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _familyValues = v),
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _fatherOccupationController,
              label: "Father's Occupation *",
              hint: "Enter father's occupation",
              prefixIcon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? "Father's occupation is required"
                  : null,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _motherOccupationController,
              label: "Mother's Occupation *",
              hint: "Enter mother's occupation",
              prefixIcon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? "Mother's occupation is required"
                  : null,
            ),
            const SizedBox(height: 16),

            // Brothers
            _buildCounterRow(
              label: 'Brothers',
              value: _brothers,
              onDecrement: () {
                if (_brothers > 0) {
                  setState(() {
                    _brothers--;
                    if (_brothersMarried > _brothers) {
                      _brothersMarried = _brothers;
                    }
                  });
                }
              },
              onIncrement: () => setState(() => _brothers++),
            ),
            if (_brothers > 0) ...[
              const SizedBox(height: 8),
              _buildCounterRow(
                label: 'Brothers Married',
                value: _brothersMarried,
                onDecrement: () {
                  if (_brothersMarried > 0) {
                    setState(() => _brothersMarried--);
                  }
                },
                onIncrement: () {
                  if (_brothersMarried < _brothers) {
                    setState(() => _brothersMarried++);
                  }
                },
              ),
            ],
            const SizedBox(height: 12),

            // Sisters
            _buildCounterRow(
              label: 'Sisters',
              value: _sisters,
              onDecrement: () {
                if (_sisters > 0) {
                  setState(() {
                    _sisters--;
                    if (_sistersMarried > _sisters) {
                      _sistersMarried = _sisters;
                    }
                  });
                }
              },
              onIncrement: () => setState(() => _sisters++),
            ),
            if (_sisters > 0) ...[
              const SizedBox(height: 8),
              _buildCounterRow(
                label: 'Sisters Married',
                value: _sistersMarried,
                onDecrement: () {
                  if (_sistersMarried > 0) {
                    setState(() => _sistersMarried--);
                  }
                },
                onIncrement: () {
                  if (_sistersMarried < _sisters) {
                    setState(() => _sistersMarried++);
                  }
                },
              ),
            ],
            const SizedBox(height: 16),

            CustomTextField(
              controller: _familyDescriptionController,
              label: 'Family Description',
              hint: 'Tell us about your family...',
              maxLines: 3,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 5: Location
  // ═══════════════════════════════════════════════════════════════════════════

  Step _buildLocationStep(int currentStep) {
    final citiesForState = _state != null
        ? (IndianStates.citiesByState[_state!] ?? [])
        : <String>[];

    return Step(
      title: const Text('Location'),
      subtitle: const Text('Where you live'),
      isActive: currentStep >= 4,
      state: currentStep > 4 ? StepState.complete : StepState.indexed,
      content: Form(
        key: _formKeys[4],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Country
            Text('Country', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.dividerLight),
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
              ),
              child: Text(_country, style: AppTextStyles.bodyMedium),
            ),
            const SizedBox(height: 16),

            // State
            _buildStringDropdown(
              label: 'State *',
              value: _state,
              items: IndianStates.indianStates,
              onChanged: (v) {
                setState(() {
                  _state = v;
                  _city = null;
                });
              },
            ),
            const SizedBox(height: 16),

            // City (filtered by state)
            if (citiesForState.isNotEmpty)
              _buildStringDropdown(
                label: 'City *',
                value: _city,
                items: citiesForState,
                onChanged: (v) => setState(() => _city = v),
              ),
            if (citiesForState.isEmpty && _state != null)
              CustomTextField(
                label: 'City *',
                hint: 'Enter city name',
                onChanged: (v) => _city = v,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'City is required'
                    : null,
              ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _nativePlaceController,
              label: 'Native Place',
              hint: 'Your native town/village',
              prefixIcon: Icons.home_outlined,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            _buildDropdown<Citizenship>(
              label: 'Citizenship',
              value: _citizenship,
              items: Citizenship.values,
              displayName: (e) => e.displayName,
              onChanged: (v) {
                if (v != null) setState(() => _citizenship = v);
              },
            ),
            const SizedBox(height: 16),

            if (_citizenship.isOverseas) ...[
              _buildDropdown<ResidencyStatus>(
                label: 'Residency Status',
                value: _residencyStatus,
                items: ResidencyStatus.values,
                displayName: (e) => e.displayName,
                onChanged: (v) => setState(() => _residencyStatus = v),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 6: Horoscope
  // ═══════════════════════════════════════════════════════════════════════════

  Step _buildHoroscopeStep(int currentStep) {
    return Step(
      title: const Text('Horoscope'),
      subtitle: const Text('Astrological details'),
      isActive: currentStep >= 5,
      state: currentStep > 5 ? StepState.complete : StepState.indexed,
      content: Form(
        key: _formKeys[5],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              value: _horoscopeAvailable,
              onChanged: (v) => setState(() => _horoscopeAvailable = v),
              title: const Text('Horoscope Available'),
              subtitle: const Text('Do you have a horoscope chart?'),
              activeColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),

            if (_horoscopeAvailable) ...[
              _buildStringDropdown(
                label: 'Rashi (Zodiac)',
                value: _rashi,
                items: AppConstants.rashis,
                onChanged: (v) => setState(() => _rashi = v),
              ),
              const SizedBox(height: 16),

              _buildStringDropdown(
                label: 'Nakshatra (Star)',
                value: _nakshatra,
                items: AppConstants.nakshatras,
                onChanged: (v) => setState(() => _nakshatra = v),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _padaController,
                label: 'Pada',
                hint: 'e.g. 1, 2, 3, or 4',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              // Birth Time
              Text('Birth Time', style: AppTextStyles.labelLarge),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickBirthTime,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.dividerLight),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 20, color: AppColors.textSecondaryLight),
                      const SizedBox(width: 12),
                      Text(
                        _birthTime != null
                            ? _birthTime!.format(context)
                            : 'Select birth time',
                        style: _birthTime != null
                            ? AppTextStyles.bodyMedium
                            : AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondaryLight),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _birthPlaceController,
                label: 'Birth Place',
                hint: 'City of birth',
                prefixIcon: Icons.location_on_outlined,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),

              _buildStringDropdown(
                label: 'Manglik Status',
                value: _horoscopeManglik,
                items: AppConstants.manglikOptions,
                onChanged: (v) => setState(() => _horoscopeManglik = v),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 7: Partner Preferences
  // ═══════════════════════════════════════════════════════════════════════════

  Step _buildPartnerPreferencesStep(int currentStep) {
    return Step(
      title: const Text('Partner Preferences'),
      subtitle: const Text('What you are looking for'),
      isActive: currentStep >= 6,
      state: currentStep > 6 ? StepState.complete : StepState.indexed,
      content: Form(
        key: _formKeys[6],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Age range
            Text(
              'Preferred Age: ${_preferredAgeRange.start.round()} - ${_preferredAgeRange.end.round()} years',
              style: AppTextStyles.labelLarge,
            ),
            RangeSlider(
              values: _preferredAgeRange,
              min: 18,
              max: 70,
              divisions: 52,
              activeColor: AppColors.primary,
              labels: RangeLabels(
                '${_preferredAgeRange.start.round()}',
                '${_preferredAgeRange.end.round()}',
              ),
              onChanged: (v) => setState(() => _preferredAgeRange = v),
            ),
            const SizedBox(height: 16),

            // Height range
            Text(
              'Preferred Height: ${_preferredHeightRange.start.round()} - ${_preferredHeightRange.end.round()} cm',
              style: AppTextStyles.labelLarge,
            ),
            RangeSlider(
              values: _preferredHeightRange,
              min: 120,
              max: 220,
              divisions: 100,
              activeColor: AppColors.primary,
              labels: RangeLabels(
                '${_preferredHeightRange.start.round()} cm',
                '${_preferredHeightRange.end.round()} cm',
              ),
              onChanged: (v) => setState(() => _preferredHeightRange = v),
            ),
            const SizedBox(height: 16),

            // Preferred Religion (multi-select)
            Text('Preferred Religion', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: Religion.values.map((r) {
                final selected = _preferredReligions.contains(r.displayName);
                return FilterChip(
                  label: Text(r.displayName),
                  selected: selected,
                  selectedColor: AppColors.primary.withAlpha(30),
                  checkmarkColor: AppColors.primary,
                  onSelected: (sel) {
                    setState(() {
                      if (sel) {
                        _preferredReligions.add(r.displayName);
                      } else {
                        _preferredReligions.remove(r.displayName);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Preferred Education
            _buildDropdown<Education>(
              label: 'Minimum Education',
              value: _preferredEducation,
              items: Education.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _preferredEducation = v),
            ),
            const SizedBox(height: 16),

            // Preferred Income
            _buildDropdown<AnnualIncome>(
              label: 'Minimum Income',
              value: _preferredMinIncome,
              items: AnnualIncome.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _preferredMinIncome = v),
            ),
            const SizedBox(height: 16),

            // Location preferences
            CustomTextField(
              controller: _locationPreferenceController,
              label: 'Preferred Location',
              hint: 'e.g. Mumbai, Delhi, Bangalore',
              prefixIcon: Icons.location_on_outlined,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // Diet preference
            _buildDropdown<DietPreference>(
              label: 'Diet Preference',
              value: _preferredDiet,
              items: DietPreference.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _preferredDiet = v),
            ),
            const SizedBox(height: 16),

            // Smoking preference
            _buildDropdown<SmokingHabit>(
              label: 'Smoking Preference',
              value: _preferredSmoking,
              items: SmokingHabit.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _preferredSmoking = v),
            ),
            const SizedBox(height: 16),

            // Drinking preference
            _buildDropdown<DrinkingHabit>(
              label: 'Drinking Preference',
              value: _preferredDrinking,
              items: DrinkingHabit.values,
              displayName: (e) => e.displayName,
              onChanged: (v) => setState(() => _preferredDrinking = v),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 8: Photo Upload & Review
  // ═══════════════════════════════════════════════════════════════════════════

  Step _buildPhotoReviewStep(int currentStep) {
    return Step(
      title: const Text('Photos & Review'),
      subtitle: const Text('Upload photos and finalize'),
      isActive: currentStep >= 7,
      state: StepState.indexed,
      content: Form(
        key: _formKeys[7],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Lifestyle
            Text('Lifestyle', style: AppTextStyles.heading4),
            const SizedBox(height: 12),
            _buildDropdown<DietPreference>(
              label: 'Diet',
              value: _diet,
              items: DietPreference.values,
              displayName: (e) => e.displayName,
              onChanged: (v) {
                if (v != null) setState(() => _diet = v);
              },
            ),
            const SizedBox(height: 12),
            _buildDropdown<SmokingHabit>(
              label: 'Smoking',
              value: _smoking,
              items: SmokingHabit.values,
              displayName: (e) => e.displayName,
              onChanged: (v) {
                if (v != null) setState(() => _smoking = v);
              },
            ),
            const SizedBox(height: 12),
            _buildDropdown<DrinkingHabit>(
              label: 'Drinking',
              value: _drinking,
              items: DrinkingHabit.values,
              displayName: (e) => e.displayName,
              onChanged: (v) {
                if (v != null) setState(() => _drinking = v);
              },
            ),
            const Divider(height: 32),

            // Photos
            Text('Photos (min 1, max 10)', style: AppTextStyles.heading4),
            const SizedBox(height: 12),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: _selectedPhotos.length + 1,
              itemBuilder: (context, index) {
                if (index == _selectedPhotos.length) {
                  // Add photo button
                  return InkWell(
                    onTap: _pickPhoto,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.primary,
                          width: 2,
                          style: BorderStyle.solid,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo,
                              color: AppColors.primary, size: 28),
                          SizedBox(height: 4),
                          Text(
                            'Add Photo',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final isProfilePhoto = index == _profilePhotoIndex;
                return GestureDetector(
                  onTap: () => setState(() => _profilePhotoIndex = index),
                  onLongPress: () {
                    // Remove photo with confirmation
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Remove Photo'),
                        content: const Text(
                            'Are you sure you want to remove this photo?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              setState(() {
                                _selectedPhotos.removeAt(index);
                                if (_profilePhotoIndex >= _selectedPhotos.length) {
                                  _profilePhotoIndex = 0;
                                }
                              });
                            },
                            child: const Text('Remove',
                                style: TextStyle(color: AppColors.error)),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _selectedPhotos[index],
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (isProfilePhoto)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(200),
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Profile Photo',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 4),
            Text(
              'Tap to set as profile photo. Long-press to remove.',
              style: AppTextStyles.caption,
            ),
            const Divider(height: 32),

            // About Me
            CustomTextField(
              controller: _aboutMeController,
              label: 'About Me *',
              hint:
                  'Write a few lines about yourself, your interests, and values...',
              maxLines: 4,
              maxLength: AppConstants.maxBioLength,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please write something about yourself'
                  : null,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _partnerExpectationsController,
              label: 'Partner Expectations',
              hint:
                  'Describe what you are looking for in a life partner...',
              maxLines: 4,
              maxLength: AppConstants.maxBioLength,
              textCapitalization: TextCapitalization.sentences,
            ),
            const Divider(height: 32),

            // Review summary
            Text('Review Summary', style: AppTextStyles.heading4),
            const SizedBox(height: 12),
            _buildReviewSummary(),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewSummary() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _reviewRow('Name', _nameController.text),
            _reviewRow(
                'DOB',
                _dateOfBirth != null
                    ? DateFormat('dd MMM yyyy').format(_dateOfBirth!)
                    : '-'),
            _reviewRow('Gender', _gender?.displayName ?? '-'),
            _reviewRow('Height', _heightDisplayString(_heightCm)),
            _reviewRow('Religion', _religion?.displayName ?? '-'),
            _reviewRow('Caste', _caste ?? '-'),
            _reviewRow('Education', _education?.displayName ?? '-'),
            _reviewRow('Occupation', _occupation ?? '-'),
            _reviewRow('Income', _annualIncome?.displayName ?? '-'),
            _reviewRow('Location', '${_city ?? '-'}, ${_state ?? '-'}'),
            _reviewRow('Photos', '${_selectedPhotos.length} uploaded'),
          ],
        ),
      ),
    );
  }

  Widget _reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: AppTextStyles.labelMedium,
            ),
          ),
          Expanded(
            child: Text(value, style: AppTextStyles.bodyMedium),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Reusable Widget Builders
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required String Function(T) displayName,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelLarge),
        const SizedBox(height: 8),
        DropdownButtonFormField<T>(
          value: value,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.dividerLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.dividerLight),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          items: items.map((item) {
            return DropdownMenuItem<T>(
              value: item,
              child: Text(
                displayName(item),
                style: AppTextStyles.bodyMedium,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildStringDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelLarge),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.dividerLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.dividerLight),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: AppTextStyles.bodyMedium,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildCounterRow({
    required String label,
    required int value,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: AppTextStyles.bodyMedium),
        ),
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          color: AppColors.primary,
          onPressed: onDecrement,
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppTextStyles.labelLarge,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          color: AppColors.primary,
          onPressed: onIncrement,
        ),
      ],
    );
  }
}
