import 'package:flutter/material.dart';
import '../models/audit.dart';
import '../models/audit_section.dart';
import '../services/api_service.dart';
import 'section_detail_screen.dart';
import 'report_detail_screen.dart';
import '../utils/ui_components.dart';

class AuditDetailScreen extends StatefulWidget {
  final Audit audit;

  const AuditDetailScreen({Key? key, required this.audit}) : super(key: key);

  @override
  AuditDetailScreenState createState() => AuditDetailScreenState();
}

class AuditDetailScreenState extends State<AuditDetailScreen> {
  List<AuditSection> sections = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSections();
  }

  Future<void> _loadSections() async {
    try {
      final loadedSections = await ApiService.getAuditSections(widget.audit.id);
      setState(() {
        sections = loadedSections;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Błąd ładowania sekcji: $e')),
        );
      }
    }
  }



  int get completedSectionsCount {
    return sections.where((section) => section.isCompleted).length;
  }

  bool get canGenerateReport {
    return sections.isNotEmpty && completedSectionsCount == sections.length; // 100% completion required
  }

  bool get isFullyCompleted {
    return sections.isNotEmpty && completedSectionsCount == sections.length;
  }

  String get reportStatusMessage {
    if (isFullyCompleted) {
      return 'Audyt ukończony w 100% - można generować raport';
    } else {
      final remaining = sections.length - completedSectionsCount;
      return 'Ukończ wszystkie sekcje aby móc wygenerować raport. Pozostało $remaining sekcji';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'ISO27001',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  widget.audit.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),

          // Sections list
          Expanded(
            child: sections.isEmpty
                ? Center(
                    child: Text(
                      'Brak sekcji',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: sections.length,
                    itemBuilder: (context, index) {
                      final section = sections[index];
                      return _buildSectionCard(section);
                    },
                  ),
          ),

          // Generate report button
          UIComponents.fullWidthButton(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: canGenerateReport ? _generateReport : null,
                  style: canGenerateReport 
                    ? UIComponents.primaryButtonStyle.copyWith(
                        backgroundColor: WidgetStateProperty.all(Colors.grey[700]),
                        padding: WidgetStateProperty.all(const EdgeInsets.symmetric(vertical: 20, horizontal: 24)),
                      )
                    : UIComponents.primaryButtonStyle.copyWith(
                        backgroundColor: WidgetStateProperty.all(Colors.grey[300]),
                        padding: WidgetStateProperty.all(const EdgeInsets.symmetric(vertical: 20, horizontal: 24)),
                      ),
                  child: Text(
                    'Generuj raport',
                    style: TextStyle(
                      color: canGenerateReport ? Colors.white : Colors.grey[600],
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  reportStatusMessage,
                  style: TextStyle(
                    fontSize: 12,
                    color: isFullyCompleted ? Colors.green[600] : Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(AuditSection section) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SectionDetailScreen(
              audit: widget.audit,
              section: section,
            ),
          ),
        ).then((_) => _loadSections()); // Refresh when returning
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.lightBlue[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${section.tasksCompleted}/${section.tasksTotal} zadań wykonanych',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              section.isCompleted ? Icons.check : Icons.close,
              color: section.isCompleted ? Colors.green : Colors.red,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  void _generateReport() async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Theme(
          data: ThemeData.light(),
          child: AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            content: const Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 20),
                Text('Generowanie raportu...'),
              ],
            ),
          ),
        ),
      );

      final report = await ApiService.generateAuditReport(widget.audit.id);
      
      // Close loading dialog
      if (mounted) {
        Navigator.pop(context);
        
        // Show report dialog
        _showReportDialog(report);
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) {
        Navigator.pop(context);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Błąd generowania raportu: $e')),
        );
      }
    }
  }

  void _showReportDialog(Map<String, dynamic> report) {
    final stats = report['statistics'];
    final auditInfo = report['audit_info'];
    
    showDialog(
      context: context,
      builder: (context) => Theme(
        data: ThemeData.light(),
        child: AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text(
            'Raport Audytu',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Audyt: ${auditInfo['title']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Lokalizacja: ${auditInfo['location'] ?? 'Nie podano'}'),
                  const SizedBox(height: 16),
                  
                  const Text('Statystyki:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  _buildStatRow('Wszystkie pytania:', '${stats['total_questions']}'),
                  _buildStatRow('Odpowiedziane:', '${stats['answered_questions']}'),
                  _buildStatRow('Bez odpowiedzi:', '${stats['unanswered_questions']}'),
                  const SizedBox(height: 8),
                  _buildStatRow('Odpowiedzi "Tak":', '${stats['yes_answers']}', Colors.green),
                  _buildStatRow('Odpowiedzi "Nie":', '${stats['no_answers']}', Colors.red),
                  const SizedBox(height: 8),
                  _buildStatRow('Ukończenie:', '${stats['completion_percentage']}%'),
                  _buildStatRow('Zgodność:', '${stats['compliance_percentage']}%', 
                    stats['compliance_percentage'] >= 80 ? Colors.green : 
                    stats['compliance_percentage'] >= 60 ? Colors.orange : Colors.red),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Zamknij'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showDetailedReport(report);
              },
              style: UIComponents.primaryButtonStyle,
              child: Text('Zobacz szczegóły', style: UIComponents.primaryButtonTextStyle),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value, 
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailedReport(Map<String, dynamic> report) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReportDetailScreen(report: report),
      ),
    );
  }
}
