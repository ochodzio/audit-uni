import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const String baseUrl = 'http://192.168.0.108:8080'; // Test z rzeczywistym IP
  static const _storage = FlutterSecureStorage();
  
  // Storage keys
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userEmailKey = 'user_email';

  // Get stored tokens
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  static Future<String?> getUserEmail() async {
    return await _storage.read(key: _userEmailKey);
  }

  // Store tokens
  static Future<void> _storeTokens(String accessToken, String refreshToken, String email) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
    await _storage.write(key: _userEmailKey, value: email);
  }

  // Clear all stored data
  static Future<void> logout() async {
    await _storage.deleteAll();
    
    // Also clear theme preferences to reset to default light theme for next user
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('dark_mode');
    } catch (e) {
      // Silent error handling
    }
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    try {
      final accessToken = await getAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        return false;
      }

      // Verify token with server by trying to get user profile
      final response = await http.get(
        Uri.parse('$baseUrl/auth/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 401) {
        // Token is invalid, try to refresh
        final refreshed = await refreshToken();
        return refreshed;
      } else {
        return false;
      }
    } catch (e) {
      // Network error or other issues - assume logged out
      return false;
    }
  }

  // Register new user
  static Future<AuthResult> register(
    String email, 
    String password, {
    String? firstName,
    String? lastName,
    String? company,
    String? position,
    String? phone,
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'email': email,
        'password': password,
      };
      
      if (firstName != null && firstName.isNotEmpty) requestBody['first_name'] = firstName;
      if (lastName != null && lastName.isNotEmpty) requestBody['last_name'] = lastName;
      if (company != null && company.isNotEmpty) requestBody['company'] = company;
      if (position != null && position.isNotEmpty) requestBody['position'] = position;
      if (phone != null && phone.isNotEmpty) requestBody['phone'] = phone;

      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await _storeTokens(
          data['access_token'], 
          data['refresh_token'], 
          email
        );
        return AuthResult(success: true, message: 'Registration successful');
      } else if (response.statusCode == 409) {
        return AuthResult(success: false, message: 'Email already registered');
      } else {
        return AuthResult(success: false, message: 'Registration failed');
      }
    } catch (e) {
      return AuthResult(success: false, message: 'Błąd połączenia sieciowego: $e');
    }
  }

  // Login user
  static Future<AuthResult> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await _storeTokens(
          data['access_token'], 
          data['refresh_token'], 
          email
        );
        return AuthResult(success: true, message: 'Logowanie pomyślne');
      } else if (response.statusCode == 401) {
        return AuthResult(success: false, message: 'Nieprawidłowy adres e-mail lub hasło');
      } else {
        return AuthResult(success: false, message: 'Logowanie nie powiodło się');
      }
    } catch (e) {
      return AuthResult(success: false, message: 'Błąd połączenia sieciowego: $e');
    }
  }

  // Refresh access token
  static Future<bool> refreshToken() async {
    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null) return false;

      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refresh_token': refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final userEmail = await getUserEmail() ?? '';
        await _storeTokens(
          data['access_token'], 
          data['refresh_token'], 
          userEmail
        );
        return true;
      } else {
        await logout(); // Clear invalid tokens
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  // Get authorization headers for API calls
  static Future<Map<String, String>> getAuthHeaders() async {
    final accessToken = await getAccessToken();
    return {
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json; charset=utf-8',
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    };
  }

  // Make authenticated API call with automatic token refresh
  static Future<http.Response> authenticatedRequest(
    Future<http.Response> Function(Map<String, String> headers) request,
  ) async {
    final headers = await getAuthHeaders();
    http.Response response = await request(headers);

    // If token expired, try to refresh and retry
    if (response.statusCode == 401) {
      final refreshed = await refreshToken();
      if (refreshed) {
        final newHeaders = await getAuthHeaders();
        response = await request(newHeaders);
      }
    }

    return response;
  }

  // Get user profile
  static Future<User?> getUserProfile() async {
    try {
      final response = await authenticatedRequest(
        (headers) => http.get(Uri.parse('$baseUrl/auth/profile'), headers: headers),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return User.fromJson(data);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // Update user profile
  static Future<AuthResult> updateUserProfile({
    String? firstName,
    String? lastName,
    String? company,
    String? position,
    String? phone,
  }) async {
    try {
      final Map<String, dynamic> requestBody = {};
      
      if (firstName != null && firstName.isNotEmpty) requestBody['first_name'] = firstName;
      if (lastName != null && lastName.isNotEmpty) requestBody['last_name'] = lastName;
      if (company != null && company.isNotEmpty) requestBody['company'] = company;
      if (position != null && position.isNotEmpty) requestBody['position'] = position;
      if (phone != null && phone.isNotEmpty) requestBody['phone'] = phone;

      if (requestBody.isEmpty) {
        return AuthResult(success: false, message: 'Brak danych do aktualizacji');
      }

      final response = await authenticatedRequest(
        (headers) => http.patch(
          Uri.parse('$baseUrl/auth/profile'),
          headers: {
            ...headers,
            'Content-Type': 'application/json',
          },
          body: json.encode(requestBody),
        ),
      );

      if (response.statusCode == 200) {
        return AuthResult(success: true, message: 'Profil zaktualizowany pomyślnie');
      } else if (response.statusCode == 404) {
        return AuthResult(success: false, message: 'Użytkownik nie znaleziony');
      } else {
        return AuthResult(success: false, message: 'Błąd aktualizacji profilu');
      }
    } catch (e) {
      return AuthResult(success: false, message: 'Błąd połączenia sieciowego: $e');
    }
  }
}

class AuthResult {
  final bool success;
  final String message;

  AuthResult({required this.success, required this.message});
}
