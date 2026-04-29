class AuditSection {
  final String id;
  final String auditId;
  final int sectionNumber;
  final String title;
  final String? description;
  final bool isCompleted;
  final int tasksTotal;
  final int tasksCompleted;

  AuditSection({
    required this.id,
    required this.auditId,
    required this.sectionNumber,
    required this.title,
    this.description,
    required this.isCompleted,
    this.tasksTotal = 0,
    this.tasksCompleted = 0,
  });

  factory AuditSection.fromJson(Map<String, dynamic> json) {
    return AuditSection(
      id: json['id'],
      auditId: json['audit_id'],
      sectionNumber: json['section_number'],
      title: json['title'],
      description: json['description'],
      isCompleted: json['is_completed'],
      tasksTotal: json['tasks_total'] ?? 0,
      tasksCompleted: json['tasks_completed'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'audit_id': auditId,
      'section_number': sectionNumber,
      'title': title,
      'description': description,
      'is_completed': isCompleted,
      'tasks_total': tasksTotal,
      'tasks_completed': tasksCompleted,
    };
  }
}
