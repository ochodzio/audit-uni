import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../utils/ui_components.dart';
import '../utils/dialog_utils.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  
  @override
  RegisterScreenState createState() => RegisterScreenState();
}

class RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _companyController = TextEditingController();
  final _positionController = TextEditingController();
  final _phoneController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.light(),
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 40),

              // Logo and Title
              Column(
                children: [
                  // App Logo/Icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.assignment,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // App Title
                  const Text(
                    'AudIT',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    'by M.A., B.O, A.C',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Register Form
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Text
                    const Text(
                      'Dołącz do nas!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Utwórz swoje konto i rozpocznij audyty',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Name Fields Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            label: 'Imię',
                            controller: _firstNameController,
                            hint: 'wprowadź swoje imię',
                            prefixIcon: Icons.person,
                            textCapitalization: TextCapitalization.words,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Podaj imię';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildInputField(
                            label: 'Nazwisko',
                            controller: _lastNameController,
                            hint: 'wprowadź swoje nazwisko',
                            prefixIcon: Icons.person_outline,
                            textCapitalization: TextCapitalization.words,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Podaj nazwisko';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Email Field
                    _buildInputField(
                      label: 'Email',
                      controller: _emailController,
                      hint: 'wprowadź swój email',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Proszę podać email';
                        }
                        if (!value.contains('@')) {
                          return 'Proszę podać prawidłowy email';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // Password Field
                    _buildInputField(
                      label: 'Hasło',
                      controller: _passwordController,
                      hint: 'utwórz silne hasło',
                      isPassword: true,
                      prefixIcon: Icons.lock,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Proszę podać hasło';
                        }
                        if (value.length < 6) {
                          return 'Hasło musi mieć co najmniej 6 znaków';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // Confirm Password Field
                    _buildInputField(
                      label: 'Potwierdź hasło',
                      controller: _confirmPasswordController,
                      hint: 'powtórz swoje hasło',
                      isPassword: true,
                      isConfirmPassword: true,
                      prefixIcon: Icons.lock_outline,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Proszę potwierdzić hasło';
                        }
                        if (value != _passwordController.text) {
                          return 'Hasła nie są identyczne';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // Company Field
                    _buildInputField(
                      label: 'Firma (opcjonalnie)',
                      controller: _companyController,
                      hint: 'nazwa Twojej firmy',
                      prefixIcon: Icons.business,
                      textCapitalization: TextCapitalization.words,
                    ),

                    const SizedBox(height: 20),

                    // Position Field
                    _buildInputField(
                      label: 'Stanowisko (opcjonalnie)',
                      controller: _positionController,
                      hint: 'Twoje stanowisko',
                      prefixIcon: Icons.work,
                      textCapitalization: TextCapitalization.words,
                    ),

                    const SizedBox(height: 20),

                    // Phone Field
                    _buildInputField(
                      label: 'Telefon (opcjonalnie)',
                      controller: _phoneController,
                      hint: 'numer telefonu',
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone,
                    ),

                    const SizedBox(height: 30),

                    // Register Button
                    UIComponents.fullWidthButton(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleRegister,
                        style: UIComponents.primaryButtonStyle,
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                                'Utwórz konto',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Back to Login
                    Center(
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 14),
                            children: [
                              TextSpan(
                                text: 'Masz już konto? ',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                              const TextSpan(
                                text: 'Zaloguj się',
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ), // Form
            ],
          ),
          ),
        ),
      ),
    ); // Theme
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    bool isPassword = false,
    bool isConfirmPassword = false,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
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
          obscureText: isPassword 
            ? (isConfirmPassword ? !_isConfirmPasswordVisible : !_isPasswordVisible)
            : false,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          validator: validator,
          decoration: UIComponents.inputDecoration(
            hint: hint,
            prefixIcon: prefixIcon,
            suffixIcon: isPassword
                ? IconButton(
              icon: Icon(
                (isConfirmPassword ? _isConfirmPasswordVisible : _isPasswordVisible) 
                  ? Icons.visibility 
                  : Icons.visibility_off,
                color: Colors.grey[600],
              ),
              onPressed: () {
                setState(() {
                  if (isConfirmPassword) {
                    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                  } else {
                    _isPasswordVisible = !_isPasswordVisible;
                  }
                });
              },
            )
                : null,
          ),
        ),
      ],
    );
  }

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final result = await AuthService.register(
          _emailController.text.trim(),
          _passwordController.text,
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          company: _companyController.text.trim().isEmpty ? null : _companyController.text.trim(),
          position: _positionController.text.trim().isEmpty ? null : _positionController.text.trim(),
          phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        );

        setState(() {
          _isLoading = false;
        });

        if (result.success) {
          // Registration successful - ensure light theme for new user
          try {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('dark_mode', false);
          } catch (e) {
            // Silent error handling
          }
          
          // Show success message and navigate back to login
          _showSuccessDialog();
        } else {
          // Show error message
          _showErrorDialog('Błąd rejestracji', result.message);
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        _showErrorDialog('Błąd', 'Wystąpił nieoczekiwany błąd. Spróbuj ponownie.');
      }
    }
  }

  void _showSuccessDialog() {
    DialogUtils.showSuccessDialog(
      context,
      title: 'Konto utworzone!',
      message: 'Twoje konto zostało pomyślnie utworzone. Możesz się teraz zalogować.',
      onPressed: () {
        Navigator.of(context).pop(); // Go back to login
      },
    );
  }

  void _showErrorDialog(String title, String message) {
    DialogUtils.showErrorDialog(
      context,
      title: title,
      message: message,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _companyController.dispose();
    _positionController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
