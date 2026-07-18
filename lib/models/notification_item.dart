class NotificationItem {
  final String id;
  final String projectId;
  final String title;
  final String message;
  final DateTime date;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.projectId,
    required this.title,
    required this.message,
    required this.date,
    required this.isRead,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] as String,
      projectId: json['projectId'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      date: DateTime.parse(json['date'] as String),
      isRead: json['isRead'] as bool,
    );
  }
}

class MonthlyProgress {
  final String month;
  final double avgCompletion;

  MonthlyProgress({required this.month, required this.avgCompletion});

  factory MonthlyProgress.fromJson(Map<String, dynamic> json) {
    return MonthlyProgress(
      month: json['month'] as String,
      avgCompletion: (json['avgCompletion'] as num).toDouble(),
    );
  }
}
