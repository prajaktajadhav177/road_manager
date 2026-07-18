enum ProjectStatus { completed, inProgress, delayed }

ProjectStatus statusFromString(String value) {
  switch (value) {
    case 'completed':
      return ProjectStatus.completed;
    case 'delayed':
      return ProjectStatus.delayed;
    default:
      return ProjectStatus.inProgress;
  }
}

String statusLabel(ProjectStatus status) {
  switch (status) {
    case ProjectStatus.completed:
      return 'Completed';
    case ProjectStatus.delayed:
      return 'Delayed';
    case ProjectStatus.inProgress:
      return 'In Progress';
  }
}

class ConstructionStage {
  final String name;
  final double progress; // 0.0 - 1.0

  ConstructionStage({required this.name, required this.progress});

  factory ConstructionStage.fromJson(Map<String, dynamic> json) {
    return ConstructionStage(
      name: json['name'] as String,
      progress: (json['progress'] as num).toDouble(),
    );
  }
}

class MaterialItem {
  final String name;
  final double quantity;
  final String unit;

  MaterialItem({required this.name, required this.quantity, required this.unit});

  factory MaterialItem.fromJson(Map<String, dynamic> json) {
    return MaterialItem(
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
    );
  }
}

class TimelineEvent {
  final DateTime date;
  final String title;
  final String description;

  TimelineEvent({required this.date, required this.title, required this.description});

  factory TimelineEvent.fromJson(Map<String, dynamic> json) {
    return TimelineEvent(
      date: DateTime.parse(json['date'] as String),
      title: json['title'] as String,
      description: json['description'] as String,
    );
  }
}

class Project {
  final String id;
  final String name;
  final String district;
  final String authority;
  final String contractor;
  final double completionPercent;
  final ProjectStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final double budgetLakhs;
  final double lengthKm;
  final int delayDays;
  final List<ConstructionStage> stages;
  final List<MaterialItem> materials;
  final List<TimelineEvent> timeline;

  Project({
    required this.id,
    required this.name,
    required this.district,
    required this.authority,
    required this.contractor,
    required this.completionPercent,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.budgetLakhs,
    required this.lengthKm,
    required this.delayDays,
    required this.stages,
    required this.materials,
    required this.timeline,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String,
      name: json['name'] as String,
      district: json['district'] as String,
      authority: json['authority'] as String,
      contractor: json['contractor'] as String,
      completionPercent: (json['completionPercent'] as num).toDouble(),
      status: statusFromString(json['status'] as String),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      budgetLakhs: (json['budgetLakhs'] as num).toDouble(),
      lengthKm: (json['lengthKm'] as num).toDouble(),
      delayDays: json['delayDays'] as int,
      stages: (json['stages'] as List)
          .map((e) => ConstructionStage.fromJson(e as Map<String, dynamic>))
          .toList(),
      materials: (json['materials'] as List)
          .map((e) => MaterialItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      timeline: (json['timeline'] as List)
          .map((e) => TimelineEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
