import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../models/blood_request_model.dart';
import '../../services/blood_request_service.dart';
import '../../services/partner_service.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedBloodGroup = 'O+';
  String _selectedComponent = 'Whole Blood';
  String _selectedPriority = 'Normal';
  final _quantityController = TextEditingController(text: '1');
  final _referenceController = TextEditingController();

  final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  final List<String> _components = ['Whole Blood', 'PRBC', 'Platelets', 'FFP', 'Cryoprecipitate'];
  final List<String> _priorities = ['Normal', 'Urgent', 'Emergency'];

  void _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        final partnerService = context.read<PartnerService>();
        final bloodRequestService = context.read<BloodRequestService>();
        
        final hospitalId = partnerService.currentPartner?.id ?? '';
        final requestId = 'REQ-${DateTime.now().millisecondsSinceEpoch}';

        final request = BloodRequestModel(
          id: requestId,
          hospitalId: hospitalId,
          bloodGroup: _selectedBloodGroup,
          component: _selectedComponent,
          units: _quantityController.text,
          priority: _selectedPriority,
          createdAt: DateTime.now(),
          patientReference: _referenceController.text,
        );

        await bloodRequestService.createRequest(request);

        if (mounted) {
          Navigator.pop(context); // Close loading
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Blood request submitted successfully')),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context); // Close loading
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Blood Request'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.allL,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Request Details', style: AppTextStyles.subtitle1),
              AppSpacing.heightM,
              
              const Text('Blood Group', style: AppTextStyles.caption),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _bloodGroups.map((group) {
                  final isSelected = _selectedBloodGroup == group;
                  return ChoiceChip(
                    label: Text(group),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) setState(() => _selectedBloodGroup = group);
                    },
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
                  );
                }).toList(),
              ),
              
              AppSpacing.heightL,
              const Text('Blood Component', style: AppTextStyles.caption),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedComponent,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: _components.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedComponent = val!),
              ),
              
              AppSpacing.heightL,
              AppTextField(
                label: 'Quantity (Units)',
                hint: 'e.g. 2',
                controller: _quantityController,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.scale_outlined,
                validator: (value) => value!.isEmpty ? 'Enter quantity' : null,
              ),
              
              AppSpacing.heightL,
              const Text('Priority Level', style: AppTextStyles.caption),
              const SizedBox(height: 8),
              Row(
                children: _priorities.map((p) {
                  final isSelected = _selectedPriority == p;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Center(child: Text(p)),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedPriority = p);
                        },
                        selectedColor: p == 'Emergency' ? Colors.red : (p == 'Urgent' ? Colors.orange : AppColors.primary),
                        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
                      ),
                    ),
                  );
                }).toList(),
              ),
              
              AppSpacing.heightL,
              AppTextField(
                label: 'Patient Reference / Emergency Note',
                hint: 'e.g. Patient ID or Ward Number',
                controller: _referenceController,
                prefixIcon: Icons.note_add_outlined,
              ),
              
              AppSpacing.heightXl,
              AppButton(
                text: 'SUBMIT REQUEST',
                onPressed: _handleSubmit,
              ),
              AppSpacing.heightL,
            ],
          ),
        ),
      ),
    );
  }
}
