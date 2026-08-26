import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_sizes.dart';
import 'package:flutter/material.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      {'q': 'How often can I donate blood?', 'a': 'You can donate whole blood every 56 days.'},
      {'q': 'Is it safe to donate blood?', 'a': 'Yes, blood donation is a safe process. New, sterile equipment is used for each donor.'},
      {'q': 'What should I eat before donating?', 'a': 'Eat a healthy, low-fat meal and drink plenty of water.'},
      {'q': 'How long does the donation take?', 'a': 'The actual donation takes about 8-10 minutes, but the whole process takes about an hour.'},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('FAQs')),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSizes.l),
        itemCount: faqs.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: ExpansionTile(
              title: Text(faqs[index]['q']!, style: const TextStyle(fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(faqs[index]['a']!),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
