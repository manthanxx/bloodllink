import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/app_widgets.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppHeader(
              title: 'Analytics & Insights',
              subtitle: 'Comprehensive overview of network performance and blood demand trends',
            ),
            LayoutBuilder(builder: (context, constraints) {
              if (constraints.maxWidth > 1000) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildDemandTrends(),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: _buildGroupDistribution(),
                    ),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _buildDemandTrends(),
                    const SizedBox(height: 24),
                    _buildGroupDistribution(),
                  ],
                );
              }
            }),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _buildFulfillmentStats()),
                const SizedBox(width: 24),
                Expanded(child: _buildWastageStats()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDemandTrends() {
    return AppCard(
      title: 'Blood Demand Over Time',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 300,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true, drawVerticalLine: false),
                titlesData: const FlTitlesData(
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [FlSpot(0, 4), FlSpot(2, 6), FlSpot(4, 5), FlSpot(6, 9), FlSpot(8, 7), FlSpot(10, 11)],
                    isCurved: true,
                    color: AppColors.primaryRed,
                    barWidth: 4,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(show: true, color: AppColors.primaryRed.withValues(alpha: 0.1)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupDistribution() {
    return AppCard(
      title: 'Demand by Blood Group',
      child: SizedBox(
        height: 300,
        child: PieChart(
          PieChartData(
            sectionsSpace: 4,
            centerSpaceRadius: 60,
            sections: [
              PieChartSectionData(color: AppColors.primaryRed, value: 35, title: 'O+', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              PieChartSectionData(color: AppColors.secondaryBlue, value: 25, title: 'A+', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              PieChartSectionData(color: AppColors.warning, value: 20, title: 'B+', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              PieChartSectionData(color: AppColors.info, value: 10, title: 'AB+', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              PieChartSectionData(color: AppColors.textLight, value: 10, title: 'Others', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFulfillmentStats() {
    return AppCard(
      title: 'Fulfillment Efficiency',
      child: Column(
        children: [
          _statRow('Average Response Time', '12 mins', AppColors.success),
          const Divider(height: 24),
          _statRow('Emergency Fulfillment', '98.5%', AppColors.error),
          const Divider(height: 24),
          _statRow('Network Utilization', '84%', AppColors.info),
        ],
      ),
    );
  }

  Widget _buildWastageStats() {
    return AppCard(
      title: 'Inventory Health',
      child: Column(
        children: [
          _statRow('Wastage Rate', '1.2%', AppColors.warning),
          const Divider(height: 24),
          _statRow('Avg. Stock Shelf Life', '14 days', AppColors.success),
          const Divider(height: 24),
          _statRow('Stockouts Prevented', '42', AppColors.secondaryBlue),
        ],
      ),
    );
  }

  Widget _statRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
