
class Audit {
  final String id;
  final String title;
  final String? location;
  final DateTime startedAt;
  final DateTime finishedAt;
  final int itemsCount;
  final int itemsCompleted;
  final double progressPercentage;
  final List<AuditItem>? items;

  Audit({
    required this.id,
    required this.title,
    this.location,
    required this.startedAt,
    required this.finishedAt,
    required this.itemsCount,
    this.itemsCompleted = 0,
    this.progressPercentage = 0.0,
    this.items,
  });

  factory Audit.fromJson(Map<String, dynamic> json) {
    return Audit(
      id: json['id'],
      title: json['title'],
      location: json['location'],
      startedAt: DateTime.parse(json['started_at']),
      finishedAt: DateTime.parse(json['finished_at']),
      itemsCount: json['items_count'] ?? 0,
      itemsCompleted: json['items_completed'] ?? 0,
      progressPercentage: (json['progress_percentage'] ?? 0.0).toDouble(),
      items: json['items'] != null
          ? (json['items'] as List).map((item) => AuditItem.fromJson(item)).toList()
          : null,
    );
  }
}

class AuditItem {
  final String id;
  final String auditId;
  final String sectionId;
  final int questionNumber;
  final String questionText;
  final String? answer;
  final String? answerType;
  final String? comments;
  final bool? isCompliant;
  final List<Attachment>? attachments;

  AuditItem({
    required this.id,
    required this.auditId,
    required this.sectionId,
    required this.questionNumber,
    required this.questionText,
    this.answer,
    this.answerType,
    this.comments,
    this.isCompliant,
    this.attachments,
  });

  factory AuditItem.fromJson(Map<String, dynamic> json) {
    return AuditItem(
      id: json['id'],
      auditId: json['audit_id'],
      sectionId: json['section_id'],
      questionNumber: json['question_number'],
      questionText: json['question_text'],
      answer: json['answer'],
      answerType: json['answer_type'],
      comments: json['comments'],
      isCompliant: json['is_compliant'],
      attachments: json['attachments'] != null
          ? (json['attachments'] as List).map((attachment) => Attachment.fromJson(attachment)).toList()
          : null,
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
      'answer_type': answerType,
      'comments': comments,
      'is_compliant': isCompliant,
      'attachments': attachments?.map((a) => a.toJson()).toList(),
    };
  }
}

class Attachment {
  final String id;
  final String mimeType;
  final int sizeBytes;
  final String sha256Hex;
  final DateTime createdAt;

  Attachment({
    required this.id,
    required this.mimeType,
    required this.sizeBytes,
    required this.sha256Hex,
    required this.createdAt,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'],
      mimeType: json['mime_type'],
      sizeBytes: json['size_bytes'],
      sha256Hex: json['sha256_hex'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mime_type': mimeType,
      'size_bytes': sizeBytes,
      'sha256_hex': sha256Hex,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
