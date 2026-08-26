import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_sizes.dart';
import 'package:bloodlink/core/theme/app_text_styles.dart';
import 'package:bloodlink/models/blood_bank_model.dart';
import 'package:bloodlink/repositories/hospital_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BloodBanksScreen extends StatelessWidget {
  const BloodBanksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hospitalRepo = context.watch<HospitalRepository>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Blood Banks')),
      body: StreamBuilder<List<BloodBankModel>>(
        stream: hospitalRepo.watchBloodBanks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final banks = snapshot.data ?? [];
          if (banks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.business_rounded, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text('No blood banks found', style: AppTextStyles.bodyLarge.copyWith(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSizes.l),
            itemCount: banks.length,
            itemBuilder: (context, index) {
              final bank = banks[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bank.name, style: AppTextStyles.titleLarge),
                    const SizedBox(height: 4),
                    Text(bank.address, style: AppTextStyles.bodyMedium),
                    const Divider(height: 24),
                    const Text('Available Units:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: bank.stock.entries.map((entry) => Chip(
                        label: Text('${entry.key}: ${entry.value}', style: const TextStyle(fontSize: 10)),
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        side: BorderSide.none,
                      )).toList(),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
