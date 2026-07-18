import 'dart:async';
import 'package:flutter/material.dart';
import '../models/project.dart';
import '../models/notification_item.dart';
import '../services/data_service.dart';

enum SortOption { nameAsc, completionHigh, completionLow, delayHigh }

class AuthorityStat {
  final String name;
  final int projectsCount;
  final int completedCount;
  final double avgProgress;

  AuthorityStat({
    required this.name,
    required this.projectsCount,
    required this.completedCount,
    required this.avgProgress,
  });
}

class ProjectProvider extends ChangeNotifier {
  final DataService _service = DataService();

  bool isLoading = true;
  String? errorMessage;

  List<Project> _allProjects = [];
  List<NotificationItem> notifications = [];
  List<MonthlyProgress> monthlyProgress = [];

  // filters
  String? selectedDistrict;
  String? selectedAuthority;
  ProjectStatus? selectedStatus;
  String searchQuery = '';
  SortOption sortOption = SortOption.nameAsc;

  // compare screen selection
  String? compareIdA;
  String? compareIdB;

  Timer? _debounce;

  Future<void> loadData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _service.fetchProjects(),
        _service.fetchNotifications(),
        _service.fetchMonthlyProgress(),
      ]);
      _allProjects = results[0] as List<Project>;
      notifications = results[1] as List<NotificationItem>;
      monthlyProgress = results[2] as List<MonthlyProgress>;
    } catch (e) {
      debugPrint('Error loading data: $e');
      errorMessage = 'Failed to load data. Please try again.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadData();

  List<Project> get allProjects => _allProjects;

  List<String> get districts =>
      _allProjects.map((p) => p.district).toSet().toList()..sort();

  List<String> get authorities =>
      _allProjects.map((p) => p.authority).toSet().toList()..sort();

  // dashboard summary counts
  int get totalProjects => _allProjects.length;
  int get completedCount =>
      _allProjects.where((p) => p.status == ProjectStatus.completed).length;
  int get inProgressCount =>
      _allProjects.where((p) => p.status == ProjectStatus.inProgress).length;
  int get delayedCount =>
      _allProjects.where((p) => p.status == ProjectStatus.delayed).length;

  double get overallProgress {
    if (_allProjects.isEmpty) return 0;
    final sum = _allProjects.fold<double>(0, (a, b) => a + b.completionPercent);
    return sum / _allProjects.length;
  }

  List<AuthorityStat> get authorityStats {
    final stats = <AuthorityStat>[];
    for (final authority in authorities) {
      final projects = _allProjects.where((p) => p.authority == authority).toList();
      final completed =
          projects.where((p) => p.status == ProjectStatus.completed).length;
      final avg = projects.isEmpty
          ? 0.0
          : projects.fold<double>(0, (a, b) => a + b.completionPercent) /
              projects.length;
      stats.add(AuthorityStat(
        name: authority,
        projectsCount: projects.length,
        completedCount: completed,
        avgProgress: avg,
      ));
    }
    return stats;
  }

  List<Project> projectsByAuthority(String authority) =>
      _allProjects.where((p) => p.authority == authority).toList();

  Project? projectById(String id) {
    try {
      return _allProjects.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // filter logic
  void setDistrict(String? value) {
    selectedDistrict = value;
    notifyListeners();
  }

  void setAuthority(String? value) {
    selectedAuthority = value;
    notifyListeners();
  }

  void setStatus(ProjectStatus? value) {
    selectedStatus = value;
    notifyListeners();
  }

  void setSort(SortOption value) {
    sortOption = value;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      searchQuery = value;
      notifyListeners();
    });
  }

  void clearFilters() {
    selectedDistrict = null;
    selectedAuthority = null;
    selectedStatus = null;
    searchQuery = '';
    notifyListeners();
  }

  List<Project> get filteredProjects {
    var list = _allProjects.where((p) {
      final matchesDistrict =
          selectedDistrict == null || p.district == selectedDistrict;
      final matchesAuthority =
          selectedAuthority == null || p.authority == selectedAuthority;
      final matchesStatus =
          selectedStatus == null || p.status == selectedStatus;
      final matchesSearch = searchQuery.isEmpty ||
          p.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          p.contractor.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesDistrict && matchesAuthority && matchesStatus && matchesSearch;
    }).toList();

    switch (sortOption) {
      case SortOption.nameAsc:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SortOption.completionHigh:
        list.sort((a, b) => b.completionPercent.compareTo(a.completionPercent));
        break;
      case SortOption.completionLow:
        list.sort((a, b) => a.completionPercent.compareTo(b.completionPercent));
        break;
      case SortOption.delayHigh:
        list.sort((a, b) => b.delayDays.compareTo(a.delayDays));
        break;
    }
    return list;
  }

  // notifications
  int get unreadCount => notifications.where((n) => !n.isRead).length;

  void markAsRead(String id) {
    final n = notifications.firstWhere((n) => n.id == id);
    n.isRead = true;
    notifyListeners();
  }

  // compare screen
  void setCompareA(String? id) {
    compareIdA = id;
    notifyListeners();
  }

  void setCompareB(String? id) {
    compareIdB = id;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
