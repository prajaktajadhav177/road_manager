import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/project.dart';
import '../providers/project_provider.dart';
import '../widgets/app_drawer.dart';
import '../widgets/project_card.dart';
import '../widgets/skeleton_loader.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProjectProvider>();
      if (provider.allProjects.isEmpty) provider.loadData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProjectProvider>();
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 900 ? 3 : (width > 600 ? 2 : 1);

    return Scaffold(
      appBar: AppBar(title: const Text('Projects')),
      drawer: const AppDrawer(currentRoute: '/projects'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by project name or contractor',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
              onChanged: (value) => provider.setSearchQuery(value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterDropdown<String>(
                    label: 'District',
                    value: provider.selectedDistrict,
                    items: provider.districts,
                    onChanged: provider.setDistrict,
                  ),
                  const SizedBox(width: 8),
                  _FilterDropdown<String>(
                    label: 'Authority',
                    value: provider.selectedAuthority,
                    items: provider.authorities,
                    onChanged: provider.setAuthority,
                  ),
                  const SizedBox(width: 8),
                  _FilterDropdown<ProjectStatus>(
                    label: 'Status',
                    value: provider.selectedStatus,
                    items: ProjectStatus.values,
                    itemLabel: statusLabel,
                    onChanged: provider.setStatus,
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<SortOption>(
                    initialValue: provider.sortOption,
                    onSelected: provider.setSort,
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: SortOption.nameAsc, child: Text('Name (A-Z)')),
                      PopupMenuItem(
                          value: SortOption.completionHigh, child: Text('Completion: High to Low')),
                      PopupMenuItem(
                          value: SortOption.completionLow, child: Text('Completion: Low to High')),
                      PopupMenuItem(value: SortOption.delayHigh, child: Text('Most Delayed')),
                    ],
                    child: Chip(
                      avatar: const Icon(Icons.sort, size: 18),
                      label: const Text('Sort'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (provider.selectedDistrict != null ||
                      provider.selectedAuthority != null ||
                      provider.selectedStatus != null ||
                      provider.searchQuery.isNotEmpty)
                    ActionChip(
                      avatar: const Icon(Icons.clear, size: 18),
                      label: const Text('Clear'),
                      onPressed: () {
                        _searchController.clear();
                        provider.clearFilters();
                      },
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: provider.refresh,
              child: provider.isLoading
                  ? ListView(
                      padding: const EdgeInsets.all(16),
                      children: const [
                        SkeletonProjectCard(),
                        SkeletonProjectCard(),
                        SkeletonProjectCard(),
                      ],
                    )
                  : _buildList(provider, crossAxisCount),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(ProjectProvider provider, int crossAxisCount) {
    final projects = provider.filteredProjects;
    if (projects.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 100),
          Icon(Icons.search_off, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Center(child: Text('No projects match your filters')),
        ],
      );
    }

    if (crossAxisCount == 1) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: projects.length,
        itemBuilder: (context, index) => ProjectCard(project: projects[index]),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: projects.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemBuilder: (context, index) => ProjectCard(project: projects[index]),
    );
  }
}

class _FilterDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final ValueChanged<T?> onChanged;
  final String Function(T)? itemLabel;

  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.itemLabel,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: DropdownButton<T>(
          hint: Text(label),
          value: value,
          isDense: true,
          items: items
              .map((item) => DropdownMenuItem<T>(
                    value: item,
                    child: Text(itemLabel != null ? itemLabel!(item) : item.toString()),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
