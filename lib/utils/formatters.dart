import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/project.dart';
import 'app_theme.dart';

class Formatters {
  static final DateFormat _dateFmt = DateFormat('dd MMM yyyy');

  static String date(DateTime d) => _dateFmt.format(d);

  static String currencyLakhs(double lakhs) {
    if (lakhs >= 100000) {
      return '₹${(lakhs / 100000).toStringAsFixed(1)} Cr';
    }
    return '₹${NumberFormat('#,##0').format(lakhs)} L';
  }

  static Color statusColor(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.completed:
        return StatusColors.completed;
      case ProjectStatus.inProgress:
        return StatusColors.inProgress;
      case ProjectStatus.delayed:
        return StatusColors.delayed;
    }
  }
}
