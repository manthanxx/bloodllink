import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../main.dart';
import '../../models/blood_bank.dart';
import '../../models/blood_request.dart';
import '../../models/blood_inventory.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_widgets.dart';
import 'inventory_screen.dart';
import 'requests_screen.dart';

class BloodBankDashboard extends StatefulWidget {
  const BloodBankDashboard({super.key});

  @override
  State<BloodBankDashboard> createState() => _BloodBankDashboardState();
}

class _BloodBankDashboardState extends State<BloodBankDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [];

  @override
  void initState() {
    super.initState();
    _pages.addAll([
      BloodBankHome(onNavigate: (index) => setState(() => _selectedIndex = index)),
      const InventoryScreen(),
      const RequestsScreen(),
      const Center(child: Text('Notification Center')),
      const Center(child: Text('Profile Settings')),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AppState>().currentUser;
    if (currentUser == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return FutureBuilder<BloodBank?>(
      future: context.read<FirestoreService>().getBloodBankByUid(currentUser.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final bloodBank = snapshot.data;

        if (bloodBank == null || bloodBank.verificationStatus != 'verified') {
          return _buildVerificationScreen(bloodBank);
        }

        final isDesktop = MediaQuery.of(context).size.width > 900;

        return Scaffold(
          body: Row(
            children: [
              if (isDesktop) _buildSidebar(),
              Expanded(
                child: Column(
                  children: [
                    _buildTopBar(isDesktop, bloodBank),
                    Expanded(child: _pages[_selectedIndex]),
                  ],
                ),
              ),
            ],
          ),
          drawer: !isDesktop ? _buildSidebar() : null,
        );
      }
    );
  }

  Widget _buildVerificationScreen(BloodBank? bloodBank) {
    String title = 'Verification Pending';
    String message = 'Your Blood Bank account is awaiting admin verification. Please wait for approval.';
    IconData icon = Icons.pending_actions;
    Color color = AppColors.warning;

    if (bloodBank?.verificationStatus == 'rejected') {
      title = 'Verification Rejected';
      message = 'Your Blood Bank registration was rejected. Please contact support.';
      icon = Icons.cancel_outlined;
      color = AppColors.error;
    } else if (bloodBank?.verificationStatus == 'suspended') {
      title = 'Account Suspended';
      message = 'Your Blood Bank account is currently suspended. Please contact the administrator.';
      icon = Icons.block;
      color = AppColors.error;
    }

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 80, color: color),
              const SizedBox(height: 24),
              Text(title, style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () => context.read<AppState>().logout(),
                child: const Text('LOGOUT'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(bool isDesktop, BloodBank bloodBank) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (!isDesktop)
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          Text(bloodBank.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          AppStatusBadge(label: bloodBank.verificationStatus.toUpperCase(), color: AppColors.success),
          const SizedBox(width: 16),
          const CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.lightRed,
            child: Icon(Icons.business, size: 20, color: AppColors.primaryRed),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 260,
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                const Icon(Icons.bloodtype, color: AppColors.primaryRed, size: 32),
                const SizedBox(width: 12),
                Text(
                  'BLOOD BANK',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryRed,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildNavItem(0, Icons.dashboard_outlined, Icons.dashboard, 'Dashboard'),
                _buildSectionLabel('MANAGEMENT'),
                _buildNavItem(1, Icons.inventory_2_outlined, Icons.inventory_2, 'Blood Inventory'),
                _buildNavItem(2, Icons.pending_actions_outlined, Icons.pending_actions, 'Blood Requests'),
                _buildSectionLabel('SYSTEM'),
                _buildNavItem(3, Icons.notifications_none, Icons.notifications, 'Notifications'),
                _buildNavItem(4, Icons.person_outline, Icons.person, 'Profile'),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text('Logout', style: TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.bold)),
            onTap: () => context.read<AppState>().logout(),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textLight, letterSpacing: 1),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData selectedIcon, String title) {
    final isSelected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: Icon(isSelected ? selectedIcon : icon, color: isSelected ? AppColors.primaryRed : AppColors.textSecondary, size: 20),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? AppColors.primaryRed : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 13,
          ),
        ),
        selected: isSelected,
        selectedTileColor: AppColors.primaryRed.withValues(alpha: 0.08),
        onTap: () {
          setState(() {
            _selectedIndex = index;
            if (MediaQuery.of(context).size.width <= 900) {
              Navigator.pop(context);
            }
          });
        },
      ),
    );
  }
}

class BloodBankHome extends StatelessWidget {
  final Function(int)? onNavigate;
  const BloodBankHome({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AppState>().currentUser;
    if (currentUser == null) return const Center(child: CircularProgressIndicator());

    return StreamBuilder<List<BloodInventory>>(
      stream: context.read<FirestoreService>().getInventory(currentUser.uid),
      builder: (context, invSnapshot) {
        return StreamBuilder<List<BloodRequest>>(
          stream: context.read<FirestoreService>().getRequests(bloodBankId: currentUser.uid),
          builder: (context, reqSnapshot) {
            if (invSnapshot.connectionState == ConnectionState.waiting || reqSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final inventory = invSnapshot.data ?? [];
            final requests = reqSnapshot.data ?? [];

            int availableUnits = inventory.fold(0, (sum, item) => sum + item.availableUnits);
            int reservedUnits = inventory.fold(0, (sum, item) => sum + item.reservedUnits);
            int pendingRequests = requests.where((r) => r.status == RequestStatus.pending).length;
            int nearExpiry = inventory.fold(0, (sum, item) => sum + item.expiringUnits);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppHeader(
                    title: 'Operations Overview',
                    subtitle: 'Real-time monitoring of local inventory and hospital fulfillment',
                  ),
                  // KPI SECTION
                  LayoutBuilder(builder: (context, constraints) {
                    int crossAxisCount = constraints.maxWidth > 1200 ? 4 : (constraints.maxWidth > 700 ? 2 : 1);
                    return GridView.count(
                      crossAxisCount: crossAxisCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: constraints.maxWidth > 1200 ? 2.8 : 3.5,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      children: [
                        _buildClickableKPI(
                          title: 'Available Units', 
                          value: '$availableUnits Units', 
                          icon: Icons.water_drop, 
                          color: AppColors.primaryRed,
                          trend: 'Active',
                          isPositiveTrend: true,
                          onTap: () => onNavigate?.call(1),
                        ),
                        _buildClickableKPI(
                          title: 'Reserved for Requests', 
                          value: '$reservedUnits Units', 
                          icon: Icons.bookmark_added, 
                          color: AppColors.info,
                          onTap: () => onNavigate?.call(2),
                        ),
                        _buildClickableKPI(
                          title: 'Pending Fulfillment', 
                          value: '$pendingRequests', 
                          icon: Icons.pending, 
                          color: AppColors.warning,
                          trend: pendingRequests > 0 ? 'Action' : 'Clear',
                          isPositiveTrend: pendingRequests == 0,
                          onTap: () => onNavigate?.call(2),
                        ),
                        _buildClickableKPI(
                          title: 'Near Expiry (7D)', 
                          value: '$nearExpiry Units', 
                          icon: Icons.timer, 
                          color: AppColors.error,
                          trend: nearExpiry > 0 ? 'Urgent' : 'Safe',
                          isPositiveTrend: nearExpiry == 0,
                          onTap: () => onNavigate?.call(1),
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 24),
                  // LOWER SECTION
                  LayoutBuilder(builder: (context, constraints) {
                    if (constraints.maxWidth > 1000) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildPriorityRequests(requests, onNavigate),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _buildOperationalAlerts(inventory),
                          ),
                        ],
                      );
                    } else {
                      return Column(
                        children: [
                          _buildPriorityRequests(requests, onNavigate),
                          const SizedBox(height: 24),
                          _buildOperationalAlerts(inventory),
                        ],
                      );
                    }
                  }),
                ],
              ),
            );
          }
        );
      }
    );
  }

  Widget _buildClickableKPI({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? trend,
    bool? isPositiveTrend,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AppKPI(
        title: title,
        value: value,
        icon: icon,
        color: color,
        trend: trend,
        isPositiveTrend: isPositiveTrend,
      ),
    );
  }

  Widget _buildPriorityRequests(List<BloodRequest> requests, Function(int)? onNavigate) {
    final priorityRequests = requests.where((r) => r.status != RequestStatus.delivered).take(5).toList();

    return AppCard(
      title: 'Active Requests Fulfillment',
      trailing: TextButton(onPressed: () => onNavigate?.call(2), child: const Text('View Queue')),
      padding: EdgeInsets.zero,
      child: priorityRequests.isEmpty 
          ? const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No active requests')))
          : Column(
              children: priorityRequests.map((req) => Column(
                children: [
                  _requestItem(req),
                  if (req != priorityRequests.last) const Divider(),
                ],
              )).toList(),
            ),
    );
  }

  Widget _requestItem(BloodRequest req) {
    return ListTile(
      leading: AppStatusBadge(label: req.bloodGroup.label, color: AppColors.primaryRed),
      title: Row(
        children: [
          Text(req.id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(width: 8),
          if (req.isEmergency) const AppStatusBadge(label: 'CRITICAL', color: AppColors.error),
        ],
      ),
      subtitle: Text('${req.hospitalName} • ${req.units} Units', style: const TextStyle(fontSize: 12)),
      trailing: AppStatusBadge(label: req.status.label, color: AppColors.info),
    );
  }

  Widget _buildOperationalAlerts(List<BloodInventory> inventory) {
    final lowStock = inventory.where((i) => i.availableUnits < 5).toList();
    final expiring = inventory.where((i) => i.expiringUnits > 0).toList();

    return AppCard(
      title: 'Operational Alerts',
      child: Column(
        children: [
          if (lowStock.isEmpty && expiring.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('All systems normal', style: TextStyle(color: AppColors.success)))),
          ...lowStock.map((i) => _alertItem('Low Stock: ${i.group.label}', 'Only ${i.availableUnits} units remaining in inventory.', AppColors.error)),
          ...expiring.map((i) => _alertItem('Expiring Soon: ${i.group.label}', '${i.expiringUnits} units expiring in less than 7 days.', AppColors.warning)),
          const SizedBox(height: 12),
          _alertItem('System Sync', 'Inventory sync completed at 10:00 AM.', AppColors.info),
        ],
      ),
    );
  }

  Widget _alertItem(String title, String message, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: color, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
                const SizedBox(height: 4),
                Text(message, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
