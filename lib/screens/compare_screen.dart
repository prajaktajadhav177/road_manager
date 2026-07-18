import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/project.dart';
import '../providers/project_provider.dart';
import '../widgets/app_drawer.dart';
import '../widgets/progress_bar.dart';
import '../utils/formatters.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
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
    final projects = provider.allProjects;

    final projectA = provider.compareIdA != null ? provider.projectById(provider.compareIdA!) : null;
    final projectB = provider.compareIdB != null ? provider.projectById(provider.compareIdB!) : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Compare Projects')),
      drawer: const AppDrawer(currentRoute: '/compare'),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _ProjectPicker(
                        label: 'Project A',
                        projects: projects,
                        value: provider.compareIdA,
                        onChanged: provider.setCompareA,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ProjectPicker(
                        label: 'Project B',
                        projects: projects,
                        value: provider.compareIdB,
                        onChanged: provider.setCompareB,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (projectA == null || projectB == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(
                      child: Text('Select two projects above to compare them.'),
                    ),
                  )
                else
                  _ComparisonView(projectA: projectA, projectB: projectB),
              ],
            ),
    );
  }
}

class _ProjectPicker extends StatelessWidget {
  final String label;
  final List<Project> projects;
  final String? value;
  final ValueChanged<String?> onChanged;

  const _ProjectPicker({
    required this.label,
    required this.projects,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        isDense: true,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          hint: const Text('Select project'),
          value: value,
          items: projects
              .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name, overflow: TextOverflow.ellipsis)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _ComparisonView extends StatelessWidget {
  final Project projectA;
  final Project projectB;

  const _ComparisonView({required this.projectA, required this.projectB});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(projectA.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center),
                ),
                const SizedBox(width: 12, child: Text('vs')),
                Expanded(
                  child: Text(projectB.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center),
                ),
              ],
            ),
            const Divider(height: 28),
            _compareProgress(context),
            const SizedBox(height: 20),
            _compareRow(context, 'District', projectA.district, projectB.district),
            _compareRow(context, 'Authority', projectA.authority, projectB.authority),
            _compareRow(context, 'Contractor', projectA.contractor, projectB.contractor),
            _compareRow(context, 'Budget', Formatters.currencyLakhs(projectA.budgetLakhs),
                Formatters.currencyLakhs(projectB.budgetLakhs)),
            _compareRow(context, 'Length', '${projectA.lengthKm} km', '${projectB.lengthKm} km'),
            _compareRow(context, 'Delay', '${projectA.delayDays} days', '${projectB.delayDays} days'),
            _compareRow(context, 'Status', statusLabel(projectA.status), statusLabel(projectB.status)),
          ],
        ),
      ),
    );
  }

  Widget _compareProgress(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LabeledProgressBar(
                label: 'Completion',
                value: projectA.completionPercent / 100,
                color: Formatters.statusColor(projectA.status),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: LabeledProgressBar(
                label: 'Completion',
                value: projectB.completionPercent / 100,
                color: Formatters.statusColor(projectB.status),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _compareRow(BuildContext context, String label, String valueA, String valueB) {
    final different = valueA != valueB;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Text(label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey)),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(valueA,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontWeight: different ? FontWeight.bold : FontWeight.normal)),
              ),
              Expanded(
                child: Text(valueB,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontWeight: different ? FontWeight.bold : FontWeight.normal)),
              ),
            ],
          ),
          const Divider(height: 16),
        ],
      ),
    );
  }
}
