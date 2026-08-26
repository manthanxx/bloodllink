import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class ProfileCompletionScreen extends StatefulWidget {
  const ProfileCompletionScreen({super.key});

  @override
  State<ProfileCompletionScreen> createState() => _ProfileCompletionScreenState();
}

class _ProfileCompletionScreenState extends State<ProfileCompletionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _vehicleNumberController = TextEditingController();
  String _selectedVehicleType = 'Motorcycle';
  String _selectedCity = 'Select City';

  final List<String> _vehicleTypes = ['Motorcycle', 'Car', 'Van', 'Bicycle'];
  final List<String> _cities = ['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Profile'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.allL,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: AppColors.backgroundLight,
                    child: const Icon(Icons.person, size: 80, color: AppColors.iconColor),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
              AppSpacing.heightL,
              AppTextField(
                label: 'Residential Address',
                hint: '123 Main St, Apt 4B',
                controller: _addressController,
                prefixIcon: Icons.home_outlined,
                validator: (value) => value!.isEmpty ? 'Address is required' : null,
              ),
              AppSpacing.heightM,
              
              // Custom Dropdown for City
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'City',
                    style: AppTextStyles.subtitle2.copyWith(color: AppColors.textPrimary),
                  ),
                  AppSpacing.heightXs,
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCity == 'Select City' ? null : _selectedCity,
                    hint: const Text('Select City'),
                    decoration: const InputDecoration(),
                    items: _cities.map((city) {
                      return DropdownMenuItem(value: city, child: Text(city));
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedCity = value!),
                  ),
                ],
              ),
              
              AppSpacing.heightM,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vehicle Type',
                    style: AppTextStyles.subtitle2.copyWith(color: AppColors.textPrimary),
                  ),
                  AppSpacing.heightXs,
                  DropdownButtonFormField<String>(
                    initialValue: _selectedVehicleType,
                    decoration: const InputDecoration(),
                    items: _vehicleTypes.map((type) {
                      return DropdownMenuItem(value: type, child: Text(type));
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedVehicleType = value!),
                  ),
                ],
              ),
              
              AppSpacing.heightM,
              AppTextField(
                label: 'Vehicle Plate Number',
                hint: 'ABC-1234',
                controller: _vehicleNumberController,
                prefixIcon: Icons.directions_car_outlined,
                validator: (value) => value!.isEmpty ? 'Vehicle number is required' : null,
              ),
              AppSpacing.heightXl,
              AppButton(
                text: 'SUBMIT FOR VERIFICATION',
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    context.push('/verification');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
