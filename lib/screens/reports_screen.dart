import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/pdf_service.dart';
import '../services/auth_service.dart';
import '../models/audit.dart';
import '../models/audit_report.dart';
import 'detailed_answers_screen.dart';
import '../utils/ui_components.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  
  @override
  ReportsScreenState createState() => ReportsScreenState();
}

class ReportsScreenState extends State<ReportsScreen> {
  List<Audit> completedAudits = [];
  Set<String> selectedAuditIds = <String>{};
  bool isLoading = true;

  // Helper methods to handle context usage after async operations
  void _showSnackBar(String message, {Color? backgroundColor}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
        ),
      );
    }
  }

  void _popContext() {
    if (mounted) {
      Navigator.pop(context);
    }
  }
  bool isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    _loadCompletedAudits();
  }

  Future<void> _loadCompletedAudits() async {
    try {
      final audits = await ApiService.getAudits();
      // Filter audits that are 100% completed
      setState(() {
        completedAudits = audits.where((audit) => 
          audit.progressPercentage >= 100.0).toList();
        isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        _showSnackBar('Błąd ładowania raportów: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Raporty',
            style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Raporty',
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          // Reports list
          Expanded(
            child: completedAudits.isEmpty 
                ? Center(
                    child: Text(
                      'Brak zakończonych auditów',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    itemCount: completedAudits.length,
                    itemBuilder: (context, index) {
                      final audit = completedAudits[index];
                      return _buildReportCard(context, audit);
                    },
                  ),
          ),

          // Export button
          if (completedAudits.isNotEmpty && !isSelectionMode)
            UIComponents.fullWidthButton(
              padding: const EdgeInsets.all(20.0),
              child: ElevatedButton(
                onPressed: () {
                  _startSelectionMode();
                },
                style: UIComponents.primaryButtonStyle,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.download, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Eksportuj raporty',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Export selected button in selection mode
          if (isSelectionMode)
            Container(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // Select all / deselect all button
                  UIComponents.fullWidthButton(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          if (selectedAuditIds.length == completedAudits.length) {
                            selectedAuditIds.clear();
                          } else {
                            selectedAuditIds = completedAudits.map((audit) => audit.id).toSet();
                          }
                        });
                      },
                      style: UIComponents.secondaryButtonStyle,
                      child: Text(
                        selectedAuditIds.length == completedAudits.length 
                          ? 'Odznacz wszystkie' 
                          : 'Zaznacz wszystkie',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Export selected button
                  UIComponents.fullWidthButton(
                    child: ElevatedButton(
                      onPressed: selectedAuditIds.isNotEmpty ? () {
                        _exportSelectedReports(context);
                      } : null,
                      style: UIComponents.primaryButtonStyle,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.download, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            selectedAuditIds.isNotEmpty 
                              ? 'Eksportuj zaznaczone (${selectedAuditIds.length})'
                              : 'Zaznacz raporty do eksportu',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Cancel button
                  UIComponents.fullWidthButton(
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          isSelectionMode = false;
                          selectedAuditIds.clear();
                        });
                      },
                      style: UIComponents.secondaryButtonStyle,
                      child: const Text('Anuluj'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReportCard(BuildContext context, Audit audit) {
    final isSelected = selectedAuditIds.contains(audit.id);
    
    return GestureDetector(
      onTap: () {
        if (isSelectionMode) {
          setState(() {
            if (isSelected) {
              selectedAuditIds.remove(audit.id);
            } else {
              selectedAuditIds.add(audit.id);
            }
          });
        } else {
          _showReportDetails(context, audit);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade700 : Colors.blue,
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withValues(alpha: 0.3),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Test icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.assignment,
                  color: Colors.white,
                  size: 24,
                ),
              ),

              const SizedBox(width: 15),

              // Test info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      audit.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Zakończono: ${audit.finishedAt.day}/${audit.finishedAt.month}/${audit.finishedAt.year}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),

              // Selection checkbox and status
              Column(
                children: [
                  if (isSelectionMode)
                    Icon(
                      isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.7),
                      size: 24,
                    )
                  else
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 24,
                    ),
                  const SizedBox(height: 5),
                  if (!isSelectionMode)
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white.withValues(alpha: 0.7),
                      size: 16,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startSelectionMode() {
    setState(() {
      isSelectionMode = true;
      selectedAuditIds.clear();
    });
  }

  void _showReportDetails(BuildContext context, Audit audit) async {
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
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Generowanie raportu...'),
            ],
          ),
        ),
      ),
    );

    try {
      // Generate report
      final reportData = await ApiService.generateAuditReport(audit.id);
      final report = AuditReport.fromJson(reportData);
      
      if (mounted) {
        // Close loading dialog
        _popContext();
        
        // Show report details
        _showReportModal(audit, report);
      }
      
    } catch (e) {
      if (mounted) {
        // Close loading dialog
        _popContext();
        
        _showSnackBar('Błąd generowania raportu: $e');
      }
    }
  }

  void _showReportModal(Audit audit, AuditReport report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Report header
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.assignment, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.auditInfo.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        report.auditInfo.finishedAt != null 
                          ? '${report.auditInfo.finishedAt!.day}/${report.auditInfo.finishedAt!.month}/${report.auditInfo.finishedAt!.year}'
                          : 'W trakcie',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: report.statistics.completionPercentage >= 100 ? Colors.green : Colors.orange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    report.statistics.completionPercentage >= 100 ? 'ZAKOŃCZONY' : 'W TRAKCIE',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Statistics cards
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Zgodność',
                    '${report.statistics.compliancePercentage.toStringAsFixed(1)}%',
                    Colors.blue,
                    Icons.check_circle,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildStatCard(
                    'Ukończenie',
                    '${report.statistics.completionPercentage.toStringAsFixed(1)}%',
                    Colors.green,
                    Icons.assignment_turned_in,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Odpowiedzi TAK',
                    '${report.statistics.yesAnswers}',
                    Colors.green,
                    Icons.thumb_up,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildStatCard(
                    'Odpowiedzi NIE',
                    '${report.statistics.noAnswers}',
                    Colors.red,
                    Icons.thumb_down,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Sections summary
            const Text(
              'Sekcje audytu',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: report.sectionsSummary.length,
                itemBuilder: (context, index) {
                  final section = report.sectionsSummary[index];
                  return _buildSectionCard(section);
                },
              ),
            ),

            const SizedBox(height: 10),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showDetailedAnswers(context, report);
                    },
                    icon: const Icon(Icons.list),
                    label: const Text('Szczegóły'),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _downloadSingleReport(audit),
                    icon: const Icon(Icons.download),
                    label: const Text('Pobierz'),
                    style: UIComponents.primaryButtonStyle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(SectionSummary section) {
    double compliance = section.answeredQuestions > 0 
        ? (section.yesAnswers / section.answeredQuestions) * 100 
        : 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: section.isCompleted ? Colors.green : Colors.orange,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '${section.sectionNumber}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${section.yesAnswers} TAK, ${section.noAnswers} NIE',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${compliance.toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: compliance >= 75 ? Colors.green : Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailedAnswers(BuildContext context, AuditReport report) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailedAnswersScreen(report: report),
      ),
    );
  }

  void _exportSelectedReports(BuildContext context) {
    final selectedAudits = completedAudits.where((audit) => 
      selectedAuditIds.contains(audit.id)).toList();
    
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
            'Eksportuj zaznaczone raporty',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Wybierz format eksportu dla ${selectedAudits.length} zaznaczonych raportów:',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              ...selectedAudits.map((audit) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  '• ${audit.title}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              )).toList(),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: UIComponents.secondaryButtonStyle,
              child: const Text('Anuluj'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _performExportSelectedReports(selectedAudits);
              },
              style: UIComponents.primaryButtonStyle,
              child: const Text('Eksportuj jako PDF'),
            ),
          ],
        ),
      ),
    );
  }

  void _performExportSelectedReports(List<Audit> audits) async {
    try {
      // Pokaż progress indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Dialog(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 20),
                Text('Pobieranie danych audytów...'),
              ],
            ),
          ),
        ),
      );

      // Pobierz dane użytkownika
      final currentUser = await AuthService.getUserProfile();
      String? authorName;
      if (currentUser != null) {
        authorName = '${currentUser.firstName ?? ''} ${currentUser.lastName ?? ''}'.trim();
        if (authorName.isEmpty) authorName = currentUser.email;
      }

      // Pobierz pełne dane dla każdego audytu (z pytaniami)
      List<Audit> fullAudits = [];
      for (int i = 0; i < audits.length; i++) {
        try {
          // Zaktualizuj tekst w dialogu
          if (mounted) {
            Navigator.pop(context);
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => Dialog(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(width: 20),
                      Text('Pobieranie danych ${i + 1}/${audits.length}...'),
                    ],
                  ),
                ),
              ),
            );
          }

          final audit = audits[i];
          final fullAudit = await ApiService.getAuditById(audit.id);
          final auditItems = await ApiService.getAuditItems(audit.id);
          
          // Utwórz nowy audit z pełnymi danymi
          final auditWithItems = Audit(
            id: fullAudit.id,
            title: fullAudit.title,
            location: fullAudit.location,
            startedAt: fullAudit.startedAt,
            finishedAt: fullAudit.finishedAt,
            itemsCount: fullAudit.itemsCount,
            itemsCompleted: fullAudit.itemsCompleted,
            progressPercentage: fullAudit.progressPercentage,
            items: auditItems,
          );
          
          fullAudits.add(auditWithItems);
        } catch (e) {
          // Dodaj audit bez szczegółów
          fullAudits.add(audits[i]);
        }
      }

      // Zaktualizuj progress na generowanie PDF
      if (mounted) {
        Navigator.pop(context);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Dialog(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 20),
                  Text('Generowanie PDF...'),
                ],
              ),
            ),
          ),
        );
      }

      // Generuj PDF dla każdego raportu
      await PdfService.exportMultipleAuditsToPdf(fullAudits, authorName: authorName);
      
      if (mounted) {
        // Zamknij dialog loading
        Navigator.pop(context);
        
        // Pokaż sukces
        _showSnackBar(
          'Pomyślnie wyeksportowano ${_getReportCountText(audits.length)} do PDF',
          backgroundColor: Colors.green,
        );
      }
      
    } catch (e) {
      if (mounted) {
        // Zamknij dialog loading jeśli jest otwarty
        Navigator.pop(context);
        
        // Pokaż błąd
        _showSnackBar(
          'Błąd podczas eksportu: $e',
          backgroundColor: Colors.red,
        );
      }
    } finally {
      // Reset selection mode after export
      setState(() {
        isSelectionMode = false;
        selectedAuditIds.clear();
      });
    }
  }

  void _downloadSingleReport(Audit audit) {
    Navigator.pop(context); // Close modal
    
    // Temporarily select this audit and export
    setState(() {
      isSelectionMode = true;
      selectedAuditIds = {audit.id};
    });
    
    _exportSelectedReports(context);
  }

  String _getReportCountText(int count) {
    if (count == 1) {
      return '1 raport';
    } else if (count >= 2 && count <= 4) {
      return '$count raporty';
    } else {
      return '$count raportów';
    }
  }
}
