import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/app_drawer.dart';
import '../widgets/summary_card.dart';
import '../widgets/progress_bar.dart';
import '../widgets/skeleton_loader.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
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
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: Icon(themeProvider.isDark ? Icons.light_mode : Icons.dark_mode_outlined),
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: provider.unreadCount > 0,
              label: Text('${provider.unreadCount}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      drawer: const AppDrawer(currentRoute: '/'),
      body: RefreshIndicator(
        onRefresh: provider.refresh,
        child: provider.isLoading
            ? _buildSkeleton()
            : provider.errorMessage != null
                ? _buildError(provider)
                : _buildContent(context, provider),
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        SkeletonProjectCard(),
        SkeletonProjectCard(),
        SkeletonProjectCard(),
      ],
    );
  }

  Widget _buildError(ProjectProvider provider) {
    return ListView(
      children: [
        const SizedBox(height: 80),
        const Icon(Icons.error_outline, size: 48, color: Colors.grey),
        const SizedBox(height: 12),
        Center(child: Text(provider.errorMessage!)),
        const SizedBox(height: 12),
        Center(
          child: ElevatedButton(
            onPressed: provider.loadData,
            child: const Text('Retry'),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, ProjectProvider provider) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 900 ? 4 : (width > 600 ? 2 : 2);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.4,
          children: [
            SummaryCard(
              label: 'Total Projects',
              value: '${provider.totalProjects}',
              icon: Icons.folder_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            SummaryCard(
              label: 'Completed',
              value: '${provider.completedCount}',
              icon: Icons.check_circle_outline,
              color: StatusColors.completed,
            ),
            SummaryCard(
              label: 'Under Progress',
              value: '${provider.inProgressCount}',
              icon: Icons.timelapse_outlined,
              color: StatusColors.inProgress,
            ),
            SummaryCard(
              label: 'Delayed',
              value: '${provider.delayedCount}',
              icon: Icons.warning_amber_outlined,
              color: StatusColors.delayed,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Overall Project Progress',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                LabeledProgressBar(
                  label: 'All Projects',
                  value: provider.overallProgress / 100,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Authority-wise Progress', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: provider.authorityStats.map((stat) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: LabeledProgressBar(
                    label: '${stat.name} (${stat.projectsCount} projects)',
                    value: stat.avgProgress / 100,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Recent Activities', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: provider.notifications.take(5).map((n) {
              return ListTile(
                leading: Icon(
                  n.isRead ? Icons.notifications_none : Icons.notifications_active,
                  color: n.isRead ? Colors.grey : Theme.of(context).colorScheme.primary,
                ),
                title: Text(n.title),
                subtitle: Text(n.message),
                trailing: Text(Formatters.date(n.date),
                    style: Theme.of(context).textTheme.bodySmall),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
