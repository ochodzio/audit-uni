import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/audit.dart';
import 'api_service.dart';

class PdfService {
  static Future<void> exportAuditToPdf(Audit audit, {String? authorName}) async {
    try {
      final pdf = pw.Document();
      
      // Ładuj font z obsługą polskich znaków
      final font = await PdfGoogleFonts.notoSansRegular();
      final fontBold = await PdfGoogleFonts.notoSansBold();
      

      
      // Pobierz nazwy sekcji z API
      Map<String, String> sectionTitles = {};
      Map<String, int> sectionNumbers = {};
      try {
        final auditSections = await ApiService.getAuditSections(audit.id);
        for (var section in auditSections) {
          sectionTitles[section.id] = '${section.sectionNumber}. ${section.title}';
          sectionNumbers[section.id] = section.sectionNumber;
        }
      } catch (e) {
        // Fallback do numerów sekcji - błąd zostanie obsłużony gracefully
      }

      // Pogrupuj pytania według sekcji
      Map<String, List<AuditItem>> sections = {};
      if (audit.items != null && audit.items!.isNotEmpty) {
        // Limit maksymalnej liczby pytań (zabezpieczenie)
        const maxItems = 500;
        final itemsToProcess = audit.items!.length > maxItems 
            ? audit.items!.take(maxItems).toList() 
            : audit.items!;
            
        for (var item in itemsToProcess) {
          // Użyj nazwy sekcji z API lub fallback do ID
          String sectionName = sectionTitles[item.sectionId] ?? 'Sekcja ${item.sectionId}';
          if (!sections.containsKey(sectionName)) {
            sections[sectionName] = [];
          }
          sections[sectionName]!.add(item);
        }
        
        // Posortuj pytania w każdej sekcji według numeru
        sections.forEach((key, value) {
          value.sort((a, b) => a.questionNumber.compareTo(b.questionNumber));
        });
      }

      // Utwórz posortowaną listę sekcji według numeru sekcji
      final sortedSections = sections.entries.toList()
        ..sort((a, b) {
          // Znajdź pierwszy item w sekcji aby uzyskać sectionId
          final sectionIdA = sections[a.key]?.first.sectionId ?? '';
          final sectionIdB = sections[b.key]?.first.sectionId ?? '';
          final numberA = sectionNumbers[sectionIdA] ?? 999;
          final numberB = sectionNumbers[sectionIdB] ?? 999;
          return numberA.compareTo(numberB);
        });
      
      // Dodaj stronę do PDF
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          maxPages: 100, // Limit maksymalnej liczby stron
          build: (pw.Context context) {
            return [
              // Nagłówek raportu
              pw.Container(
                padding: const pw.EdgeInsets.only(bottom: 20),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'RAPORT AUDYTU',
                      style: pw.TextStyle(
                        font: fontBold,
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Container(
                      height: 2,
                      color: PdfColors.blue,
                      width: double.infinity,
                    ),
                  ],
                ),
              ),
                
              // Informacje podstawowe
              pw.Container(
                padding: const pw.EdgeInsets.only(bottom: 20),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'INFORMACJE PODSTAWOWE',
                      style: pw.TextStyle(
                        font: fontBold,
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    _buildInfoRow('Tytuł:', audit.title, font),
                    _buildInfoRow('Lokalizacja:', audit.location ?? 'Nie podano', font),
                    _buildInfoRow('Data rozpoczęcia:', _formatDate(audit.startedAt), font),
                    _buildInfoRow('Data zakończenia:', _formatDate(audit.finishedAt), font),
                    _buildInfoRow('Postęp:', _calculateProgress(audit), font),
                    _buildInfoRow('Zgodność:', _calculateCompliance(audit), font),
                    _buildInfoRow('Elementy:', _calculateElements(audit), font),
                    if (authorName != null)
                      _buildInfoRow('Wygenerowany przez:', authorName, font),
                  ],
                ),
              ),
                
              // Sekcje audytu
              if (sections.isNotEmpty) ...[
                pw.Text(
                  'ELEMENTY AUDYTU',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue,
                  ),
                ),
                pw.SizedBox(height: 20),
                
                // Każda sekcja jako osobny rozdział
                ...sortedSections.asMap().entries.map((entry) {
                  final index = entry.key;
                  final section = entry.value;
                  return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Separator między sekcjami
                    if (index > 0) ...[
                      pw.SizedBox(height: 30),
                      pw.Container(
                        height: 1,
                        color: PdfColors.grey400,
                        width: double.infinity,
                      ),
                      pw.SizedBox(height: 20),
                    ],
                    
                    // Nagłówek sekcji
                    pw.Container(
                      padding: const pw.EdgeInsets.all(15),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.blue50,
                        border: pw.Border.all(color: PdfColors.blue200),
                        borderRadius: pw.BorderRadius.circular(5),
                      ),
                      child: pw.Row(
                        children: [
                          pw.Text(
                            section.key.toUpperCase(),
                            style: pw.TextStyle(
                              font: fontBold,
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blue800,
                            ),
                          ),
                          pw.Spacer(),
                          pw.Text(
                            '(${section.value.length} pytań)',
                            style: pw.TextStyle(
                              font: font,
                              fontSize: 12,
                              color: PdfColors.blue600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 15),
                    
                    // Tabela z pytaniami dla tej sekcji (z limitami)
                    ..._buildSectionTables(section.value, font, fontBold),
                  ],
                );
                }),
              ],
                
              // Stopka
              pw.Container(
                padding: const pw.EdgeInsets.only(top: 20),
                child: pw.Column(
                  children: [
                    pw.Container(
                      height: 1,
                      color: PdfColors.grey300,
                      width: double.infinity,
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Raport wygenerowany: ${_formatDateTime(DateTime.now())}',
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 10,
                        color: PdfColors.grey600,
                      ),
                    ),
                  ],
                ),
              ),
            ];
          },
        ),
      );
      
      // Zapisz PDF
      await _savePdf(pdf, 'Raport_${audit.title}_${DateTime.now().millisecondsSinceEpoch}.pdf');
      
    } catch (e) {
      throw Exception('Błąd podczas generowania PDF: $e');
    }
  }

  static Future<void> exportMultipleAuditsToPdf(List<Audit> audits, {String? authorName}) async {
    for (int i = 0; i < audits.length; i++) {
      final audit = audits[i];
      await exportAuditToPdf(audit, authorName: authorName);
      
      // Krótka pauza między generowaniem plików
      if (i < audits.length - 1) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }
  }

  static Future<void> _savePdf(pw.Document pdf, String fileName) async {
    try {
      Directory? directory;
      
      // Sprawdź uprawnienia do zapisu
      if (Platform.isAndroid) {
        var status = await Permission.storage.request();
        if (!status.isGranted) {
          // Jeśli brak uprawnień, użyj domyślnego katalogu
          directory = await getApplicationDocumentsDirectory();
        } else {
          // Spróbuj użyć katalogu Downloads
          directory = Directory('/storage/emulated/0/Download');
          if (!await directory.exists()) {
            directory = await getExternalStorageDirectory();
          }
        }
      } else {
        // Na innych platformach użyj domyślnego katalogu
        directory = await getApplicationDocumentsDirectory();
      }
      
      final file = File('${directory!.path}/$fileName');
      final pdfBytes = await pdf.save();
      await file.writeAsBytes(pdfBytes);
      
      // Pokaż użytkownikowi gdzie został zapisany plik i pozwól go udostępnić
      await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
      
    } catch (e) {
      throw Exception('Błąd podczas zapisywania PDF: $e');
    }
  }

  static pw.Widget _buildInfoRow(String label, String value, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 120,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                font: font,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(font: font),
            ),
          ),
        ],
      ),
    );
  }

  static List<pw.Widget> _buildSectionTables(List<AuditItem> items, pw.Font font, pw.Font fontBold) {
    const int itemsPerTable = 15; // Maksymalnie 15 pytań na tabelę
    List<pw.Widget> tables = [];
    
    for (int i = 0; i < items.length; i += itemsPerTable) {
      int endIndex = (i + itemsPerTable < items.length) ? i + itemsPerTable : items.length;
      List<AuditItem> tableItems = items.sublist(i, endIndex);
      
      tables.add(
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 1),
          columnWidths: {
            0: const pw.FixedColumnWidth(40),
            1: const pw.FlexColumnWidth(4),
            2: const pw.FixedColumnWidth(80),
            3: const pw.FixedColumnWidth(80),
            4: const pw.FlexColumnWidth(3),
          },
          children: [
            // Nagłówek tabeli (tylko dla pierwszej tabeli w sekcji)
            if (i == 0)
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _buildTableCell('Nr', fontBold, isHeader: true),
                  _buildTableCell('Pytanie', fontBold, isHeader: true),
                  _buildTableCell('Odpowiedz', fontBold, isHeader: true),
                  _buildTableCell('Zgodnosc', fontBold, isHeader: true),
                  _buildTableCell('Komentarz', fontBold, isHeader: true),
                ],
              ),
            // Wiersze z danymi
            ...tableItems.asMap().entries.map((entry) {
              int localIndex = entry.key;
              AuditItem item = entry.value;
              bool isEven = (i + localIndex) % 2 == 0;
              
              return pw.TableRow(
                decoration: pw.BoxDecoration(
                  color: isEven ? PdfColors.grey50 : PdfColors.white,
                ),
                children: [
                  _buildTableCell(item.questionNumber.toString(), font, centerAlign: true),
                  _buildTableCell(_truncateText(item.questionText, 100), font),
                  _buildTableCell(_getAnswerText(item.answer), font, 
                      centerAlign: true,
                      textColor: _getAnswerColor(item.answer)),
                  _buildTableCell(_getComplianceText(item.isCompliant), font, 
                      centerAlign: true, 
                      textColor: _getComplianceColor(item.isCompliant)),
                  _buildTableCell(_truncateText(item.comments ?? '-', 80), font),
                ],
              );
            }),
          ],
        ),
      );
      
      // Dodaj odstęp między tabelami (jeśli nie jest to ostatnia)
      if (endIndex < items.length) {
        tables.add(pw.SizedBox(height: 20));
      }
    }
    
    return tables;
  }

  static pw.Widget _buildTableCell(String text, pw.Font font, {
    bool isHeader = false, 
    bool centerAlign = false,
    PdfColor? textColor
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        textAlign: centerAlign ? pw.TextAlign.center : pw.TextAlign.left,
        style: pw.TextStyle(
          font: font,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          fontSize: isHeader ? 11 : 10,
          color: textColor,
        ),
      ),
    );
  }

  static String _getAnswerText(String? answer) {
    if (answer == null || answer.isEmpty) return 'Brak odpowiedzi';
    
    // Konwersja odpowiedzi na polskie TAK/NIE
    switch (answer.toLowerCase()) {
      case 'yes':
      case 'tak':
      case 'true':
        return 'TAK';
      case 'no':
      case 'nie':
      case 'false':
        return 'NIE';
      default:
        return answer;
    }
  }

  static PdfColor _getAnswerColor(String? answer) {
    if (answer == null || answer.isEmpty) return PdfColors.grey600;
    
    switch (answer.toLowerCase()) {
      case 'yes':
      case 'tak':
      case 'true':
        return PdfColors.green700;
      case 'no':
      case 'nie':
      case 'false':
        return PdfColors.red700;
      default:
        return PdfColors.black;
    }
  }

  static String _getComplianceText(bool? isCompliant) {
    if (isCompliant == null) return 'Brak oceny';
    return isCompliant ? 'Zgodne' : 'Niezgodne';
  }

  static PdfColor _getComplianceColor(bool? isCompliant) {
    if (isCompliant == null) return PdfColors.grey600;
    return isCompliant ? PdfColors.green700 : PdfColors.red700;
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  static String _formatDateTime(DateTime date) {
    return '${_formatDate(date)} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  static String _truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  static String _calculateProgress(Audit audit) {
    if (audit.items == null || audit.items!.isEmpty) {
      return '${audit.progressPercentage.toStringAsFixed(1)}%';
    }
    
    final answered = audit.items!.where((item) => 
      item.answer != null && item.answer!.isNotEmpty).length;
    final total = audit.items!.length;
    final progress = total > 0 ? (answered / total) * 100 : 0.0;
    
    return '${progress.toStringAsFixed(1)}%';
  }

  static String _calculateElements(Audit audit) {
    if (audit.items == null || audit.items!.isEmpty) {
      return '${audit.itemsCompleted}/${audit.itemsCount}';
    }
    
    final answered = audit.items!.where((item) => 
      item.answer != null && item.answer!.isNotEmpty).length;
    final total = audit.items!.length;
    
    return '$answered/$total';
  }

  static String _calculateCompliance(Audit audit) {
    if (audit.items == null || audit.items!.isEmpty) {
      return 'Brak danych';
    }
    
    final answeredItems = audit.items!.where((item) => 
      item.answer != null && item.answer!.isNotEmpty).toList();
    
    if (answeredItems.isEmpty) {
      return 'Brak odpowiedzi';
    }
    
    final compliantItems = answeredItems.where((item) => 
      item.isCompliant == true).length;
    final compliance = (compliantItems / answeredItems.length) * 100;
    
    return '${compliance.toStringAsFixed(1)}%';
  }
}
