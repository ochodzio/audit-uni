import 'package:flutter/material.dart';

class ReportDetailScreen extends StatelessWidget {
  final Map<String, dynamic> report;

  const ReportDetailScreen({Key? key, required this.report}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final stats = report['statistics'];
    final auditInfo = report['audit_info'];
    final sectionsSum = List<Map<String, dynamic>>.from(report['sections_summary']);
    final detailedAnswers = List<Map<String, dynamic>>.from(report['detailed_answers']);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Szczegółowy Raport',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            _buildHeaderCard(auditInfo, stats),
            const SizedBox(height: 20),
            
            // Sections summary
            _buildSectionCard('Podsumowanie Sekcji', _buildSectionsSummary(sectionsSum)),
            const SizedBox(height: 20),
            
            // Detailed answers
            _buildSectionCard('Szczegółowe Odpowiedzi', _buildDetailedAnswers(detailedAnswers)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(Map<String, dynamic> auditInfo, Map<String, dynamic> stats) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              auditInfo['title'] ?? 'Audyt',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Lokalizacja: ${auditInfo['location'] ?? 'Nie podano'}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            
            // Progress bars
            _buildProgressBar(
              'Ukończenie',
              stats['completion_percentage'].toDouble(),
              Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildProgressBar(
              'Zgodność (% odpowiedzi "Tak")',
              stats['compliance_percentage'].toDouble(),
              _getComplianceColor(stats['compliance_percentage'].toDouble()),
            ),
            const SizedBox(height: 16),
            
            // Stats grid
            Row(
              children: [
                Expanded(child: _buildStatBox('Pytania', '${stats['total_questions']}', Colors.grey)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatBox('Tak', '${stats['yes_answers']}', Colors.green)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatBox('Nie', '${stats['no_answers']}', Colors.red)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar(String label, double percentage, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text('${percentage.toStringAsFixed(1)}%', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: percentage / 100,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }

  Widget _buildStatBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(String title, Widget content) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildSectionsSummary(List<Map<String, dynamic>> sections) {
    return Column(
      children: sections.map((section) {
        final completion = section['total_questions'] > 0 
            ? (section['answered_questions'] / section['total_questions'] * 100).round()
            : 0;
        final compliance = section['answered_questions'] > 0
            ? (section['yes_answers'] / section['answered_questions'] * 100).round()
            : 0;
            
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${section['section_number']}. ${section['title']}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Ukończenie: $completion%',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Zgodność: $compliance%',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tak: ${section['yes_answers']} | Nie: ${section['no_answers']}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDetailedAnswers(List<Map<String, dynamic>> answers) {
    if (answers.isEmpty) {
      return const Text('Brak odpowiedzi do wyświetlenia');
    }

    // Group answers by section
    Map<int, List<Map<String, dynamic>>> groupedAnswers = {};
    for (var answer in answers) {
      final sectionNum = answer['section_number'];
      if (!groupedAnswers.containsKey(sectionNum)) {
        groupedAnswers[sectionNum] = [];
      }
      groupedAnswers[sectionNum]!.add(answer);
    }

    return Column(
      children: groupedAnswers.keys.map((sectionNum) {
        final sectionAnswers = groupedAnswers[sectionNum]!;
        final sectionTitle = sectionAnswers.first['section_title'];
        
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$sectionNum. $sectionTitle',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              ...sectionAnswers.map((answer) => _buildAnswerItem(answer)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAnswerItem(Map<String, dynamic> answer) {
    final isYes = answer['answer'] == 'Tak';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isYes ? Colors.green[50] : Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isYes ? Colors.green[200]! : Colors.red[200]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isYes ? Icons.check_circle : Icons.cancel,
                color: isYes ? Colors.green : Colors.red,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  answer['question_text'],
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getComplianceColor(double percentage) {
    if (percentage >= 80) return Colors.green;
    if (percentage >= 60) return Colors.orange;
    return Colors.red;
  }
}
