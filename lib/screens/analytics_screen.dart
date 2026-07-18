import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../widgets/app_drawer.dart';
import '../utils/app_theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProjectProvider>();
      if (provider.allProjects.isEmpty) provider.loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProjectProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      drawer: const AppDrawer(currentRoute: '/analytics'),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _ChartCard(
                  title: 'Projects by Status',
                  child: SizedBox(height: 220, child: _StatusPieChart(provider: provider)),
                ),
                const SizedBox(height: 20),
                _ChartCard(
                  title: 'Average Progress by Authority',
                  child: SizedBox(height: 260, child: _AuthorityBarChart(provider: provider)),
                ),
                const SizedBox(height: 20),
                _ChartCard(
                  title: 'Monthly Completion Trend',
                  child: SizedBox(height: 220, child: _MonthlyLineChart(provider: provider)),
                ),
              ],
            ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _ChartCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _StatusPieChart extends StatelessWidget {
  final ProjectProvider provider;

  const _StatusPieChart({required this.provider});

  @override
  Widget build(BuildContext context) {
    final total = provider.totalProjects;
    if (total == 0) return const Center(child: Text('No data'));

    final sections = [
      PieChartSectionData(
        value: provider.completedCount.toDouble(),
        color: StatusColors.completed,
        title: '${provider.completedCount}',
        radius: 70,
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        value: provider.inProgressCount.toDouble(),
        color: StatusColors.inProgress,
        title: '${provider.inProgressCount}',
        radius: 70,
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        value: provider.delayedCount.toDouble(),
        color: StatusColors.delayed,
        title: '${provider.delayedCount}',
        radius: 70,
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    ];

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: PieChart(PieChartData(sections: sections, centerSpaceRadius: 30, sectionsSpace: 2)),
        ),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _LegendDot(color: StatusColors.completed, label: 'Completed'),
              SizedBox(height: 8),
              _LegendDot(color: StatusColors.inProgress, label: 'In Progress'),
              SizedBox(height: 8),
              _LegendDot(color: StatusColors.delayed, label: 'Delayed'),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}

class _AuthorityBarChart extends StatelessWidget {
  final ProjectProvider provider;

  const _AuthorityBarChart({required this.provider});

  @override
  Widget build(BuildContext context) {
    final stats = provider.authorityStats;
    if (stats.isEmpty) return const Center(child: Text('No data'));

    return BarChart(
      BarChartData(
        maxY: 100,
        barGroups: stats.asMap().entries.map((entry) {
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.avgProgress,
                color: Theme.of(context).colorScheme.primary,
                width: 18,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          );
        }).toList(),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= stats.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Transform.rotate(
                    angle: -0.5,
                    child: Text(stats[index].name, style: const TextStyle(fontSize: 10)),
                  ),
                );
              },
            ),
          ),
        ),
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}

class _MonthlyLineChart extends StatelessWidget {
  final ProjectProvider provider;

  const _MonthlyLineChart({required this.provider});

  @override
  Widget build(BuildContext context) {
    final data = provider.monthlyProgress;
    if (data.isEmpty) return const Center(child: Text('No data'));

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 100,
        lineBarsData: [
          LineChartBarData(
            spots: data
                .asMap()
                .entries
                .map((e) => FlSpot(e.key.toDouble(), e.value.avgCompletion))
                .toList(),
            isCurved: true,
            color: Theme.of(context).colorScheme.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
            ),
          ),
        ],
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= data.length) return const SizedBox.shrink();
                return Text(data[index].month, style: const TextStyle(fontSize: 11));
              },
            ),
          ),
        ),
        gridData: const FlGridData(show: true),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}
