import 'package:material_ui/material_ui.dart';

enum SafetyCategory {
  home,
  vehicle,
  workplace,
  personal,
  health,
}

/// Three-tier inspection result classification based on Yes/No answers.
enum InspectionResultStatus {
  safe,
  needsAttention,
  critical,
}

extension InspectionResultStatusX on InspectionResultStatus {
  String get label {
    switch (this) {
      case InspectionResultStatus.safe:
        return 'Safe';
      case InspectionResultStatus.needsAttention:
        return 'Needs Attention';
      case InspectionResultStatus.critical:
        return 'Critical';
    }
  }

  String get description {
    switch (this) {
      case InspectionResultStatus.safe:
        return 'All applicable safety conditions passed.';
      case InspectionResultStatus.needsAttention:
        return 'Some safety conditions require follow-up action.';
      case InspectionResultStatus.critical:
        return 'Immediate corrective action is required.';
    }
  }

  static InspectionResultStatus evaluate({
    required int passedCount,
    required int flaggedCount,
    required int totalCount,
  }) {
    if (flaggedCount == 0) {
      return InspectionResultStatus.safe;
    }
    final score = totalCount == 0 ? 0 : (passedCount / totalCount) * 100;
    if (flaggedCount >= 3 || score < 50) {
      return InspectionResultStatus.critical;
    }
    return InspectionResultStatus.needsAttention;
  }
}

extension SafetyCategoryX on SafetyCategory {
  String get label {
    switch (this) {
      case SafetyCategory.home:
        return 'Home';
      case SafetyCategory.vehicle:
        return 'Vehicle';
      case SafetyCategory.workplace:
        return 'Workplace';
      case SafetyCategory.personal:
        return 'Personal';
      case SafetyCategory.health:
        return 'Health';
    }
  }

  IconData get icon {
    switch (this) {
      case SafetyCategory.home:
        return Icons.home_rounded;
      case SafetyCategory.vehicle:
        return Icons.directions_car_rounded;
      case SafetyCategory.workplace:
        return Icons.work_rounded;
      case SafetyCategory.personal:
        return Icons.shield_rounded;
      case SafetyCategory.health:
        return Icons.health_and_safety_rounded;
    }
  }
}

enum CheckFilter {
  all,
  inProgress,
  completed,
  needsAttention,
}

enum TaskPriority {
  high,
  medium,
  low,
}

extension TaskPriorityX on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }
}

extension CheckFilterX on CheckFilter {
  String get label {
    switch (this) {
      case CheckFilter.all:
        return 'All';
      case CheckFilter.inProgress:
        return 'In progress';
      case CheckFilter.completed:
        return 'Completed';
      case CheckFilter.needsAttention:
        return 'Attention';
    }
  }
}

class CheckItem {
  const CheckItem({
    required this.id,
    required this.title,
    this.note = '',
    this.isChecked = false,
    this.isFlagged = false,
    this.priority = TaskPriority.medium,
  });

  final String id;
  final String title;
  final String note;
  final bool isChecked;
  final bool isFlagged;
  final TaskPriority priority;

  CheckItem copyWith({
    String? id,
    String? title,
    String? note,
    bool? isChecked,
    bool? isFlagged,
    TaskPriority? priority,
  }) {
    return CheckItem(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      isChecked: isChecked ?? this.isChecked,
      isFlagged: isFlagged ?? this.isFlagged,
      priority: priority ?? this.priority,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'isChecked': isChecked,
        'isFlagged': isFlagged,
        'priority': priority.name,
      };

  factory CheckItem.fromJson(Map<String, dynamic> json) {
    final priorityName = json['priority'] as String? ?? TaskPriority.medium.name;
    final priority = TaskPriority.values.firstWhere(
      (p) => p.name == priorityName,
      orElse: () => TaskPriority.medium,
    );

    return CheckItem(
      id: json['id'] as String,
      title: json['title'] as String,
      note: json['note'] as String? ?? '',
      isChecked: json['isChecked'] as bool? ?? false,
      isFlagged: json['isFlagged'] as bool? ?? false,
      priority: priority,
    );
  }
}

class SafetyChecklist {
  const SafetyChecklist({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.items,
    this.lastUpdated,
  });

  final String id;
  final String title;
  final String subtitle;
  final SafetyCategory category;
  final List<CheckItem> items;
  final DateTime? lastUpdated;

  int get totalCount => items.length;

  int get completedCount => items.where((item) => item.isChecked).length;

  int get flaggedCount => items.where((item) => item.isFlagged).length;

  double get progress => totalCount == 0 ? 0 : completedCount / totalCount;

  int get scorePercent => (progress * 100).round();

  bool get isCompleted => totalCount > 0 && completedCount == totalCount && flaggedCount == 0;

  bool get needsAttention => flaggedCount > 0;

  SafetyChecklist copyWith({
    String? id,
    String? title,
    String? subtitle,
    SafetyCategory? category,
    List<CheckItem>? items,
    DateTime? lastUpdated,
  }) {
    return SafetyChecklist(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      category: category ?? this.category,
      items: items ?? this.items,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'category': category.name,
        'items': items.map((item) => item.toJson()).toList(),
        'lastUpdated': lastUpdated?.toIso8601String(),
      };

  factory SafetyChecklist.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? SafetyCategory.personal.name;
    final category = SafetyCategory.values.firstWhere(
      (value) => value.name == categoryName,
      orElse: () => SafetyCategory.personal,
    );

    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return SafetyChecklist(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      category: category,
      items: rawItems
          .map((item) => CheckItem.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.tryParse(json['lastUpdated'] as String)
          : null,
    );
  }
}

class CheckLogEntry {
  const CheckLogEntry({
    required this.id,
    required this.checklistId,
    required this.checklistTitle,
    required this.category,
    required this.passedCount,
    required this.totalCount,
    required this.flaggedCount,
    required this.completedAt,
    this.summary = '',
  });

  final String id;
  final String checklistId;
  final String checklistTitle;
  final SafetyCategory category;
  final int passedCount;
  final int totalCount;
  final int flaggedCount;
  final DateTime completedAt;
  final String summary;

  int get scorePercent => totalCount == 0 ? 0 : ((passedCount / totalCount) * 100).round();

  bool get isAllClear => flaggedCount == 0 && passedCount == totalCount && totalCount > 0;

  InspectionResultStatus get resultStatus => InspectionResultStatusX.evaluate(
        passedCount: passedCount,
        flaggedCount: flaggedCount,
        totalCount: totalCount,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'checklistId': checklistId,
        'checklistTitle': checklistTitle,
        'category': category.name,
        'passedCount': passedCount,
        'totalCount': totalCount,
        'flaggedCount': flaggedCount,
        'completedAt': completedAt.toIso8601String(),
        'summary': summary,
      };

  factory CheckLogEntry.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? SafetyCategory.personal.name;
    final category = SafetyCategory.values.firstWhere(
      (value) => value.name == categoryName,
      orElse: () => SafetyCategory.personal,
    );

    return CheckLogEntry(
      id: json['id'] as String,
      checklistId: json['checklistId'] as String? ?? '',
      checklistTitle: json['checklistTitle'] as String,
      category: category,
      passedCount: json['passedCount'] as int? ?? 0,
      totalCount: json['totalCount'] as int? ?? 0,
      flaggedCount: json['flaggedCount'] as int? ?? 0,
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ?? DateTime.now(),
      summary: json['summary'] as String? ?? '',
    );
  }
}
