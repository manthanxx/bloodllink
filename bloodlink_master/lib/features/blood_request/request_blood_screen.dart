import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_sizes.dart';
import 'package:bloodlink/core/theme/app_text_styles.dart';
import 'package:bloodlink/models/blood_request_model.dart';
import 'package:bloodlink/models/hospital_model.dart';
import 'package:bloodlink/repositories/auth_repository.dart';
import 'package:bloodlink/repositories/blood_request_repository.dart';
import 'package:bloodlink/repositories/hospital_repository.dart';
import 'package:bloodlink/services/location_service.dart';
import 'package:bloodlink/widgets/buttons/app_button.dart';
import 'package:bloodlink/widgets/common/blood_group_selector.dart';
import 'package:bloodlink/widgets/inputs/app_text_field.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RequestBloodScreen extends StatefulWidget {
  const RequestBloodScreen({super.key});

  @override
  State<RequestBloodScreen> createState() => _RequestBloodScreenState();
}

class _RequestBloodScreenState extends State<RequestBloodScreen> {
  int _currentStep = 0;
  bool _isLoading = false;

  // Selected values
  String? _selectedBloodGroup;
  String _selectedComponent = 'Whole Blood';
  int _quantity = 1;
  HospitalModel? _selectedHospital;
  final _patientNameController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _reasonController = TextEditingController();
  String _urgency = 'Standard';

  @override
  void dispose() {
    _patientNameController.dispose();
    _contactPhoneController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() => _currentStep++);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _submitRequest() async {
    if (_selectedBloodGroup == null || 
        _patientNameController.text.isEmpty || 
        _contactPhoneController.text.isEmpty ||
        _selectedHospital == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final authRepo = context.read<AuthRepository>();
      final requestRepo = context.read<BloodRequestRepository>();
      final locationService = context.read<LocationService>();

      double? lat, lng;
      try {
        final pos = await locationService.getCurrentLocation();
        if (pos != null) {
          lat = pos.latitude;
          lng = pos.longitude;
        }
      } catch (e) {
        debugPrint('Location error: $e');
      }

      final request = BloodRequestModel(
        requesterUid: authRepo.currentUser!.uid,
        patientName: _patientNameController.text.trim(),
        bloodGroup: _selectedBloodGroup!,
        component: _selectedComponent,
        units: _quantity,
        hospitalId: _selectedHospital?.id,
        hospitalName: _selectedHospital?.name ?? 'Manual Location',
        hospitalAddress: _selectedHospital?.address ?? 'Manual Address',
        priority: _urgency,
        isEmergency: _urgency == 'Critical',
        reason: _reasonController.text.trim(),
        latitude: _selectedHospital?.location.latitude ?? lat,
        longitude: _selectedHospital?.location.longitude ?? lng,
        createdAt: DateTime.now(),
      );

      await requestRepo.createRequest(request);
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request Sent Successfully!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Request Blood'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _currentStep == 0 ? () => Navigator.pop(context) : _prevStep,
        ),
      ),
      body: Column(
        children: [
          _buildProgressBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.l),
              child: _buildStepContent(),
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: List.generate(4, (index) {
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: index <= _currentStep ? AppColors.primary : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0: return _stepBloodRequirement();
      case 1: return _stepHospitalSelection();
      case 2: return _stepPatientInfo();
      case 3: return _stepUrgency();
      default: return const SizedBox();
    }
  }

  Widget _stepBloodRequirement() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('What is required?', style: AppTextStyles.headlineLarge),
        const SizedBox(height: 24),
        Text('Blood Group', style: AppTextStyles.titleMedium),
        const SizedBox(height: 12),
        BloodGroupSelector(
          selectedGroup: _selectedBloodGroup,
          onSelected: (g) => setState(() => _selectedBloodGroup = g),
        ),
        const SizedBox(height: 32),
        Text('Component', style: AppTextStyles.titleMedium),
        const SizedBox(height: 12),
        _buildDropdown(['Whole Blood', 'Packed RBC', 'Platelets', 'Plasma'], _selectedComponent, (v) {
          setState(() => _selectedComponent = v);
        }),
        const SizedBox(height: 32),
        Text('Units Required', style: AppTextStyles.titleMedium),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _countButton(Icons.remove, () { if (_quantity > 1) setState(() => _quantity--); }),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text('$_quantity', style: AppTextStyles.displayLarge.copyWith(color: AppColors.primary)),
            ),
            _countButton(Icons.add, () { setState(() => _quantity++); }),
          ],
        ),
      ],
    );
  }

  Widget _stepHospitalSelection() {
    final hospitalRepo = context.watch<HospitalRepository>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Which Hospital?', style: AppTextStyles.headlineLarge),
        const SizedBox(height: 8),
        const Text('Select the hospital where blood is required.', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 24),
        StreamBuilder<List<HospitalModel>>(
          stream: hospitalRepo.watchHospitals(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final hospitals = snapshot.data ?? [];
            if (hospitals.isEmpty) {
              return Center(
                child: Column(
                  children: [
                    const Icon(Icons.info_outline, size: 48, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('No hospitals found in database.'),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                         // Fallback for demo: use a manual entry
                         setState(() => _selectedHospital = HospitalModel(
                           id: 'manual', 
                           name: 'General Hospital', 
                           address: '123 Medical Lane', 
                           location: const GeoPoint(28.6, 77.2)
                         ));
                      },
                      child: const Text('Use Default (Demo)'),
                    )
                  ],
                ),
              );
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: hospitals.length,
              itemBuilder: (context, index) {
                final hospital = hospitals[index];
                final isSelected = _selectedHospital?.id == hospital.id;
                return GestureDetector(
                  onTap: () => setState(() => _selectedHospital = hospital),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.local_hospital, color: AppColors.primary),
                        const SizedBox(width: 16),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(hospital.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(hospital.address, style: const TextStyle(fontSize: 12, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        )),
                        if (isSelected) const Icon(Icons.check_circle, color: AppColors.primary),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _stepPatientInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Patient Details', style: AppTextStyles.headlineLarge),
        const SizedBox(height: 24),
        AppTextField(
          controller: _patientNameController,
          label: 'Patient Full Name',
          hintText: 'Enter name',
          prefixIcon: const Icon(Icons.person),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _contactPhoneController,
          label: 'Contact Number',
          hintText: '10-digit mobile number',
          keyboardType: TextInputType.phone,
          prefixIcon: const Icon(Icons.phone),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _reasonController,
          label: 'Reason / Notes',
          hintText: 'Briefly explain the medical need',
          prefixIcon: const Icon(Icons.note_alt_outlined),
        ),
      ],
    );
  }

  Widget _stepUrgency() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('How urgent is this?', style: AppTextStyles.headlineLarge),
        const SizedBox(height: 24),
        _buildUrgencyCard('Critical', 'Life-threatening emergency, immediate need.', Colors.red),
        _buildUrgencyCard('Urgent', 'Required within 4-6 hours.', Colors.orange),
        _buildUrgencyCard('Standard', 'Required within 24 hours.', Colors.blue),
      ],
    );
  }

  Widget _buildUrgencyCard(String title, String desc, Color color) {
    final isSelected = _urgency == title;
    return GestureDetector(
      onTap: () => setState(() => _urgency = title),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? color : Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(width: 4, height: 40, color: color),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(desc, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_circle, color: color),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.l),
      child: AppButton(
        text: _currentStep == 3 ? 'Submit Request' : 'Continue',
        isLoading: _isLoading,
        onPressed: _currentStep == 3 ? _submitRequest : _nextStep,
      ),
    );
  }

  Widget _buildDropdown(List<String> options, String selected, Function(String) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selected,
          isExpanded: true,
          items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
          onChanged: (v) => onChanged(v!),
        ),
      ),
    );
  }

  Widget _countButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
    );
  }
}
