import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../main.dart';
import '../../widgets/app_widgets.dart';
import '../../services/firestore_service.dart';
import 'blood_banks_screen.dart';
import 'hospitals_screen.dart';
import 'reports_screen.dart';
import 'admin_requests_screen.dart';
import 'admin_delivery_screen.dart';
import 'partners_screen.dart';
import 'emergency_requests_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [];

  @override
  void initState() {
    super.initState();
    _pages.addAll([
      AdminHome(onNavigate: (index) => setState(() => _selectedIndex = index)),
      const AdminRequestsScreen(),
      const EmergencyRequestsScreen(),
      const BloodBanksScreen(),
      const HospitalsScreen(),
      const PartnersScreen(),
      const AdminDeliveryScreen(),
      const ReportsScreen(),
      const Center(child: Text('Settings')),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    
    return Scaffold(
      body: Row(
        children: [
          if (isDesktop) _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(isDesktop),
                Expanded(child: _pages[_selectedIndex]),
              ],
            ),
          ),
        ],
      ),
      drawer: !isDesktop ? _buildSidebar() : null,
    );
  }

  Widget _buildTopBar(bool isDesktop) {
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
          const Spacer(),
          IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
          const SizedBox(width: 16),
          const CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.lightRed,
            child: Icon(Icons.person, size: 20, color: AppColors.primaryRed),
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
                  'BLOOD LINK',
                  style: GoogleFonts.inter(
                    fontSize: 20,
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
                _buildSectionLabel('OPERATIONS'),
                _buildNavItem(1, Icons.list_alt, Icons.list_alt, 'Blood Requests'),
                _buildNavItem(2, Icons.emergency_outlined, Icons.emergency, 'Emergency Requests'),
                _buildNavItem(6, Icons.local_shipping_outlined, Icons.local_shipping, 'Delivery Monitor'),
                _buildSectionLabel('MANAGEMENT'),
                _buildNavItem(3, Icons.business_outlined, Icons.business, 'Blood Banks'),
                _buildNavItem(4, Icons.local_hospital_outlined, Icons.local_hospital, 'Hospitals'),
                _buildNavItem(5, Icons.delivery_dining_outlined, Icons.delivery_dining, 'Partners'),
                _buildSectionLabel('SYSTEM'),
                _buildNavItem(7, Icons.analytics_outlined, Icons.analytics, 'Reports'),
                _buildNavItem(8, Icons.settings_outlined, Icons.settings, 'Settings'),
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

class AdminHome extends StatelessWidget {
  final Function(int)? onNavigate;
  const AdminHome({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: context.read<FirestoreService>().getAdminStats(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final stats = snapshot.data ?? {};

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppHeader(
                title: 'Control Center',
                subtitle: 'Real-time monitoring and management of the Blood Link ecosystem',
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
                      title: 'Verified Blood Banks', 
                      value: '${stats['verifiedBloodBanks'] ?? 0}', 
                      icon: Icons.business, 
                      color: AppColors.info,
                      trend: '+4',
                      isPositiveTrend: true,
                      onTap: () => onNavigate?.call(3),
                    ),
                    _buildClickableKPI(
                      title: 'Active Blood Requests', 
                      value: '${stats['activeRequests'] ?? 0}', 
                      icon: Icons.pending_actions, 
                      color: AppColors.warning,
                      trend: '-2',
                      isPositiveTrend: true,
                      onTap: () => onNavigate?.call(1),
                    ),
                    _buildClickableKPI(
                      title: 'Emergency Cases', 
                      value: '${stats['emergencyRequests'] ?? 0}', 
                      icon: Icons.emergency, 
                      color: AppColors.error,
                      trend: '+1',
                      isPositiveTrend: false,
                      onTap: () => onNavigate?.call(2),
                    ),
                    _buildClickableKPI(
                      title: 'Total Hospitals', 
                      value: '${stats['totalHospitals'] ?? 0}', 
                      icon: Icons.local_hospital, 
                      color: AppColors.success,
                      trend: '+2',
                      isPositiveTrend: true,
                      onTap: () => onNavigate?.call(4),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 24),
              // MAIN ANALYTICS
              LayoutBuilder(builder: (context, constraints) {
                if (constraints.maxWidth > 1000) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: _buildRequestActivity(),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: _buildStockStatus(),
                      ),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      _buildRequestActivity(),
                      const SizedBox(height: 24),
                      _buildStockStatus(),
                    ],
                  );
                }
              }),
              const SizedBox(height: 24),
              // LOWER SECTION
              AppCard(
                title: 'Critical Emergency Monitor',
                trailing: TextButton(onPressed: () => onNavigate?.call(2), child: const Text('Global Monitor')),
                padding: EdgeInsets.zero,
                child: StreamBuilder<List<dynamic>>( // In real app, this would be a stream of emergency requests
                  stream: Stream.value([]), 
                  builder: (context, snapshot) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 308),
                        child: DataTable(
                          headingRowHeight: 48,
                          dataRowMaxHeight: 56,
                          horizontalMargin: 20,
                          columns: const [
                            DataColumn(label: Text('REQ ID')),
                            DataColumn(label: Text('GROUP')),
                            DataColumn(label: Text('HOSPITAL')),
                            DataColumn(label: Text('UNITS')),
                            DataColumn(label: Text('PRIORITY')),
                            DataColumn(label: Text('ECOSYSTEM STATUS')),
                          ],
                          rows: [
                            _buildEmergencyRow('BL-10245', 'O+', 'City General', '4', 'HIGH', 'SEARCHING'),
                            _buildEmergencyRow('BL-10248', 'AB-', 'St. Marys', '2', 'CRITICAL', 'RESERVED'),
                            _buildEmergencyRow('BL-10252', 'B+', 'Apollo Spec.', '3', 'HIGH', 'REQUESTED'),
                            _buildEmergencyRow('BL-10260', 'O-', 'Sunrise Hospital', '5', 'CRITICAL', 'IN TRANSIT'),
                          ],
                        ),
                      ),
                    );
                  }
                ),
              ),
            ],
          ),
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

  Widget _buildRequestActivity() {
    return AppCard(
      title: 'Blood Request Activity (7 Days)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 250,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(color: AppColors.border, strokeWidth: 1),
                ),
                titlesData: const FlTitlesData(
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [FlSpot(0, 3), FlSpot(2, 4), FlSpot(4, 3.5), FlSpot(6, 5), FlSpot(8, 4), FlSpot(10, 6)],
                    isCurved: true,
                    color: AppColors.primaryRed,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: true, color: AppColors.primaryRed.withValues(alpha: 0.1)),
                  ),
                  LineChartBarData(
                    spots: const [FlSpot(0, 1), FlSpot(2, 2), FlSpot(4, 1.5), FlSpot(6, 2.5), FlSpot(8, 2), FlSpot(10, 3)],
                    isCurved: true,
                    color: AppColors.secondaryBlue,
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _chartLegend(AppColors.primaryRed, 'Total Requests'),
              const SizedBox(width: 16),
              _chartLegend(AppColors.secondaryBlue, 'Fulfilled'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chartLegend(Color color, String label) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildStockStatus() {
    return AppCard(
      title: 'Network Blood Availability',
      child: Column(
        children: [
          _buildStockRow('O+', 95, AppColors.success),
          _buildStockRow('A+', 65, AppColors.warning),
          _buildStockRow('B+', 45, AppColors.warning),
          _buildStockRow('AB-', 12, AppColors.error),
          _buildStockRow('O-', 35, AppColors.error),
          _buildStockRow('AB+', 78, AppColors.success),
        ],
      ),
    );
  }

  Widget _buildStockRow(String label, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Text('${value.toInt()}%', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: value / 100,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  DataRow _buildEmergencyRow(String id, String bg, String hospital, String units, String priority, String status) {
    return DataRow(cells: [
      DataCell(Text(id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
      DataCell(AppStatusBadge(label: bg, color: AppColors.primaryRed)),
      DataCell(Text(hospital, style: const TextStyle(fontSize: 12))),
      DataCell(Text(units, style: const TextStyle(fontSize: 12))),
      DataCell(AppStatusBadge(label: priority, color: priority == 'CRITICAL' ? AppColors.error : AppColors.warning)),
      DataCell(AppStatusBadge(label: status, color: AppColors.info)),
    ]);
  }
}
