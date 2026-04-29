import 'package:flutter/material.dart';
import '../main.dart';
import '../services/auth_service.dart';
import '../utils/ui_components.dart';
import '../utils/dialog_utils.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  
  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> {
  String selectedLanguage = 'Polski';
  bool notificationsEnabled = true;
  bool darkModeEnabled = false;

  final List<String> languages = ['Polski', 'English', 'Deutsch'];

  @override
  Widget build(BuildContext context) {
    // Check current theme
    darkModeEnabled = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).appBarTheme.foregroundColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Ustawienia',
          style: TextStyle(
            color: Theme.of(context).appBarTheme.foregroundColor,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Ustawienia aplikacji'),
            const SizedBox(height: 15),

            _buildLanguageSelector(),
            const SizedBox(height: 15),

            _buildDarkModeToggle(),
            const SizedBox(height: 15),

            _buildSwitchTile(
              icon: Icons.notifications,
              title: 'Powiadomienia',
              subtitle: 'Otrzymuj powiadomienia o audytach',
              value: notificationsEnabled,
              onChanged: (value) {
                setState(() {
                  notificationsEnabled = value;
                });
              },
            ),

            const SizedBox(height: 30),

            _buildSectionHeader('Konto'),
            const SizedBox(height: 15),

            _buildSettingsItem(
              icon: Icons.person,
              title: 'Profil użytkownika',
              subtitle: 'Edytuj informacje o profilu',
              onTap: () => Navigator.pushNamed(context, '/profile'),
            ),

            _buildSettingsItem(
              icon: Icons.security,
              title: 'Bezpieczeństwo',
              subtitle: 'Zmień hasło, 2FA',
              onTap: () => _showSecurityDialog(),
            ),

            _buildSettingsItem(
              icon: Icons.sync,
              title: 'Synchronizacja',
              subtitle: 'Ustawienia synchronizacji danych',
              onTap: () => _showSyncDialog(),
            ),

            const SizedBox(height: 30),

            _buildSectionHeader('Informacje'),
            const SizedBox(height: 15),

            _buildSettingsItem(
              icon: Icons.info,
              title: 'O aplikacji',
              subtitle: 'Wersja 1.0.0',
              onTap: () => _showAboutDialog(),
            ),

            _buildSettingsItem(
              icon: Icons.help,
              title: 'Pomoc i wsparcie',
              subtitle: 'FAQ, kontakt z pomocą techniczną',
              onTap: () => _showHelpDialog(),
            ),

            const SizedBox(height: 40),

            UIComponents.fullWidthButton(
              child: ElevatedButton(
                onPressed: () => _showLogoutDialog(),
                style: UIComponents.dangerButtonStyle,
                child: const Text(
                  'Wyloguj się',
                  style: TextStyle(
                    color: Colors.white,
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
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).textTheme.bodyLarge?.color,
      ),
    );
  }

  Widget _buildDarkModeToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]
            : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            darkModeEnabled ? Icons.dark_mode : Icons.light_mode,
            color: Colors.blue,
          ),
        ),
        title: const Text(
          'Tryb ciemny',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        trailing: Switch(
          value: darkModeEnabled,
          onChanged: (value) {
            // Actually change the theme!
            MyApp.of(context)?.changeTheme(
                value ? ThemeMode.dark : ThemeMode.light
            );
          },
          activeThumbColor: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]
            : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.language, color: Colors.blue),
        ),
        title: const Text('Język aplikacji', style: TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(selectedLanguage),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _showLanguageDialog(),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]
            : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.blue),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]
            : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.blue),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  // All the dialog methods remain the same...
  void _showLanguageDialog() {
    DialogUtils.showInfoDialog(
      context,
      title: 'Wybierz język',
      message: 'Funkcja zmiany języka będzie dostępna w przyszłych wersjach aplikacji.',
    );
  }

  void _showSecurityDialog() {
    DialogUtils.showInfoDialog(
      context,
      title: 'Bezpieczeństwo',
      message: 'Opcje bezpieczeństwa będą dostępne wkrótce.',
    );
  }

  void _showSyncDialog() {
    DialogUtils.showInfoDialog(
      context,
      title: 'Synchronizacja',
      message: 'Wszystkie dane są zsynchronizowane.',
    );
  }

  void _showAboutDialog() {
    DialogUtils.showInfoDialog(
      context,
      title: 'AudIT',
      message: 'Wersja 1.0.0\n© 2025 M.A., B.O, A.C',
    );
  }

  void _showHelpDialog() {
    DialogUtils.showInfoDialog(
      context,
      title: 'Pomoc',
      message: 'Email: support@audit.pl\nTelefon: +48 123 456 789',
    );
  }

  void _showLogoutDialog() async {
    final result = await DialogUtils.showConfirmDialog(
      context,
      title: 'Wylogowanie',
      message: 'Czy na pewno chcesz się wylogować?',
    );
    
    if (result == true) {
      await AuthService.logout();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }
}
