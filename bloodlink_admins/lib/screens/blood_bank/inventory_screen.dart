import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_colors.dart';
import '../../models/blood_inventory.dart';
import '../../services/firestore_service.dart';
import '../../main.dart';
import '../../widgets/app_widgets.dart';
import 'package:intl/intl.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _searchQuery = '';
  BloodGroup? _selectedGroupFilter;

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AppState>().currentUser;
    if (currentUser == null) return const Center(child: Text('User not logged in'));

    return StreamBuilder<List<BloodInventory>>(
      stream: context.read<FirestoreService>().getInventory(currentUser.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final inventoryList = (snapshot.data ?? []).where((item) {
          final matchesSearch = item.group.label.toLowerCase().contains(_searchQuery.toLowerCase());
          final matchesGroup = _selectedGroupFilter == null || item.group == _selectedGroupFilter;
          return matchesSearch && matchesGroup;
        }).toList();

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeader(
                title: 'Blood Inventory Management',
                subtitle: 'Monitor real-time stock levels, manage reservations, and track expiry',
                actions: [
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Export Inventory'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showAddStockDialog(context, currentUser.uid),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add New Stock'),
                  ),
                ],
              ),
              // Search & Filters Toolbar
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search blood group (e.g. O+, A-)...',
                          prefixIcon: Icon(Icons.search, size: 20),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                        onChanged: (val) => setState(() => _searchQuery = val),
                      ),
                    ),
                    const VerticalDivider(width: 32),
                    DropdownButton<BloodGroup?>(
                      value: _selectedGroupFilter,
                      hint: const Text('Filter Blood Group'),
                      underline: const SizedBox(),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('All Groups')),
                        ...BloodGroup.values.map((g) => DropdownMenuItem(value: g, child: Text(g.label))),
                      ],
                      onChanged: (val) => setState(() => _selectedGroupFilter = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: AppCard(
                  title: 'Inventory Ledger',
                  padding: EdgeInsets.zero,
                  child: inventoryList.isEmpty
                      ? _buildEmptyState()
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: DataTable(
                              horizontalMargin: 20,
                              columnSpacing: 40,
                              headingRowHeight: 56,
                              dataRowMaxHeight: 64,
                              columns: const [
                                DataColumn(label: Text('BLOOD GROUP')),
                                DataColumn(label: Text('AVAILABLE')),
                                DataColumn(label: Text('RESERVED')),
                                DataColumn(label: Text('DISPATCHED')),
                                DataColumn(label: Text('STATUS')),
                                DataColumn(label: Text('LAST UPDATED')),
                                DataColumn(label: Text('ACTIONS')),
                              ],
                              rows: inventoryList.map((item) {
                                final status = _getStockStatus(item);
                                return DataRow(cells: [
                                  DataCell(
                                    Row(
                                      children: [
                                        AppStatusBadge(label: item.group.label, color: AppColors.primaryRed),
                                        const SizedBox(width: 8),
                                        Text(item.component.label, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                                      ],
                                    ),
                                  ),
                                  DataCell(Text(item.availableUnits.toString(), style: const TextStyle(fontWeight: FontWeight.bold))),
                                  DataCell(Text(item.reservedUnits.toString())),
                                  DataCell(Text(item.dispatchedUnits.toString())),
                                  DataCell(AppStatusBadge(label: status.label, color: status.color)),
                                  DataCell(Text(DateFormat('MMM dd, HH:mm').format(item.lastUpdated), style: const TextStyle(fontSize: 12))),
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.info),
                                          onPressed: () => _showEditStockDialog(context, item),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.history, size: 18, color: AppColors.textLight),
                                          onPressed: () {},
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.textLight),
          const SizedBox(height: 16),
          const Text('No inventory records found.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          const Text('Try adjusting your filters or add new stock.', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => setState(() {
              _searchQuery = '';
              _selectedGroupFilter = null;
            }),
            child: const Text('Clear All Filters'),
          ),
        ],
      ),
    );
  }

  ({String label, Color color}) _getStockStatus(BloodInventory item) {
    if (item.availableUnits == 0) return (label: 'OUT OF STOCK', color: AppColors.error);
    if (item.availableUnits < 5) return (label: 'LOW STOCK', color: AppColors.warning);
    if (item.expiringUnits > 0) return (label: 'NEAR EXPIRY', color: AppColors.emergency);
    return (label: 'AVAILABLE', color: AppColors.success);
  }

  void _showAddStockDialog(BuildContext context, String bloodBankId) {
    final formKey = GlobalKey<FormState>();
    BloodGroup selectedGroup = BloodGroup.oPositive;
    BloodComponent selectedComponent = BloodComponent.wholeBlood;
    final qtyController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Blood Stock', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        content: Form(
          key: formKey,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<BloodGroup>(
                    initialValue: selectedGroup,
                    decoration: const InputDecoration(labelText: 'Blood Group *'),
                    items: BloodGroup.values.map((group) {
                      return DropdownMenuItem(value: group, child: Text(group.label));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) selectedGroup = val;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<BloodComponent>(
                    initialValue: selectedComponent,
                    decoration: const InputDecoration(labelText: 'Component *'),
                    items: BloodComponent.values.map((comp) {
                      return DropdownMenuItem(value: comp, child: Text(comp.label));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) selectedComponent = val;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: qtyController,
                    decoration: const InputDecoration(labelText: 'Quantity (Units) *', suffixText: 'Units'),
                    keyboardType: TextInputType.number,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Quantity is required';
                      final n = int.tryParse(val);
                      if (n == null || n <= 0) return 'Enter valid quantity > 0';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final qty = int.parse(qtyController.text);
                await context.read<FirestoreService>().addInventory(
                  BloodInventory(
                    id: '', // Firestore will generate
                    bloodBankId: bloodBankId,
                    group: selectedGroup,
                    component: selectedComponent,
                    availableUnits: qty,
                    reservedUnits: 0,
                    dispatchedUnits: 0,
                    expiringUnits: 0,
                    collectionDate: DateTime.now(),
                    expiryDate: DateTime.now().add(const Duration(days: 35)),
                    lastUpdated: DateTime.now(),
                  ),
                );
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Successfully added $qty units of ${selectedGroup.label}'), backgroundColor: AppColors.success),
                  );
                }
              }
            },
            child: const Text('Confirm Add'),
          ),
        ],
      ),
    );
  }

  void _showEditStockDialog(BuildContext context, BloodInventory item) {
    final formKey = GlobalKey<FormState>();
    final availController = TextEditingController(text: item.availableUnits.toString());
    final reservedController = TextEditingController(text: item.reservedUnits.toString());
    final expiringController = TextEditingController(text: item.expiringUnits.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Inventory • ${item.group.label}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        content: Form(
          key: formKey,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: availController,
                    decoration: const InputDecoration(labelText: 'Available Units *'),
                    keyboardType: TextInputType.number,
                    validator: (val) => int.tryParse(val ?? '') == null ? 'Enter valid number' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: reservedController,
                    decoration: const InputDecoration(labelText: 'Reserved Units *'),
                    keyboardType: TextInputType.number,
                    validator: (val) => int.tryParse(val ?? '') == null ? 'Enter valid number' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: expiringController,
                    decoration: const InputDecoration(labelText: 'Expiring Units *'),
                    keyboardType: TextInputType.number,
                    validator: (val) => int.tryParse(val ?? '') == null ? 'Enter valid number' : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await context.read<FirestoreService>().updateInventory(
                  item.id,
                  {
                    'availableUnits': int.parse(availController.text),
                    'reservedUnits': int.parse(reservedController.text),
                    'expiringUnits': int.parse(expiringController.text),
                    'lastUpdated': FieldValue.serverTimestamp(),
                  },
                );
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Inventory updated successfully'), backgroundColor: AppColors.success),
                  );
                }
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }
}
