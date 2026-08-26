import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../models/blood_bank.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_widgets.dart';

class BloodBanksScreen extends StatefulWidget {
  const BloodBanksScreen({super.key});

  @override
  State<BloodBanksScreen> createState() => _BloodBanksScreenState();
}

class _BloodBanksScreenState extends State<BloodBanksScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BloodBank>>(
      stream: context.read<FirestoreService>().getBloodBanks(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final bloodBanks = (snapshot.data ?? []).where((bb) {
          return bb.name.toLowerCase().contains(_searchQuery.toLowerCase());
        }).toList();

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeader(
                title: 'Blood Bank Directory',
                subtitle: 'Monitor network nodes, verify operational status, and manage access',
                actions: [
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download, size: 16),
                    label: const Text('Export CSV'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Onboard Blood Bank'),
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
                          hintText: 'Search blood banks by name...',
                          prefixIcon: Icon(Icons.search, size: 20),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                        onChanged: (val) => setState(() => _searchQuery = val),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: AppCard(
                  title: 'Active Network Nodes',
                  padding: EdgeInsets.zero,
                  child: bloodBanks.isEmpty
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
                                DataColumn(label: Text('BLOOD BANK')),
                                DataColumn(label: Text('LOCATION')),
                                DataColumn(label: Text('LICENSE')),
                                DataColumn(label: Text('JOINED')),
                                DataColumn(label: Text('STATUS')),
                                DataColumn(label: Text('ACTIONS')),
                              ],
                              rows: bloodBanks.map((bb) {
                                return DataRow(cells: [
                                  DataCell(
                                    Row(
                                      children: [
                                        const CircleAvatar(
                                          radius: 14, 
                                          backgroundColor: AppColors.lightRed, 
                                          child: Icon(Icons.business, size: 16, color: AppColors.primaryRed),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(bb.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      ],
                                    ),
                                  ),
                                  DataCell(Text(bb.address.split(',').last.trim(), style: const TextStyle(fontSize: 12))),
                                  DataCell(Text(bb.licenseNumber, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary))),
                                  DataCell(Text(DateFormat('MMM yyyy').format(bb.joinedDate), style: const TextStyle(fontSize: 12))),
                                  DataCell(
                                    AppStatusBadge(
                                      label: bb.verificationStatus.toUpperCase(),
                                      color: _getStatusColor(bb.verificationStatus),
                                    ),
                                  ),
                                  DataCell(
                                    PopupMenuButton<String>(
                                      onSelected: (val) {
                                        if (val == 'verify') {
                                          context.read<FirestoreService>().updateBloodBankStatus(bb.id, 'verified');
                                        } else if (val == 'suspend') {
                                          context.read<FirestoreService>().updateBloodBankStatus(bb.id, 'suspended');
                                        } else if (val == 'details') {
                                          _showBloodBankDetails(context, bb);
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(value: 'details', child: Text('View Full Portfolio')),
                                        PopupMenuItem(value: 'verify', child: Text(bb.verificationStatus == 'verified' ? 'Revoke Trust' : 'Verify Node')),
                                        const PopupMenuItem(value: 'suspend', child: Text('Suspend Node')),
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'verified': return AppColors.success;
      case 'pending': return AppColors.warning;
      case 'rejected': return AppColors.error;
      case 'suspended': return AppColors.error;
      default: return AppColors.textLight;
    }
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.business_outlined, size: 64, color: AppColors.textLight),
          SizedBox(height: 16),
          Text('No blood banks found.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  void _showBloodBankDetails(BuildContext context, BloodBank bb) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Node Portfolio • ${bb.name}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailItem('License Number', bb.licenseNumber),
              _detailItem('Contact Phone', bb.contact),
              _detailItem('Full Address', bb.address),
              _detailItem('Registration Date', DateFormat('dd MMM yyyy').format(bb.joinedDate)),
              const Divider(height: 32),
              const Text('INVENTORY SNAPSHOT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textLight)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _miniKPI('AVAILABLE', '142', AppColors.success),
                  _miniKPI('RESERVED', '12', AppColors.info),
                  _miniKPI('EXPIRING', '04', AppColors.error),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _detailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _miniKPI(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textLight)),
      ],
    );
  }
}
