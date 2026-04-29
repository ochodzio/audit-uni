import 'package:flutter/material.dart';

/// Utility klasa dla wspólnych komponentów UI
class UIComponents {
  
  // Wspólne style dla przycisków
  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: Colors.blue,
    padding: const EdgeInsets.symmetric(vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  );
  
  static ButtonStyle successButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: Colors.green,
    padding: const EdgeInsets.symmetric(vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  );
  
  static ButtonStyle dangerButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: Colors.red,
    padding: const EdgeInsets.symmetric(vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  );
  
  static ButtonStyle secondaryButtonStyle = TextButton.styleFrom(
    padding: const EdgeInsets.symmetric(vertical: 12),
  );
  
  // Wspólne style dla tekstu przycisków
  static TextStyle primaryButtonTextStyle = const TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.w600,
  );
  
  static TextStyle secondaryButtonTextStyle = TextStyle(
    color: Colors.grey[600],
  );
  
  // Wspólne style dla InputDecoration
  static InputDecoration inputDecoration({
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
      prefixIcon: Icon(prefixIcon, color: Colors.grey[600]),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
  
  // Wspólne style dla AlertDialog
  static RoundedRectangleBorder dialogShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(15),
  );
  
  static TextStyle dialogTitleStyle = const TextStyle(
    fontWeight: FontWeight.bold,
    color: Colors.black,
    fontSize: 18,
  );
  
  static TextStyle dialogContentStyle = TextStyle(
    color: Colors.grey[600],
  );
  
  // Wspólny widget dla action row w dialogach
  static Widget dialogActionRow({
    required VoidCallback onCancel,
    required VoidCallback onConfirm,
    String cancelText = 'Anuluj',
    String confirmText = 'Zapisz',
    bool isDangerous = false,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: onCancel,
              style: secondaryButtonStyle,
              child: Text(cancelText, style: secondaryButtonTextStyle),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: onConfirm,
              style: isDangerous ? dangerButtonStyle : primaryButtonStyle,
              child: Text(confirmText, style: primaryButtonTextStyle),
            ),
          ),
        ],
      ),
    );
  }
  
  // Wspólny profil edit dialog
  static Future<void> showProfileEditDialog({
    required BuildContext context,
    required String title,
    required String labelText,
    required String initialValue,
    required Future<void> Function(String value) onSave,
    TextInputType keyboardType = TextInputType.text,
  }) async {
    final TextEditingController controller = TextEditingController(text: initialValue);
    
    return showDialog(
      context: context,
      builder: (context) => Theme(
        data: ThemeData.light(),
        child: AlertDialog(
          backgroundColor: Colors.white,
          shape: dialogShape,
          title: Text(title, style: dialogTitleStyle),
          content: TextField(
            controller: controller,
            decoration: inputDecoration(
              hint: labelText,
              prefixIcon: Icons.edit,
            ),
            keyboardType: keyboardType,
          ),
          actions: [
            dialogActionRow(
              onCancel: () => Navigator.pop(context),
              onConfirm: () async {
                Navigator.pop(context);
                await onSave(controller.text.trim());
              },
            ),
          ],
        ),
      ),
    );
  }

  // Full-width container wrapper
  static Widget fullWidthContainer({
    required Widget child,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      margin: margin,
      child: child,
    );
  }

  // Full-width button wrapper
  static Widget fullWidthButton({
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: child,
    );
  }

  // Loading widgets - standaryzowane komponenty ładowania
  static Widget loadingCenter() {
    return const Center(child: CircularProgressIndicator());
  }

  static Widget loadingDialog(String text) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 20),
            Text(text),
          ],
        ),
      ),
    );
  }

  // Context helper methods - bezpieczne metody dla BuildContext
  static void showSnackBar(
    BuildContext context,
    String message, {
    Color? backgroundColor,
  }) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
        ),
      );
    }
  }

  static void popContext(BuildContext context) {
    if (context.mounted) {
      Navigator.pop(context);
    }
  }
}
