import 'package:flutter/material.dart';
import '../models/audit.dart';
import '../models/audit_section.dart';
import '../services/api_service.dart';
import '../utils/ui_components.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class SectionDetailScreen extends StatefulWidget {
  final Audit audit;
  final AuditSection section;

  const SectionDetailScreen({
    Key? key,
    required this.audit,
    required this.section,
  }) : super(key: key);

  @override
  SectionDetailScreenState createState() => SectionDetailScreenState();
}

class SectionDetailScreenState extends State<SectionDetailScreen> {
  final TextEditingController _answerController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();
  
  List<AuditItem> sectionItems = [];
  int currentQuestionIndex = 0;
  bool isLoading = true;
  bool isUploadingFile = false;
  List<Map<String, dynamic>> attachments = [];
  bool isLoadingAttachments = false;
  final ImagePicker _imagePicker = ImagePicker();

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

  void _hideCurrentSnackBar() {
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
  }

  void _popContext() {
    if (mounted) {
      Navigator.pop(context);
    }
  }
  
  @override
  void initState() {
    super.initState();
    _loadSectionItems();
  }

  Future<void> _loadSectionItems() async {
    try {
      final allItems = await ApiService.getAuditItems(widget.audit.id);
      final filteredItems = allItems.where((item) => item.sectionId == widget.section.id).toList();
      filteredItems.sort((a, b) => a.questionNumber.compareTo(b.questionNumber));
      
      setState(() {
        sectionItems = filteredItems;
        isLoading = false;
      });
      
      if (sectionItems.isNotEmpty) {
        _loadCurrentQuestionData();
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showSnackBar('Błąd ładowania pytań: $e');
    }
  }

  void _loadCurrentQuestionData() {
    if (sectionItems.isNotEmpty && currentQuestionIndex < sectionItems.length) {
      final currentItem = sectionItems[currentQuestionIndex];
      _answerController.text = currentItem.answer ?? '';
      _commentController.text = currentItem.comments ?? '';
      _loadAttachments();
    }
  }

  Future<void> _loadAttachments() async {
    if (currentQuestionIndex >= sectionItems.length) return;
    
    setState(() {
      isLoadingAttachments = true;
    });
    
    try {
      final currentItem = sectionItems[currentQuestionIndex];
      final fetchedAttachments = await ApiService.getItemAttachments(currentItem.id);
      setState(() {
        attachments = fetchedAttachments;
        isLoadingAttachments = false;
      });
    } catch (e) {
      setState(() {
        isLoadingAttachments = false;
      });
      if (mounted) {
        _showSnackBar('Błąd ładowania załączników: $e');
      }
    }
  }

  Future<void> _downloadAttachment(String attachmentId, String filename) async {
    try {
      await ApiService.downloadAttachment(attachmentId);
      if (mounted) {
        _showSnackBar('Pobrano plik: $filename');
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Błąd pobierania pliku: $e');
      }
    }
  }

  IconData _getFileIcon(String filename) {
    final extension = filename.toLowerCase().split('.').last;
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return Icons.image;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'txt':
        return Icons.text_snippet;
      default:
        return Icons.insert_drive_file;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  AuditItem? get currentItem {
    if (sectionItems.isEmpty || currentQuestionIndex >= sectionItems.length) return null;
    return sectionItems[currentQuestionIndex];
  }
  
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => _popContext(),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (sectionItems.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => _popContext(),
          ),
        ),
        body: Center(
          child: Text(
            'Brak pytań w tej sekcji',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _popContext(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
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
                    Icon(Icons.assessment, color: Colors.white),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'ISO 27001 Audyt',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  widget.audit.title,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Rozdział ${widget.section.sectionNumber} - ${widget.section.title}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  // Section indicator with blue bar
                  Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        left: BorderSide(color: Colors.blue, width: 4),
                      ),
                    ),
                    padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${currentItem?.questionNumber}. ${widget.section.title}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentItem?.questionText ?? 'Brak pytania',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Yes/No answer buttons for yes_no questions
                  if (currentItem?.answerType == 'yes_no') ...[
                    const Text(
                      'Odpowiedź',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _answerController.text = 'Tak';
                              });
                            },
                            style: _answerController.text == 'Tak' 
                              ? UIComponents.successButtonStyle 
                              : UIComponents.primaryButtonStyle.copyWith(
                                  backgroundColor: WidgetStateProperty.all(Colors.grey[300]),
                                ),
                            child: Text(
                              'TAK',
                              style: TextStyle(
                                color: _answerController.text == 'Tak' ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _answerController.text = 'Nie';
                              });
                            },
                            style: _answerController.text == 'Nie' 
                              ? UIComponents.dangerButtonStyle 
                              : UIComponents.primaryButtonStyle.copyWith(
                                  backgroundColor: WidgetStateProperty.all(Colors.grey[300]),
                                ),
                            child: Text(
                              'NIE',
                              style: TextStyle(
                                color: _answerController.text == 'Nie' ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Answer input area
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _commentController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Wprowadź swój komentarz',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // File attachment actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _takePhoto,
                          icon: const Icon(Icons.camera_alt, size: 20),
                          label: const Text('Zrób zdjęcie'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            side: const BorderSide(color: Colors.blue),
                            foregroundColor: Colors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isUploadingFile ? null : _addAttachment,
                          icon: isUploadingFile 
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.attach_file, size: 20),
                          label: Text(isUploadingFile ? 'Przesyłanie...' : 'Dodaj plik'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            side: BorderSide(color: isUploadingFile ? Colors.grey : Colors.blue),
                            foregroundColor: isUploadingFile ? Colors.grey : Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Lista załączników
                  if (attachments.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(8),
                                topRight: Radius.circular(8),
                              ),
                            ),
                            child: Text(
                              'Załączniki (${attachments.length})',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          if (isLoadingAttachments)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else
                            ...attachments.map((attachment) => ListTile(
                              dense: true,
                              leading: Icon(
                                _getFileIcon(attachment['filename'] ?? ''),
                                color: Colors.blue,
                              ),
                              title: Text(
                                attachment['filename'] ?? 'Nieznany plik',
                                style: const TextStyle(fontSize: 14),
                              ),
                              subtitle: Text(
                                _formatFileSize(attachment['size_bytes'] ?? 0),
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.download, size: 20),
                                onPressed: () => _downloadAttachment(
                                  attachment['id'],
                                  attachment['filename'] ?? 'plik',
                                ),
                              ),
                            )),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 40),

                  // Answer buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _answerQuestion('poprzedni'),
                          style: UIComponents.primaryButtonStyle.copyWith(
                            backgroundColor: WidgetStateProperty.all(Colors.lightBlue[200]),
                            padding: WidgetStateProperty.all(const EdgeInsets.symmetric(vertical: 16)),
                          ),
                          child: const Text(
                            'Poprzedni punkt',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _answerQuestion('następny'),
                          style: UIComponents.primaryButtonStyle.copyWith(
                            backgroundColor: WidgetStateProperty.all(Colors.lightBlue[200]),
                            padding: WidgetStateProperty.all(const EdgeInsets.symmetric(vertical: 16)),
                          ),
                          child: const Text(
                            'Następny punkt',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Save button
                  UIComponents.fullWidthButton(
                    child: ElevatedButton(
                      onPressed: _saveProgress,
                      style: UIComponents.primaryButtonStyle.copyWith(
                        backgroundColor: WidgetStateProperty.all(Colors.lightBlue[200]),
                        padding: WidgetStateProperty.all(const EdgeInsets.symmetric(vertical: 16)),
                      ),
                      child: const Text(
                        'Zapisz',
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _takePhoto() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85, // Kompresja żeby zmniejszyć rozmiar
        maxWidth: 1920,
        maxHeight: 1920,
      );
      
      if (image != null) {
        await _uploadPhotoAsAttachment(image);
      }
    } catch (e) {
      _showSnackBar('Błąd aparatu: $e');
    }
  }

  void _addAttachment() async {
    if (isUploadingFile) return; // Prevent multiple simultaneous uploads
    
    try {
      // Show file picker - only images and PDFs
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          isUploadingFile = true;
        });

        PlatformFile file = result.files.first;
        
        // Check file extension
        final allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
        final extension = file.extension?.toLowerCase();
        
        if (extension == null || !allowedExtensions.contains(extension)) {
          _showSnackBar('Obsługiwane formaty: obrazy (JPG, PNG, GIF, BMP, WEBP) i pliki PDF', backgroundColor: Colors.red);
          setState(() {
            isUploadingFile = false;
          });
          return;
        }
        
        // Check file size (limit to 10MB)
        if (file.size > 10 * 1024 * 1024) {
          _showSnackBar('Plik jest za duży (maksymalnie 10MB)', backgroundColor: Colors.red);
          setState(() {
            isUploadingFile = false;
          });
          return;
        }

        // Show uploading progress
        _showSnackBar('Przesyłanie pliku ${file.name}...', backgroundColor: Colors.blue);
        
        // Create File object from PlatformFile
        File fileToUpload = File(file.path!);
        final currentItem = sectionItems[currentQuestionIndex];
        
        // Upload file to server
        await ApiService.uploadAttachment(currentItem.id, fileToUpload);
        
        // Refresh attachments list
        await _loadAttachments();
        
        // Show success message
        _hideCurrentSnackBar();
        _showSnackBar('Plik ${file.name} został przesłany pomyślnie', backgroundColor: Colors.green);
      }
    } catch (e) {
      _hideCurrentSnackBar();
      
      // Show user-friendly error message based on error type
      String errorMessage = 'Błąd przesyłania pliku';
      if (e.toString().contains('413')) {
        errorMessage = 'Plik jest za duży (maksymalnie 10MB)';
      } else if (e.toString().contains('415')) {
        errorMessage = 'Nieobsługiwany format pliku';
      } else if (e.toString().contains('404')) {
        errorMessage = 'Nie znaleziono pytania w audycie';
      } else if (e.toString().contains('401')) {
        errorMessage = 'Brak autoryzacji - zaloguj się ponownie';
      } else {
        errorMessage = 'Błąd przesyłania: ${e.toString().split(':').last.trim()}';
      }
      
      _showSnackBar(errorMessage, backgroundColor: Colors.red);
    } finally {
      setState(() {
        isUploadingFile = false;
      });
    }
  }

  Future<void> _uploadPhotoAsAttachment(XFile image) async {
    if (isUploadingFile) return;
    
    try {
      setState(() {
        isUploadingFile = true;
      });

      final currentItem = sectionItems[currentQuestionIndex];
      
      // Show uploading snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 2,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(child: Text('Przesyłanie zdjęcia...')),
              ],
            ),
            duration: Duration(seconds: 30),
          ),
        );
      }

      // Upload photo
      File photoFile = File(image.path);
      await ApiService.uploadAttachment(currentItem.id, photoFile);
      
      // Refresh attachments list
      await _loadAttachments();
      
      // Show success message
      _hideCurrentSnackBar();
      _showSnackBar('Zdjęcie zostało dodane pomyślnie', backgroundColor: Colors.green);
      
    } catch (e) {
      _hideCurrentSnackBar();
      _showSnackBar('Błąd przesyłania zdjęcia: $e');
    } finally {
      setState(() {
        isUploadingFile = false;
      });
    }
  }

  void _answerQuestion(String direction) async {
    // Save current answer first
    if (currentItem != null) {
      await _saveCurrentAnswer();
    }
    
    if (direction == 'następny' && currentQuestionIndex < sectionItems.length - 1) {
      setState(() {
        currentQuestionIndex++;
        _loadCurrentQuestionData();
      });
    } else if (direction == 'następny' && currentQuestionIndex >= sectionItems.length - 1) {
      // This is the last question - save section progress and check completion
      try {
        // Check if section is completed (all questions answered)
        // Note: _saveCurrentAnswer() already updated the local sectionItems
        final answeredQuestions = sectionItems.where((item) => 
          item.answer != null && item.answer!.isNotEmpty).length;
        final isCompleted = answeredQuestions == sectionItems.length; // 100% completion required
        
        await ApiService.updateAuditSection(
          auditId: widget.audit.id,
          sectionId: widget.section.id,
          isCompleted: isCompleted,
        );

        if (isCompleted) {
          _showSnackBar('Sekcja ukończona — wracam do listy', backgroundColor: Colors.green);
        } else {
          _showSnackBar('To było ostatnie pytanie w tej sekcji — wracam do listy', backgroundColor: Colors.blue);
        }
        
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            _popContext();
          }
        });
      } catch (e) {
        _showSnackBar('Błąd zapisywania: $e');
        // Still go back even if save failed
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            _popContext();
          }
        });
      }
    } else if (direction == 'poprzedni' && currentQuestionIndex > 0) {
      setState(() {
        currentQuestionIndex--;
        _loadCurrentQuestionData();
      });
    } else if (direction == 'poprzedni' && currentQuestionIndex <= 0) {
      // If this is the first question, show message
      _showSnackBar('To już pierwsze pytanie');
    }
  }

  Future<void> _saveCurrentAnswer() async {
    if (currentItem != null) {
      try {
        await ApiService.updateAuditItem(
          widget.audit.id,
          currentItem!.id,
          answer: _answerController.text,
          comments: _commentController.text,
          isCompliant: _answerController.text.toLowerCase() == 'tak',
        );
        
        // Update local sectionItems list after successful API call
        final updatedItem = AuditItem(
          id: currentItem!.id,
          auditId: currentItem!.auditId,
          sectionId: currentItem!.sectionId,
          questionNumber: currentItem!.questionNumber,
          questionText: currentItem!.questionText,
          answer: _answerController.text,
          answerType: currentItem!.answerType,
          comments: _commentController.text,
          isCompliant: _answerController.text.toLowerCase() == 'tak',
          attachments: currentItem!.attachments,
        );
        sectionItems[currentQuestionIndex] = updatedItem;
      } catch (e) {
        // Handle error silently
      }
    }
  }

  void _saveProgress() async {
    try {
      // Save current answer
      await _saveCurrentAnswer();
      
      // Check if section is completed (all questions answered)
      final answeredQuestions = sectionItems.where((item) => 
        item.answer != null && item.answer!.isNotEmpty).length;
      final isCompleted = answeredQuestions == sectionItems.length; // 100% completion required
      
      await ApiService.updateAuditSection(
        auditId: widget.audit.id,
        sectionId: widget.section.id,
        isCompleted: isCompleted,
      );

      if (isCompleted) {
        _showSnackBar('Sekcja ukończona — wracam do listy', backgroundColor: Colors.green);
        // Give user a brief moment to read the message, then go back
        Future.delayed(const Duration(milliseconds: 650), () {
          _popContext();
        });
      } else {
        _showSnackBar('Postęp zapisany');
      }
    } catch (e) {
      _showSnackBar('Błąd zapisywania: $e');
    }
  }
}


