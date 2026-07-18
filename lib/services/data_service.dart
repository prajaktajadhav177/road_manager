import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/project.dart';
import '../models/notification_item.dart';

// Loads data from local JSON files for now.
// Later this can be changed to use Dio/http calls to a real API,
// only this file would need to change.
class DataService {
  Future<List<Project>> fetchProjects() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final raw = await rootBundle.loadString('assets/data/projects.json');
    final List data = json.decode(raw);
    return data.map((e) => Project.fromJson(e)).toList();
  }

  Future<List<NotificationItem>> fetchNotifications() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final raw = await rootBundle.loadString('assets/data/notifications.json');
    final List data = json.decode(raw);
    return data.map((e) => NotificationItem.fromJson(e)).toList();
  }

  Future<List<MonthlyProgress>> fetchMonthlyProgress() async {
    final raw = await rootBundle.loadString('assets/data/monthly_progress.json');
    final List data = json.decode(raw);
    return data.map((e) => MonthlyProgress.fromJson(e)).toList();
  }
}
