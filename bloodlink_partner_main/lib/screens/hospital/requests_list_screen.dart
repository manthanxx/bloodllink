import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class RequestsListScreen extends StatefulWidget {
  final String? initialPriority;
  const RequestsListScreen({super.key, this.initialPriority});

  @override
  State<RequestsListScreen> createState() => _RequestsListScreenState();
}

class _RequestsListScreenState extends State<RequestsListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    int initialIndex = 0;
    if (widget.initialPriority == 'emergency') {
      initialIndex = 2;
    }
    _tabController = TabController(length: 3, vsync: this, initialIndex: initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blood Requests'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Completed'),
            Tab(text: 'Emergency'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRequestList('active'),
          _buildRequestList('completed'),
          _buildRequestList('emergency'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/hospital/create-request'),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildRequestList(String filter) {
    // Mock list
    return ListView.builder(
      padding: AppSpacing.allM,
      itemCount: 5,
      itemBuilder: (context, index) {
        return _RequestItem(
          id: "BL10${24+index}",
          bloodType: index % 2 == 0 ? "O+" : "B-",
          units: "${(index % 3) + 1}",
          status: filter == 'completed' ? "DELIVERED" : (index % 2 == 0 ? "IN TRANSIT" : "SEARCHING"),
          priority: filter == 'emergency' ? "Emergency" : (index % 3 == 0 ? "Urgent" : "Normal"),
          time: filter == 'completed' ? "2 hours ago" : "Just now",
          onTap: () => context.push('/hospital/request-details/BL10${24+index}'),
        );
      },
    );
  }
}

class _RequestItem extends StatelessWidget {
  final String id;
  final String bloodType;
  final String units;
  final String status;
  final String priority;
  final String time;
  final VoidCallback onTap;

  const _RequestItem({
    required this.id,
    required this.bloodType,
    required this.units,
    required this.status,
    required this.priority,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      padding: AppSpacing.allM,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: priority == "Emergency" ? Colors.red : AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                bloodType,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            AppSpacing.widthM,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Request #$id", style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: priority == "Emergency" ? Colors.red.withValues(alpha: 0.1) : (priority == "Urgent" ? Colors.orange.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          priority.toUpperCase(),
                          style: TextStyle(
                            color: priority == "Emergency" ? Colors.red : (priority == "Urgent" ? Colors.orange : Colors.green),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text("$units Units • $time", style: AppTextStyles.caption),
                  const SizedBox(height: 4),
                  Text(
                    status,
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.bold,
                      color: status == "DELIVERED" ? Colors.green : (status == "IN TRANSIT" ? Colors.blue : Colors.orange),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
