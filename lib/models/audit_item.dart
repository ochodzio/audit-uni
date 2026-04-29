class AuditItem {
  final String id;
  final String auditId;
  final String sectionId;
  final int questionNumber;
  final String questionText;
  final String? answer;
  final DateTime createdAt;
  final String answerType;
  final String? comments;
  final bool? isCompliant;

  AuditItem({
    required this.id,
    required this.auditId,
    required this.sectionId,
    required this.questionNumber,
    required this.questionText,
    this.answer,
    required this.createdAt,
    this.answerType = 'yes_no',
    this.comments,
    this.isCompliant,
  });

  factory AuditItem.fromJson(Map<String, dynamic> json) {
    return AuditItem(
      id: json['id'],
      auditId: json['audit_id'],
      sectionId: json['section_id'],
      questionNumber: json['question_number'],
      questionText: json['question_text'],
      answer: json['answer'],
      createdAt: DateTime.parse(json['created_at']),
      answerType: json['answer_type'] ?? 'yes_no',
      comments: json['comments'],
      isCompliant: json['is_compliant'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'audit_id': auditId,
      'section_id': sectionId,
      'question_number': questionNumber,
      'question_text': questionText,
      'answer': answer,
      'created_at': createdAt.toIso8601String(),
      'answer_type': answerType,
      'comments': comments,
      'is_compliant': isCompliant,
    };
  }

  AuditItem copyWith({
    String? id,
    String? auditId,
    String? sectionId,
    int? questionNumber,
    String? questionText,
    String? answer,
    DateTime? createdAt,
    String? answerType,
    String? comments,
    bool? isCompliant,
  }) {
    return AuditItem(
      id: id ?? this.id,
      auditId: auditId ?? this.auditId,
      sectionId: sectionId ?? this.sectionId,
      questionNumber: questionNumber ?? this.questionNumber,
      questionText: questionText ?? this.questionText,
      answer: answer ?? this.answer,
      createdAt: createdAt ?? this.createdAt,
      answerType: answerType ?? this.answerType,
      comments: comments ?? this.comments,
      isCompliant: isCompliant ?? this.isCompliant,
    );
  }
}
