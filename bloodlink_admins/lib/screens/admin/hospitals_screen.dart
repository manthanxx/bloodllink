import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/hospital.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_widgets.dart';

class HospitalsScreen extends StatefulWidget {
  const HospitalsScreen({super.key});

  @override
  State<HospitalsScreen> createState() => _HospitalsScreenState();
}

class _HospitalsScreenState extends State<HospitalsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Hospital>>(
      stream: context.read<FirestoreService>().getHospitals(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final hospitals = (snapshot.data ?? []).where((h) {
          return h.name.toLowerCase().contains(_searchQuery.toLowerCase());
        }).toList();

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeader(
                title: 'Hospital Network',
                subtitle: 'Manage and verify registered medical facilities within the Blood Link system',
                actions: [
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Export Directory'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showRegisterHospitalDialog(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Register Hospital'),
                  ),
                ],
              ),
              // Toolbar
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search hospitals by name...',
                          prefixIcon: Icon(Icons.search, size: 20),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                        onChanged: (val) => setState(() => _searchQuery = val),
                      ),
                    ),
                    const SizedBox(width: 16),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.filter_list, size: 18),
                      label: const Text('Filters'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: AppCard(
                  title: 'Registered Facilities',
                  padding: EdgeInsets.zero,
                  child: hospitals.isEmpty
                      ? _buildEmptyState()
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: DataTable(
                              horizontalMargin: 20,
                              headingRowHeight: 56,
                              dataRowMaxHeight: 64,
                              columns: const [
                                DataColumn(label: Text('HOSPITAL NAME')),
                                DataColumn(label: Text('LOCATION')),
                                DataColumn(label: Text('REG NUMBER')),
                                DataColumn(label: Text('CONTACT')),
                                DataColumn(label: Text('VERIFICATION')),
                                DataColumn(label: Text('ACTIONS')),
                              ],
                              rows: hospitals.map((hospital) {
                                return DataRow(cells: [
                                  DataCell(
                                    Row(
                                      children: [
                                        const CircleAvatar(
                                          radius: 14, 
                                          backgroundColor: AppColors.info, 
                                          child: Icon(Icons.local_hospital, size: 16, color: Colors.white),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(hospital.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      ],
                                    ),
                                  ),
                                  DataCell(Text(hospital.address.contains(',') ? hospital.address.split(',').last.trim() : hospital.address, style: const TextStyle(fontSize: 12))),
                                  DataCell(Text(hospital.registrationNumber, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary))),
                                  DataCell(Text(hospital.contact, style: const TextStyle(fontSize: 12))),
                                  DataCell(
                                    AppStatusBadge(
                                      label: hospital.isVerified ? 'VERIFIED' : 'PENDING',
                                      color: hospital.isVerified ? AppColors.success : AppColors.warning,
                                    ),
                                  ),
                                  DataCell(
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.info),
                                          onPressed: () => _showEditHospitalDialog(context, hospital),
                                        ),
                                        PopupMenuButton<String>(
                                          icon: const Icon(Icons.more_vert, size: 18),
                                          onSelected: (val) {
                                            // Handle hospital status updates if needed
                                          },
                                          itemBuilder: (context) => [
                                            PopupMenuItem(value: 'verify', child: Text(hospital.isVerified ? 'Revoke Verification' : 'Verify Hospital')),
                                            const PopupMenuItem(value: 'suspend', child: Text('Suspend Facility')),
                                            const PopupMenuItem(value: 'delete', child: Text('Remove from Network', style: TextStyle(color: AppColors.error))),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ]);
                              }).toList(),
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.local_hospital_outlined, size: 64, color: AppColors.textLight),
          SizedBox(height: 16),
          Text('No hospitals found.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(height: 8),
          Text('Try adjusting your search query or register a new facility.', style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  void _showRegisterHospitalDialog(BuildContext context) {
    // This would now interact with FirestoreService to add a hospital
  }

  void _showEditHospitalDialog(BuildContext context, Hospital hospital) {
    // This would now interact with FirestoreService to update a hospital
  }
}
