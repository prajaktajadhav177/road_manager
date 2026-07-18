import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../widgets/project_card.dart';

class AuthorityProjectsScreen extends StatelessWidget {
  final String authorityName;

  const AuthorityProjectsScreen({super.key, required this.authorityName});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProjectProvider>();
    final projects = provider.projectsByAuthority(authorityName);

    return Scaffold(
      appBar: AppBar(title: Text(authorityName)),
      body: projects.isEmpty
          ? const Center(child: Text('No projects found for this authority.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: projects.length,
              itemBuilder: (context, index) => ProjectCard(project: projects[index]),
            ),
    );
  }
}
