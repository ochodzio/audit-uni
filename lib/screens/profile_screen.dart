import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../main.dart';
import '../models/user.dart';
import '../utils/dialog_utils.dart';
import '../utils/ui_components.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  
  @override
  ProfileScreenState createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  User? currentUser;
  bool isLoading = true;

  // Helper methods moved to UIComponents

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final user = await AuthService.getUserProfile();
      setState(() {
        currentUser = user;
        isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        DialogUtils.showErrorDialog(
          context,
          title: 'Błąd',
          message: 'Nie udało się załadować profilu: $e',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Theme.of(context).appBarTheme.foregroundColor),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: UIComponents.loadingCenter(),
      );
    }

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
          currentUser?.fullName ?? 'Profil',
          style: TextStyle(
            fontSize: 18,
            color: Theme.of(context).appBarTheme.foregroundColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
                  // Profile Avatar
                  GestureDetector(
                    onTap: () {
                      _showChangePhotoDialog();
                    },
                    child: Stack(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(40),
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 50,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 25,
                            height: 25,
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Personal Information Section
                  _buildSectionHeader('Informacje osobiste'),
                  const SizedBox(height: 15),

                  _buildProfileMenuItem(
                    icon: Icons.person,
                    title: 'Imię i nazwisko',
                    subtitle: currentUser?.fullName ?? 'Nie podano',
                    onTap: () {
                      _showEditNameDialog();
                    },
                  ),
                  _buildProfileMenuItem(
                    icon: Icons.email,
                    title: 'Email',
                    subtitle: currentUser?.email ?? 'Nie podano',
                    onTap: () {
                      _showEditEmailDialog();
                    },
                  ),
                  _buildProfileMenuItem(
                    icon: Icons.phone,
                    title: 'Telefon',
                    subtitle: currentUser?.phone ?? 'Nie podano',
                    onTap: () {
                      _showEditPhoneDialog();
                    },
                  ),
                  _buildProfileMenuItem(
                    icon: Icons.business,
                    title: 'Firma',
                    subtitle: currentUser?.company ?? 'Nie podano',
                    onTap: () {
                      _showEditCompanyDialog();
                    },
                  ),
                  _buildProfileMenuItem(
                    icon: Icons.work,
                    title: 'Stanowisko',
                    subtitle: currentUser?.position ?? 'Nie podano',
                    onTap: () {
                      _showEditPositionDialog();
                    },
                  ),

                  const SizedBox(height: 30),

                  // Account & Security Section
                  _buildSectionHeader('Konto i bezpieczeństwo'),
                  const SizedBox(height: 15),

                  _buildProfileMenuItem(
                    icon: Icons.attachment,
                    title: 'Załączniki',
                    subtitle: 'Zarządzaj załącznikami',
                    onTap: () {
                      _showAttachmentsDialog();
                    },
                  ),
                  _buildProfileMenuItem(
                    icon: Icons.lock,
                    title: 'Zmień hasło',
                    subtitle: 'Zaktualizuj swoje hasło',
                    onTap: () {
                      _showChangePasswordDialog();
                    },
                  ),

                  const SizedBox(height: 20),

                  // Logout Button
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

  Widget _buildProfileMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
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
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  void _showEditNameDialog() async {
    final result = await DialogUtils.showEditDialog(
      context,
      title: 'Edytuj imię i nazwisko',
      fields: [
        DialogTextField(
          key: 'firstName',
          label: 'Imię',
          initialValue: currentUser?.firstName ?? '',
        ),
        DialogTextField(
          key: 'lastName',
          label: 'Nazwisko',
          initialValue: currentUser?.lastName ?? '',
        ),
      ],
    );

    if (result != null) {
      final updateResult = await AuthService.updateUserProfile(
        firstName: result['firstName']!.trim(),
        lastName: result['lastName']!.trim(),
      );
      
      if (mounted) {
        if (updateResult.success) {
          _loadUserProfile();
          DialogUtils.showSuccessDialog(
            context,
            title: 'Sukces',
            message: updateResult.message,
          );
        } else {
          DialogUtils.showErrorDialog(
            context,
            title: 'Błąd',
            message: updateResult.message,
          );
        }
      }
    }
  }

  void _showEditEmailDialog() {
    DialogUtils.showInfoDialog(
      context,
      title: 'Informacja',
      message: 'Zmiana adresu e-mail będzie dostępna wkrótce.',
    );
  }

  void _showEditCompanyDialog() {
    UIComponents.showProfileEditDialog(
      context: context,
      title: 'Edytuj firmę',
      labelText: 'Nazwa firmy',
      initialValue: currentUser?.company ?? '',
      onSave: (newCompany) async {
        try {
          final result = await AuthService.updateUserProfile(company: newCompany);
          
          if (mounted) {
            if (result.success) {
              final updatedUser = await AuthService.getUserProfile();
              if (mounted) {
                setState(() {
                  currentUser = updatedUser;
                });
                
                DialogUtils.showSuccessDialog(
                  context,
                  title: 'Sukces',
                  message: result.message,
                );
              }
            } else {
              DialogUtils.showErrorDialog(
                context,
                title: 'Błąd',
                message: result.message,
              );
            }
          }
        } catch (e) {
          if (mounted) {
            DialogUtils.showErrorDialog(
              context,
              title: 'Błąd',
              message: 'Nie udało się zaktualizować nazwy firmy: $e',
            );
          }
        }
      },
    );
  }

  void _showEditPositionDialog() {
    UIComponents.showProfileEditDialog(
      context: context,
      title: 'Edytuj stanowisko',
      labelText: 'Stanowisko',
      initialValue: currentUser?.position ?? '',
      onSave: (newPosition) async {
        try {
          final result = await AuthService.updateUserProfile(position: newPosition);
          
          if (mounted) {
            if (result.success) {
              final updatedUser = await AuthService.getUserProfile();
              if (mounted) {
                setState(() {
                  currentUser = updatedUser;
                });
                
                DialogUtils.showSuccessDialog(
                  context,
                  title: 'Sukces',
                  message: result.message,
                );
              }
            } else {
              DialogUtils.showErrorDialog(
                context,
                title: 'Błąd',
                message: result.message,
              );
            }
          }
        } catch (e) {
          if (mounted) {
            DialogUtils.showErrorDialog(
              context,
              title: 'Błąd',
              message: 'Nie udało się zaktualizować stanowiska: $e',
            );
          }
        }
      },
    );
  }

  void _showEditPhoneDialog() {
    UIComponents.showProfileEditDialog(
      context: context,
      title: 'Edytuj numer telefonu',
      labelText: 'Numer telefonu',
      initialValue: currentUser?.phone ?? '',
      keyboardType: TextInputType.phone,
      onSave: (newPhone) async {
        try {
          final result = await AuthService.updateUserProfile(phone: newPhone);
          
          if (mounted) {
            if (result.success) {
              final updatedUser = await AuthService.getUserProfile();
              if (mounted) {
                setState(() {
                  currentUser = updatedUser;
                });
                
                DialogUtils.showSuccessDialog(
                  context,
                  title: 'Sukces',
                  message: result.message,
                );
              }
            } else {
              DialogUtils.showErrorDialog(
                context,
                title: 'Błąd',
                message: result.message,
              );
            }
          }
        } catch (e) {
          if (mounted) {
            DialogUtils.showErrorDialog(
              context,
              title: 'Błąd',
              message: 'Nie udało się zaktualizować numeru telefonu: $e',
            );
          }
        }
      },
    );
  }

  void _showAttachmentsDialog() {
    DialogUtils.showInfoDialog(
      context,
      title: 'Załączniki',
      message: 'Funkcja zarządzania załącznikami będzie dostępna wkrótce',
    );
  }

  void _showChangePasswordDialog() async {
    final result = await DialogUtils.showEditDialog(
      context,
      title: 'Zmień hasło',
      fields: [
        const DialogTextField(
          key: 'currentPassword',
          label: 'Aktualne hasło',
          isPassword: true,
        ),
        const DialogTextField(
          key: 'newPassword',
          label: 'Nowe hasło',
          isPassword: true,
        ),
        const DialogTextField(
          key: 'confirmPassword',
          label: 'Potwierdź nowe hasło',
          isPassword: true,
        ),
      ],
    );

    if (result != null && mounted) {
      if (result['newPassword'] != result['confirmPassword']) {
        DialogUtils.showErrorDialog(
          context,
          title: 'Błąd',
          message: 'Hasła nie są identyczne',
        );
        return;
      }

      // TODO: Implement actual password change
      if (mounted) {
        DialogUtils.showInfoDialog(
          context,
          title: 'Informacja',
          message: 'Funkcja zmiany hasła będzie dostępna wkrótce',
        );
      }
    }
  }

  void _showChangePhotoDialog() {
    DialogUtils.showInfoDialog(
      context,
      title: 'Zmień avatar',
      message: 'Funkcja zmiany avatara będzie dostępna wkrótce',
    );
  }

  void _showLogoutDialog() {
    DialogUtils.showConfirmDialog(
      context,
      title: 'Wylogowanie',
      message: 'Czy na pewno chcesz się wylogować?',
      confirmText: 'Wyloguj',
      cancelText: 'Anuluj',
      isDestructive: true,
    ).then((confirmed) async {
      if (confirmed == true) {
        // Logout and clear tokens
        await AuthService.logout();
        
        if (mounted) {
          // Update app state
          final appState = MyApp.of(context);
          if (appState != null) {
            appState.updateLoginStatus(false);
          }
          
          // Navigate to login
          Navigator.pushNamedAndRemoveUntil(
            context, 
            '/login', 
            (route) => false,
          );
        }
      }
    });
  }
}
