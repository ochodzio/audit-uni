import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/ui_components.dart';
import '../utils/dialog_utils.dart';

class NewAuditScreen extends StatefulWidget {
  const NewAuditScreen({super.key});
  
  @override
  NewAuditScreenState createState() => NewAuditScreenState();
}

class NewAuditScreenState extends State<NewAuditScreen> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();

  String selectedStandard = 'ISO 27001';
  DateTime selectedDate = DateTime.now();

  final List<String> auditStandards = [
    'ISO 27001',
    'ISO 9001',
    'ISO 14001',
    'GDPR Compliance',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Nowy Audyt',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Audit Standard Selection
              const Text(
                'Wybierz standard audytu',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 15),

              // Standards Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 3,
                ),
                itemCount: auditStandards.length,
                itemBuilder: (context, index) {
                  final standard = auditStandards[index];
                  final isSelected = selectedStandard == standard;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedStandard = standard;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? Colors.blue : Colors.grey[300]!,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          standard,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 30),

              // Audit Title
              _buildInputField(
                label: 'Tytuł audytu',
                controller: _titleController,
                hint: 'np. Quarterly Security Audit',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Proszę podać tytuł audytu';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Location
              _buildInputField(
                label: 'Lokalizacja',
                controller: _locationController,
                hint: 'np. HQ Warsaw',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Proszę podać lokalizację';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Date Picker
              _buildDatePicker(),

              const SizedBox(height: 40),

              // Create Button
              UIComponents.fullWidthButton(
                child: ElevatedButton(
                  onPressed: _createAudit,
                  style: UIComponents.primaryButtonStyle,
                  child: const Text(
                    'Utwórz Audyt',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          decoration: UIComponents.inputDecoration(
            hint: hint,
            prefixIcon: Icons.edit,
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Data rozpoczęcia',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (picked != null && picked != selectedDate) {
              setState(() {
                selectedDate = picked;
              });
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, color: Colors.grey[600], size: 20),
                const SizedBox(width: 10),
                Text(
                  '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _createAudit() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });
      
      try {
        String? templateId;
        
        // Get template ID for ISO 27001
        if (selectedStandard == 'ISO 27001') {
          templateId = await ApiService.getISO27001TemplateId();

        }
        
        final auditId = await ApiService.createAudit(
          title: _titleController.text,
          location: _locationController.text,
          startedAt: DateTime.now(),
          finishedAt: selectedDate.isAfter(DateTime.now()) ? selectedDate : DateTime.now().add(const Duration(days: 1)),
          templateAuditId: templateId,
        );

        
        // If we have a template, copy sections and items
        if (templateId != null && selectedStandard == 'ISO 27001') {

          await _copyTemplateData(templateId, auditId);
        } else {

        }
        
        if (mounted) {
          DialogUtils.showSuccessDialog(
            context,
            title: 'Sukces!',
            message: 'Audyt "${_titleController.text}" został utworzony z szablonem $selectedStandard.',
            onPressed: () {
              Navigator.of(context).pop(); // Go back to dashboard
            },
          );
        }
      } catch (e) {
        if (mounted) {
          DialogUtils.showErrorDialog(
            context,
            title: 'Błąd',
            message: 'Nie udało się utworzyć audytu: ${e.toString()}',
          );
        }
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _copyTemplateData(String templateId, String newAuditId) async {
    try {

      
      // Get template sections using template-specific endpoint
      final templateSections = await ApiService.getTemplateSections(templateId);

      
      // Create mapping of old section ID to new section ID
      Map<String, String> sectionIdMapping = {};
      
      // Copy sections
      for (final section in templateSections) {

        final newSectionId = await ApiService.createAuditSection(
          auditId: newAuditId,
          sectionNumber: section.sectionNumber,
          title: section.title,
          description: section.description,
        );
        sectionIdMapping[section.id] = newSectionId;

      }
      
      // Get template items using template-specific endpoint
      final templateItems = await ApiService.getTemplateItems(templateId);

      
      // Copy items with new section IDs
      for (final item in templateItems) {
        final newSectionId = sectionIdMapping[item.sectionId];
        if (newSectionId != null) {

          await ApiService.createAuditItem(
            newAuditId,
            sectionId: newSectionId,
            questionNumber: item.questionNumber,
            questionText: item.questionText,
            answerType: item.answerType,
          );
        } else {

        }
      }

    } catch (e) {

      // Don't throw - the audit was created successfully even if template copy failed
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    super.dispose();
  }
}
