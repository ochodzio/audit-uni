import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' as http_parser;
import '../models/audit.dart';
import '../models/audit_section.dart';
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.0.108:8080'; // Test z rzeczywistym IP

  // Helper function to reduce redundancy in error handling
  static void _handleHttpError(http.Response response, String operation) {
    if (response.statusCode >= 400) {
      if (response.statusCode == 404) {
        throw Exception('$operation: Resource not found');
      } else {
        throw Exception('Failed to $operation: ${response.statusCode}');
      }
    }
  }

  static Future<List<Audit>> getAudits({
    String? search,
    DateTime? dateFrom,
    DateTime? dateTo,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
        'offset': offset.toString(),
      };
      
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (dateFrom != null) {
        queryParams['date_from'] = dateFrom.toIso8601String();
      }
      if (dateTo != null) {
        queryParams['date_to'] = dateTo.toIso8601String();
      }

      final uri = Uri.parse('$baseUrl/audits').replace(queryParameters: queryParams);
      
      final response = await AuthService.authenticatedRequest(
        (headers) => http.get(uri, headers: headers),
      );

      _handleHttpError(response, 'load audits');
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((json) => Audit.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching audits: $e');
    }
  }

  static Future<Audit> getAuditById(String id) async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.get(Uri.parse('$baseUrl/audits/$id'), headers: headers),
      );

      _handleHttpError(response, 'load audit details');
      final Map<String, dynamic> jsonData = json.decode(response.body);
      return Audit.fromJson(jsonData);
    } catch (e) {
      throw Exception('Error fetching audit details: $e');
    }
  }

  static Future<String> createAudit({
    required String title,
    required String location,
    required DateTime startedAt,
    required DateTime finishedAt,
    String? templateAuditId,
  }) async {
    try {
      final requestBody = {
        'title': title,
        'location': location,
        'started_at': startedAt.toIso8601String(),
        'finished_at': finishedAt.toIso8601String(),
      };
      
      if (templateAuditId != null) {
        requestBody['template_audit_id'] = templateAuditId;
      }

      final response = await AuthService.authenticatedRequest(
        (headers) => http.post(
          Uri.parse('$baseUrl/audits'),
          headers: headers,
          body: json.encode(requestBody),
        ),
      );

      _handleHttpError(response, 'create audit');
      // Backend returns the audit ID as a string
      return response.body.replaceAll('"', ''); // Remove quotes if present
    } catch (e) {
      throw Exception('Error creating audit: $e');
    }
  }

  static Future<Audit> updateAudit(String auditId, {
    String? title,
    String? location,
    DateTime? startedAt,
    DateTime? finishedAt,
  }) async {
    try {
      final Map<String, dynamic> updateData = {};
      if (title != null) updateData['title'] = title;
      if (location != null) updateData['location'] = location;
      if (startedAt != null) updateData['started_at'] = startedAt.toIso8601String();
      if (finishedAt != null) updateData['finished_at'] = finishedAt.toIso8601String();

      final response = await AuthService.authenticatedRequest(
        (headers) => http.patch(
          Uri.parse('$baseUrl/audits/$auditId'),
          headers: headers,
          body: json.encode(updateData),
        ),
      );

      _handleHttpError(response, 'update audit');
      final Map<String, dynamic> jsonData = json.decode(response.body);
      return Audit.fromJson(jsonData);
    } catch (e) {
      throw Exception('Error updating audit: $e');
    }
  }

  static Future<bool> deleteAudit(String auditId) async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.delete(Uri.parse('$baseUrl/audits/$auditId'), headers: headers),
      );

      _handleHttpError(response, 'delete audit');
      return true;
    } catch (e) {
      throw Exception('Error deleting audit: $e');
    }
  }

  // Audit Items methods
  static Future<List<AuditItem>> getAuditItems(String auditId) async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.get(Uri.parse('$baseUrl/audits/$auditId/items'), headers: headers),
      );

      _handleHttpError(response, 'load audit items');
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((json) => AuditItem.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching audit items: $e');
    }
  }

  static Future<AuditItem> getAuditItem(String auditId, String itemId) async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.get(Uri.parse('$baseUrl/audits/$auditId/items/$itemId'), headers: headers),
      );

      _handleHttpError(response, 'load audit item');
      final Map<String, dynamic> jsonData = json.decode(response.body);
      return AuditItem.fromJson(jsonData);
    } catch (e) {
      throw Exception('Error fetching audit item: $e');
    }
  }

  static Future<String> createAuditItem(String auditId, {
    required String sectionId,
    required int questionNumber,
    required String questionText,
    String? answer,
    String? answerType,
    String? comments,
    bool? isCompliant,
  }) async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.post(
          Uri.parse('$baseUrl/audits/$auditId/items'),
          headers: headers,
          body: json.encode({
            'section_id': sectionId,
            'question_number': questionNumber,
            'question_text': questionText,
            'answer': answer,
            'answer_type': answerType,
            'comments': comments,
            'is_compliant': isCompliant,
          }),
        ),
      );

      _handleHttpError(response, 'create audit item');
      return response.body.replaceAll('"', ''); // Remove quotes if present
    } catch (e) {
      throw Exception('Error creating audit item: $e');
    }
  }

  static Future<AuditItem> updateAuditItem(String auditId, String itemId, {
    String? sectionId,
    int? questionNumber,
    String? questionText,
    String? answer,
    String? answerType,
    String? comments,
    bool? isCompliant,
  }) async {
    try {
      final Map<String, dynamic> updateData = {};
      if (sectionId != null) updateData['section_id'] = sectionId;
      if (questionNumber != null) updateData['question_number'] = questionNumber;
      if (questionText != null) updateData['question_text'] = questionText;
      if (answer != null) updateData['answer'] = answer;
      if (answerType != null) updateData['answer_type'] = answerType;
      if (comments != null) updateData['comments'] = comments;
      if (isCompliant != null) updateData['is_compliant'] = isCompliant;

      final response = await AuthService.authenticatedRequest(
        (headers) => http.patch(
          Uri.parse('$baseUrl/audits/$auditId/items/$itemId'),
          headers: headers,
          body: json.encode(updateData),
        ),
      );

      _handleHttpError(response, 'update audit item');
      final Map<String, dynamic> jsonData = json.decode(response.body);
      return AuditItem.fromJson(jsonData);
    } catch (e) {
      throw Exception('Error updating audit item: $e');
    }
  }

  // Section methods
  static Future<List<AuditSection>> getAuditSections(String auditId) async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.get(
          Uri.parse('$baseUrl/audits/$auditId/sections'),
          headers: headers,
        ),
      );

      _handleHttpError(response, 'get audit sections');
      // Ensure UTF-8 decoding
      final responseBody = utf8.decode(response.bodyBytes);
      final List<dynamic> jsonList = json.decode(responseBody);
      return jsonList.map((json) => AuditSection.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error getting audit sections: $e');
    }
  }

  static Future<String> createAuditSection({
    required String auditId,
    required int sectionNumber,
    required String title,
    String? description,
  }) async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.post(
          Uri.parse('$baseUrl/audits/$auditId/sections'),
          headers: headers,
          body: json.encode({
            'section_number': sectionNumber,
            'title': title,
            'description': description,
          }),
        ),
      );

      _handleHttpError(response, 'create audit section');
      return response.body.replaceAll('"', ''); // Remove quotes from response
    } catch (e) {
      throw Exception('Error creating audit section: $e');
    }
  }

  static Future<AuditSection> updateAuditSection({
    required String auditId,
    required String sectionId,
    String? title,
    String? description,
    bool? isCompleted,
  }) async {
    try {
      final Map<String, dynamic> updateData = {};
      if (title != null) updateData['title'] = title;
      if (description != null) updateData['description'] = description;
      if (isCompleted != null) updateData['is_completed'] = isCompleted;

      final response = await AuthService.authenticatedRequest(
        (headers) => http.patch(
          Uri.parse('$baseUrl/audits/$auditId/sections/$sectionId'),
          headers: headers,
          body: json.encode(updateData),
        ),
      );

      _handleHttpError(response, 'update audit section');
      final Map<String, dynamic> jsonData = json.decode(response.body);
      return AuditSection.fromJson(jsonData);
    } catch (e) {
      throw Exception('Error updating audit section: $e');
    }
  }

  // Generate audit report
  static Future<Map<String, dynamic>> generateAuditReport(String auditId) async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.get(
          Uri.parse('$baseUrl/audits/$auditId/report'),
          headers: headers,
        ),
      );

      _handleHttpError(response, 'generate report');
      return json.decode(response.body);
    } catch (e) {
      throw Exception('Error generating report: $e');
    }
  }

  // Get ISO 27001 template audit ID
  static Future<String?> getISO27001TemplateId() async {
    try {
      final templates = await getTemplates();
      
      final iso27001Templates = templates.where((audit) => 
        audit.title.toLowerCase().contains('iso 27001') || 
        audit.title.toLowerCase().contains('iso') && audit.title.toLowerCase().contains('27001')
      );
      return iso27001Templates.isNotEmpty ? iso27001Templates.first.id : null;
    } catch (e) {
      return null;
    }
  }

  static Future<List<Audit>> getTemplates() async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.get(Uri.parse('$baseUrl/audits/templates'), headers: headers),
      );

      _handleHttpError(response, 'load templates');
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((json) => Audit.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching templates: $e');
    }
  }

  // Template-specific methods (no ownership checks)
  static Future<List<AuditSection>> getTemplateSections(String templateId) async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.get(Uri.parse('$baseUrl/audits/templates/$templateId/sections'), headers: headers),
      );

      _handleHttpError(response, 'load template sections');
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((json) => AuditSection.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching template sections: $e');
    }
  }

  static Future<List<AuditItem>> getTemplateItems(String templateId) async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.get(Uri.parse('$baseUrl/audits/templates/$templateId/items'), headers: headers),
      );

      _handleHttpError(response, 'load template items');
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((json) => AuditItem.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching template items: $e');
    }
  }

  // Attachment methods
  static Future<Map<String, dynamic>> uploadAttachment(String itemId, File file) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/items/$itemId/attachments'));

      // Add only Authorization header (not Content-Type for multipart)
      final accessToken = await AuthService.getAccessToken();
      if (accessToken != null) {
        request.headers['Authorization'] = 'Bearer $accessToken';
      }

      // Robust filename extraction (handles both / and \ paths)
      final filename = file.path.split(RegExp(r'[\\/]+')).last;
      // Add file with manually set content type (fix for emulator)
      String? contentType = _getContentTypeFromExtension(file.path);

      final multipartFile = await http.MultipartFile.fromPath(
        'file',
        file.path,
        filename: filename,
        contentType: contentType != null ? http_parser.MediaType.parse(contentType) : null,
      );
      request.files.add(multipartFile);

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 400) {
        // include response body to ease debugging
        throw Exception('Failed to upload attachment: ${response.statusCode} - ${response.body}');
      }

      return json.decode(response.body);
    } catch (e) {
      // keep exception informative
      throw Exception('Error uploading attachment: $e');
    }
  }

  // Get attachments for an item
  static Future<List<Map<String, dynamic>>> getItemAttachments(String itemId) async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.get(Uri.parse('$baseUrl/items/$itemId/attachments'), headers: headers),
      );

      _handleHttpError(response, 'load attachments');
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Error fetching attachments: $e');
    }
  }

  // Download attachment file
  static Future<List<int>> downloadAttachment(String attachmentId) async {
    try {
      final response = await AuthService.authenticatedRequest(
        (headers) => http.get(Uri.parse('$baseUrl/items/attachments/$attachmentId'), headers: headers),
      );

      _handleHttpError(response, 'download attachment');
      return response.bodyBytes;
    } catch (e) {
      throw Exception('Error downloading attachment: $e');
    }
  }

  // Helper function to get Content-Type from file extension
  static String? _getContentTypeFromExtension(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'bmp':
        return 'image/bmp';
      case 'webp':
        return 'image/webp';
      case 'pdf':
        return 'application/pdf';
      default:
        return null;
    }
  }
}