import 'dart:convert';
import 'package:clinic_app/core/network/api_service.dart';
import 'package:clinic_app/features/auth/data/models/user_model.dart';
import 'package:clinic_app/features/auth/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  late final AuthService _authService;

  UserModel? _user;
  String? _token;
  bool _loading = false;
  String? _error;
  bool _initialized = false;

  AuthProvider() {
    _authService = AuthService(_api);
  }

  UserModel? get user => _user;
  String? get token => _token;
  bool get loading => _loading;
  String? get error => _error;
  bool get isLoggedIn => _token != null && _user != null;
  bool get initialized => _initialized;

  String? get tokenValue => _token;

  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userJson = prefs.getString('auth_user');
    if (token != null && userJson != null) {
      _token = token;
      _user = UserModel.fromJson(jsonDecode(userJson));
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> _saveSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token != null && _user != null) {
      await prefs.setString('auth_token', _token!);
      await prefs.setString('auth_user', jsonEncode(_user!.toJson()));
    }
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('auth_user');
  }

  Future<bool> login({required String mail, required String password}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _authService.login(mail: mail, password: password);
      _token = result.token;
      _user = result.user;
      _loading = false;
      await _saveSession();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('ApiException(', '').replaceAll(RegExp(r'\)$'), '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String mail,
    required String password,
    required String role,
    int? specialtyId,
    double? consultationFee,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _authService.register(
        fullName: fullName,
        mail: mail,
        password: password,
        role: role,
        specialtyId: specialtyId,
        consultationFee: consultationFee,
      );
      _token = result.token;
      _user = result.user;
      _loading = false;
      await _saveSession();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('ApiException(', '').replaceAll(RegExp(r'\)$'), '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _user = null;
    _token = null;
    _error = null;
    _clearSession();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
