class AuditReport {
  final String auditId;
  final AuditInfo auditInfo;
  final Statistics statistics;
  final List<SectionSummary> sectionsSummary;
  final List<DetailedAnswer> detailedAnswers;

  AuditReport({
    required this.auditId,
    required this.auditInfo,
    required this.statistics,
    required this.sectionsSummary,
    required this.detailedAnswers,
  });

  factory AuditReport.fromJson(Map<String, dynamic> json) {
    return AuditReport(
      auditId: json['audit_info']['id'],
      auditInfo: AuditInfo.fromJson(json['audit_info']),
      statistics: Statistics.fromJson(json['statistics']),
      sectionsSummary: (json['sections_summary'] as List)
          .map((section) => SectionSummary.fromJson(section))
          .toList(),
      detailedAnswers: (json['detailed_answers'] as List)
          .map((answer) => DetailedAnswer.fromJson(answer))
          .toList(),
    );
  }
}

class AuditInfo {
  final String id;
  final String title;
  final String location;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final DateTime createdAt;

  AuditInfo({
    required this.id,
    required this.title,
    required this.location,
    required this.startedAt,
    this.finishedAt,
    required this.createdAt,
  });

  factory AuditInfo.fromJson(Map<String, dynamic> json) {
    return AuditInfo(
      id: json['id'],
      title: json['title'],
      location: json['location'],
      startedAt: DateTime.parse(json['started_at']),
      finishedAt: json['finished_at'] != null ? DateTime.parse(json['finished_at']) : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class Statistics {
  final int totalQuestions;
  final int answeredQuestions;
  final int unansweredQuestions;
  final int yesAnswers;
  final int noAnswers;
  final double completionPercentage;
  final double compliancePercentage;

  Statistics({
    required this.totalQuestions,
    required this.answeredQuestions,
    required this.unansweredQuestions,
    required this.yesAnswers,
    required this.noAnswers,
    required this.completionPercentage,
    required this.compliancePercentage,
  });

  factory Statistics.fromJson(Map<String, dynamic> json) {
    return Statistics(
      totalQuestions: json['total_questions'],
      answeredQuestions: json['answered_questions'],
      unansweredQuestions: json['unanswered_questions'],
      yesAnswers: json['yes_answers'],
      noAnswers: json['no_answers'],
      completionPercentage: json['completion_percentage'].toDouble(),
      compliancePercentage: json['compliance_percentage'].toDouble(),
    );
  }
}

class SectionSummary {
  final String id;
  final int sectionNumber;
  final String title;
  final String description;
  final bool isCompleted;
  final int totalQuestions;
  final int answeredQuestions;
  final int yesAnswers;
  final int noAnswers;

  SectionSummary({
    required this.id,
    required this.sectionNumber,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.totalQuestions,
    required this.answeredQuestions,
    required this.yesAnswers,
    required this.noAnswers,
  });

  factory SectionSummary.fromJson(Map<String, dynamic> json) {
    return SectionSummary(
      id: json['id'],
      sectionNumber: json['section_number'],
      title: json['title'],
      description: json['description'],
      isCompleted: json['is_completed'],
      totalQuestions: json['total_questions'],
      answeredQuestions: json['answered_questions'],
      yesAnswers: json['yes_answers'],
      noAnswers: json['no_answers'],
    );
  }
}

class DetailedAnswer {
  final int sectionNumber;
  final String sectionTitle;
  final String questionText;
  final String answer;
  final String comments;

  DetailedAnswer({
    required this.sectionNumber,
    required this.sectionTitle,
    required this.questionText,
    required this.answer,
    required this.comments,
  });

  factory DetailedAnswer.fromJson(Map<String, dynamic> json) {
    return DetailedAnswer(
      sectionNumber: json['section_number'],
      sectionTitle: json['section_title'],
      questionText: json['question_text'],
      answer: json['answer'],
      comments: json['comments'] ?? '',
    );
  }
}
