import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../utils/formatters.dart';
import '../widgets/progress_bar.dart';
import '../widgets/status_badge.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final String projectId;

  const ProjectDetailsScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProjectProvider>();
    final project = provider.projectById(projectId);

    if (project == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Project Details')),
        body: const Center(child: Text('Project not found.')),
      );
    }

    final color = Formatters.statusColor(project.status);

    return Scaffold(
      appBar: AppBar(title: Text(project.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(project.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ),
                      StatusBadge(status: project.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LabeledProgressBar(
                    label: 'Overall Completion',
                    value: project.completionPercent / 100,
                    color: color,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 24,
                    runSpacing: 12,
                    children: [
                      _DetailItem(label: 'District', value: project.district),
                      _DetailItem(label: 'Authority', value: project.authority),
                      _DetailItem(label: 'Contractor', value: project.contractor),
                      _DetailItem(label: 'Budget', value: Formatters.currencyLakhs(project.budgetLakhs)),
                      _DetailItem(label: 'Length', value: '${project.lengthKm} km'),
                      _DetailItem(label: 'Start Date', value: Formatters.date(project.startDate)),
                      _DetailItem(label: 'End Date', value: Formatters.date(project.endDate)),
                      if (project.delayDays > 0)
                        _DetailItem(label: 'Delay', value: '${project.delayDays} days', valueColor: color),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Construction Stages', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: project.stages.map((stage) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: LabeledProgressBar(
                      label: stage.name,
                      value: stage.progress,
                      color: color,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Timeline', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: project.timeline.asMap().entries.map((entry) {
                  final isLast = entry.key == project.timeline.length - 1;
                  final event = entry.value;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Icon(Icons.circle, size: 12, color: color),
                            if (!isLast)
                              Container(width: 2, height: 40, color: color.withOpacity(0.3)),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(event.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                              Text(Formatters.date(event.date),
                                  style: Theme.of(context).textTheme.bodySmall),
                              const SizedBox(height: 2),
                              Text(event.description, style: Theme.of(context).textTheme.bodyMedium),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Materials Used', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: project.materials.map((m) {
                return ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(m.name),
                  trailing: Text('${m.quantity.toStringAsFixed(0)} ${m.unit}'),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailItem({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(fontWeight: FontWeight.w600, color: valueColor)),
        ],
      ),
    );
  }
}
